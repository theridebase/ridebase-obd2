import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';

import '../../domain/entities/obd_data_entity.dart';
import '../../domain/repositories/obd_repository.dart';
import '../parsers/dtc_parser.dart';
import '../parsers/live_data_parser.dart';
import '../parsers/vin_parser.dart';

class ObdConstants {
  // ==============================================================
  // CANLI VERİ PID'LERİ
  // ==============================================================

  static const String pidRpm = '010C';
  static const String pidSpeed = '010D';
  static const String pidTemp = '0105';
  static const String pidTps = '0111';

  static const String pidEngineLoad = '0104';
  static const String pidMap = '010B';
  static const String pidTimingAdvance = '010E';
  static const String pidIntakeAir = '010F';

  static const String reqVoltage = 'ATRV';

  // ==============================================================
  // VIN
  // ==============================================================

  static const String reqVin = '0902';
  static const String reqUdsVin = '22F190';

  // ==============================================================
  // DTC
  // ==============================================================

  static const String reqDtc = '03';
  static const String clearDtc = '04';
}

class BluetoothObdRepository implements ObdRepository {
  final StreamController<ObdDataEntity> _dataController =
  StreamController<ObdDataEntity>.broadcast();

  // ==============================================================
  // PARSER'LAR
  // ==============================================================

  final DtcParser _dtcParser = DtcParser();
  final VinParser _vinParser = VinParser();
  final LiveDataParser _liveDataParser = LiveDataParser();

  BluetoothConnection? _connection;

  Timer? _requestTimer;
  Timer? _hzTimer;

  int _packetCount = 0;
  int _currentHz = 0;
  int _loopCounter = 0;

  String _buffer = '';
  String _oneOffResponse = '';

  bool _isWaitingForResponse = false;
  bool _isOneOffCommandRunning = false;
  bool _isInitializing = false;
  bool _isDisconnecting = false;

  // Aynı anda birden fazla VIN / DTC / Clear / Protocol işleminin
  // ELM327'ye gönderilmesini engeller.
  Future<void>? _exclusiveOperation;

  @override
  Stream<ObdDataEntity> get obdDataStream => _dataController.stream;

  // ==============================================================
  // BLUETOOTH / ELM327 BAĞLANTISI
  // ==============================================================

  @override
  Future<void> connect(String deviceId) async {
    debugPrint(
      'DEBUG: Classic SPP bağlanma isteği başlatıldı - MAC: $deviceId',
    );

    try {
      _liveDataParser.reset();

      _packetCount = 0;
      _currentHz = 0;
      _loopCounter = 0;

      _buffer = '';
      _oneOffResponse = '';

      _isWaitingForResponse = false;
      _isOneOffCommandRunning = false;
      _isInitializing = true;
      _isDisconnecting = false;

      _requestTimer?.cancel();
      _hzTimer?.cancel();

      _connection = await BluetoothConnection.toAddress(deviceId).timeout(
        const Duration(seconds: 10),
      );

      debugPrint('Donanım bağlantısı kuruldu. ECU hazırlanıyor...');

      _connection!.input!.listen(
        _parseElm327Data,
        onError: (Object error) {
          debugPrint('Bluetooth input hatası: $error');
        },
        onDone: () {
          debugPrint('Bluetooth bağlantısı kapandı.');

          if (!_isDisconnecting) {
            unawaited(disconnect());
          }
        },
      );

      // ============================================================
      // ELM327 BAŞLANGIÇ AYARLARI
      //
      // Bu aşamada gelen ATZ / OK vb. cevapları LiveDataParser'a
      // göndermiyoruz.
      // ============================================================

      _sendCommand('ATZ');
      await Future.delayed(const Duration(milliseconds: 1000));

      _sendCommand('ATE0');
      await Future.delayed(const Duration(milliseconds: 400));

      _sendCommand('ATSP0');
      await Future.delayed(const Duration(milliseconds: 500));

      _sendCommand('AT ST FF');
      await Future.delayed(const Duration(milliseconds: 400));

      _sendCommand('AT AT2');
      await Future.delayed(const Duration(milliseconds: 800));

      // Başlangıçtan kalan AT cevaplarını temizle.
      _buffer = '';
      _oneOffResponse = '';
      _isWaitingForResponse = false;

      // ============================================================
      // ECU'YU İLK SORGU İLE UYANDIR
      // ============================================================

      debugPrint('İlk OBD sorgusu gönderiliyor...');

      _isInitializing = false;
      _isWaitingForResponse = true;

      _sendCommand(ObdConstants.pidRpm);

      // ELM timeout değeri ve protokol araması göz önüne alınarak
      // başlangıç sorgusuna biraz süre veriyoruz.
      for (int i = 0; i < 30; i++) {
        await Future.delayed(const Duration(milliseconds: 100));

        if (!_isWaitingForResponse) {
          break;
        }
      }

      if (_isWaitingForResponse) {
        debugPrint(
          'İlk RPM sorgusunda cevap alınamadı. '
              'Canlı veri döngüsüne yine de geçiliyor.',
        );

        _isWaitingForResponse = false;
        _buffer = '';
      }

      debugPrint('ECU hazır. Canlı veri döngüsü başlıyor.');

      // ============================================================
      // HZ SAYACI
      // ============================================================

      _hzTimer = Timer.periodic(
        const Duration(seconds: 1),
            (_) {
          _currentHz = _packetCount;
          _packetCount = 0;
        },
      );

      _startRequestLoop();

      // ============================================================
      // PROTOKOL TEŞHİSİ
      //
      // Bağlantı kurulduktan sonra bir kez:
      //
      // ATI   -> ELM327 sürümü / kimliği
      // ATDP  -> Kullanılan protokolün adı
      // ATDPN -> Kullanılan protokolün numarası
      //
      // Logcat'te sadece "PROTOCOL" filtresiyle görülebilir.
      // ==============================================================

      await printDiagnosticProtocolInfo();
    } catch (e) {
      _isWaitingForResponse = false;
      _isOneOffCommandRunning = false;
      _isInitializing = false;

      _requestTimer?.cancel();
      _hzTimer?.cancel();

      try {
        await _connection?.close();
      } catch (_) {
        // Bağlantı kurulurken hata aldıysak close hatasını ayrıca
        // ana hatanın önüne geçirmiyoruz.
      }

      _connection = null;

      throw Exception(
        'Cihaza bağlanılamadı: $e',
      );
    }
  }

  // ==============================================================
  // CANLI VERİ SORGULAMA DÖNGÜSÜ
  // ==============================================================

  void _startRequestLoop() {
    _requestTimer?.cancel();

    if (_connection == null || !_connection!.isConnected) {
      return;
    }

    _requestTimer = Timer.periodic(
      const Duration(milliseconds: 250),
          (_) {
        if (_isOneOffCommandRunning || _isInitializing) {
          return;
        }

        if (_connection == null ||
            !_connection!.isConnected ||
            _isWaitingForResponse) {
          return;
        }

        _isWaitingForResponse = true;

        switch (_loopCounter) {
          case 0:
            _sendCommand(ObdConstants.pidRpm);
            break;
          case 1:
            _sendCommand(ObdConstants.pidSpeed);
            break;
          case 2:
            _sendCommand(ObdConstants.pidTemp);
            break;
          case 3:
            _sendCommand(ObdConstants.pidTps);
            break;
          case 4:
            _sendCommand(ObdConstants.pidEngineLoad);
            break;
          case 5:
            _sendCommand(ObdConstants.pidMap);
            break;
          case 6:
            _sendCommand(ObdConstants.pidTimingAdvance);
            break;
          case 7:
            _sendCommand(ObdConstants.pidIntakeAir);
            break;
          case 8:
            _sendCommand(ObdConstants.reqVoltage);
            break;
        }

        _loopCounter = (_loopCounter + 1) % 9;
      },
    );
  }

  // ==============================================================
  // ELM327 KOMUT GÖNDERME
  // ==============================================================

  void _sendCommand(String command) {
    if (_connection == null || !_connection!.isConnected) {
      return;
    }

    debugPrint('OBD >>> $command');

    _connection!.output.add(
      Uint8List.fromList(
        ascii.encode('$command\r'),
      ),
    );
  }

  // ==============================================================
  // ELM327 BUFFER AYRIŞTIRMA
  //
  // Bluetooth'tan gelen chunk tek başına tam cevap olmayabilir.
  // ELM327 ">" prompt'u gönderdiğinde cevap tamamlanmış kabul edilir.
  // ==============================================================

  void _parseElm327Data(Uint8List data) {
    final String chunk = ascii.decode(
      data,
      allowInvalid: true,
    );

    _buffer += chunk;

    while (_buffer.contains('>')) {
      final int promptIndex = _buffer.indexOf('>');

      final String response = _buffer
          .substring(0, promptIndex)
          .trim();

      _buffer = _buffer.substring(promptIndex + 1);

      _isWaitingForResponse = false;

      if (response.isEmpty) {
        continue;
      }

      debugPrint('ELM RESPONSE <<< $response');

      // ATZ, ATE0, ATSP0 vb. başlangıç cevapları canlı OBD verisi
      // değildir. Parser'a göndermiyoruz.
      if (_isInitializing) {
        continue;
      }

      if (_isOneOffCommandRunning) {
        _oneOffResponse = response;
      } else {
        _processLiveResponse(response);
      }
    }
  }

  // ==============================================================
  // EXCLUSIVE ONE-OFF SESSION
  //
  // VIN, DTC okuma, DTC temizleme ve protokol teşhis işlemleri
  // aynı anda çalışamaz.
  //
  // Ayrıca session boyunca canlı PID döngüsü tamamen kapalı kalır.
  // ==============================================================

  Future<T> _runExclusiveOneOff<T>(
      Future<T> Function() operation,
      ) async {
    while (_exclusiveOperation != null) {
      await _exclusiveOperation;
    }

    final Completer<void> lock = Completer<void>();
    _exclusiveOperation = lock.future;

    try {
      await _prepareOneOffSession();
      return await operation();
    } finally {
      _finishOneOffSession();

      if (!lock.isCompleted) {
        lock.complete();
      }

      _exclusiveOperation = null;
    }
  }

  // ==============================================================
  // ONE-OFF SESSION HAZIRLIĞI
  // ==============================================================

  Future<void> _prepareOneOffSession() async {
    if (_connection == null || !_connection!.isConnected) {
      throw Exception(
        'Bluetooth / ELM327 bağlantısı aktif değil.',
      );
    }

    _requestTimer?.cancel();
    _requestTimer = null;

    debugPrint('ONE-OFF SESSION BAŞLIYOR');

    // ------------------------------------------------------------
    // Devam eden canlı PID cevabının tamamlanmasını bekle.
    // ------------------------------------------------------------

    if (_isWaitingForResponse) {
      for (int i = 0; i < 25; i++) {
        await Future.delayed(
          const Duration(milliseconds: 100),
        );

        if (!_isWaitingForResponse) {
          break;
        }
      }

      if (_isWaitingForResponse) {
        // Burada yarım response ile devam etmek istemiyoruz.
        //
        // AT ST FF yaklaşık 1 saniye civarında ELM timeout'u
        // oluşturduğundan 2.5 saniye bekledikten sonra hâlâ prompt
        // yoksa önceki request bozulmuş kabul edilir.
        debugPrint(
          'Önceki canlı OBD sorgusu tamamlanmadı. '
              'Eski response state temizleniyor.',
        );

        _isWaitingForResponse = false;
        _buffer = '';
      }
    }

    // Önceki Bluetooth/ELM cevabının tamamen bitmesi için kısa süre.
    await Future.delayed(
      const Duration(milliseconds: 200),
    );

    _buffer = '';
    _oneOffResponse = '';

    _isOneOffCommandRunning = true;
    _isWaitingForResponse = false;
  }

  // ==============================================================
  // SESSION İÇİNDE TEK OBD / AT KOMUTU
  //
  // Bu fonksiyon kendi başına canlı polling'i başlatıp durdurmaz.
  // Böylece VIN fallback veya protokol teşhisi gibi çok adımlı
  // işlemlerin arasına canlı PID komutları giremez.
  // ==============================================================

  Future<String> _sendOneOffCommandInSession(
      String command,
      ) async {
    if (_connection == null || !_connection!.isConnected) {
      throw Exception(
        'Bluetooth / ELM327 bağlantısı aktif değil.',
      );
    }

    debugPrint('ONE-OFF >>> $command');

    _buffer = '';
    _oneOffResponse = '';
    _isWaitingForResponse = true;

    _sendCommand(command);

    // Maksimum yaklaşık 8 saniye.
    for (int i = 0; i < 40; i++) {
      await Future.delayed(
        const Duration(milliseconds: 200),
      );

      if (!_isWaitingForResponse) {
        break;
      }
    }

    final bool timedOut = _isWaitingForResponse;
    final String finalResponse = _oneOffResponse.trim();

    if (timedOut) {
      debugPrint(
        'ONE-OFF TIMEOUT: $command | '
            'PARTIAL RESPONSE: [$finalResponse]',
      );

      // KRİTİK:
      //
      // Prompt gelmeden response tamamlanmış sayılmaz.
      // Yarım cevabı DTC/VIN parser'a göndermiyoruz.
      _buffer = '';
      _oneOffResponse = '';
      _isWaitingForResponse = false;

      throw TimeoutException(
        'OBD komutu zaman aşımına uğradı: $command',
      );
    }

    debugPrint('ONE-OFF <<< [$finalResponse]');

    _oneOffResponse = '';
    _buffer = '';
    _isWaitingForResponse = false;

    if (finalResponse.isEmpty) {
      throw FormatException(
        'OBD komutuna boş cevap geldi: $command',
      );
    }

    return finalResponse;
  }

  // ==============================================================
  // ONE-OFF SESSION BİTİR
  // ==============================================================

  void _finishOneOffSession() {
    _oneOffResponse = '';
    _buffer = '';

    _isWaitingForResponse = false;
    _isOneOffCommandRunning = false;

    debugPrint('ONE-OFF SESSION BİTTİ');

    if (_connection != null && _connection!.isConnected) {
      _startRequestLoop();
    }
  }

  // ==============================================================
  // DIAGNOSTIC PROTOCOL INFO
  //
  // Bu fonksiyon ECU arıza kodlarını okumaz.
  //
  // Amacı yalnızca ELM327'nin:
  // - kimliğini / sürümünü,
  // - aktif OBD protokolünü,
  // - aktif protokol numarasını
  // teşhis amaçlı Logcat'e yazdırmaktır.
  //
  // Logcat filtresi:
  // PROTOCOL
  // ==============================================================

  Future<void> printDiagnosticProtocolInfo() {
    return _runExclusiveOneOff<void>(() async {
      debugPrint(
        'PROTOCOL ==========================================',
      );
      debugPrint(
        'PROTOCOL TEŞHİSİ BAŞLADI',
      );

      // ----------------------------------------------------------
      // ATI
      // ELM327 adaptör kimliği / sürümü
      // ----------------------------------------------------------

      try {
        final String ati =
        await _sendOneOffCommandInSession('ATI');

        debugPrint(
          'PROTOCOL ATI: [$ati]',
        );
      } catch (e) {
        debugPrint(
          'PROTOCOL ATI HATASI: $e',
        );
      }

      // ----------------------------------------------------------
      // ATDP
      // Aktif protokolün açıklaması
      // ----------------------------------------------------------

      try {
        final String atdp =
        await _sendOneOffCommandInSession('ATDP');

        debugPrint(
          'PROTOCOL ATDP: [$atdp]',
        );
      } catch (e) {
        debugPrint(
          'PROTOCOL ATDP HATASI: $e',
        );
      }

      // ----------------------------------------------------------
      // ATDPN
      // Aktif protokolün numarası
      // ----------------------------------------------------------

      try {
        final String atdpn =
        await _sendOneOffCommandInSession('ATDPN');

        debugPrint(
          'PROTOCOL ATDPN: [$atdpn]',
        );
      } catch (e) {
        debugPrint(
          'PROTOCOL ATDPN HATASI: $e',
        );
      }

      debugPrint(
        'PROTOCOL TEŞHİSİ TAMAMLANDI',
      );
      debugPrint(
        'PROTOCOL ==========================================',
      );
    });
  }

  // ==============================================================
  // VIN OKUMA
  // ==============================================================

  @override
  Future<String> getVehicleVin() {
    return _runExclusiveOneOff<String>(() async {
      debugPrint(
        'VIN_DEBUG ==========================================',
      );
      debugPrint(
        'VIN_DEBUG VIN OKUMA BAŞLADI',
      );

      // ============================================================
      // 1. STANDART OBD-II MODE 09 PID 02
      // ============================================================

      final String standardResponse =
      await _sendOneOffCommandInSession(
        ObdConstants.reqVin,
      );

      debugPrint(
        'VIN_DEBUG 0902 RAW CEVAP: [$standardResponse]',
      );

      String vin = _vinParser.parseStandardObdVin(
        standardResponse,
      );

      if (vin != 'NO DATA') {
        debugPrint(
          'VIN_DEBUG VIN 0902 üzerinden bulundu: $vin',
        );

        return vin;
      }

      // ============================================================
      // 2. UDS 22 F1 90 FALLBACK
      //
      // Canlı PID polling bu iki komut arasında başlamaz.
      // ============================================================

      final String udsResponse =
      await _sendOneOffCommandInSession(
        ObdConstants.reqUdsVin,
      );

      debugPrint(
        'VIN_DEBUG 22F190 RAW CEVAP: [$udsResponse]',
      );

      vin = _vinParser.parseUdsVin(
        udsResponse,
      );

      if (vin != 'NO DATA') {
        debugPrint(
          'VIN_DEBUG VIN UDS üzerinden bulundu: $vin',
        );

        return vin;
      }

      debugPrint(
        'VIN_DEBUG VIN mevcut desteklenen yöntemlerle okunamadı.',
      );

      return 'NO DATA';
    });
  }

  // ==============================================================
  // DTC OKUMA
  //
  // Standart OBD-II Mode 03 stored DTC sorgusu.
  // ==============================================================

  @override
  Future<List<String>> getDtcCodes() {
    return _runExclusiveOneOff<List<String>>(() async {
      final String response =
      await _sendOneOffCommandInSession(
        ObdConstants.reqDtc,
      );

      debugPrint(
        '======== DTC HAM (RAW) YANIT ========',
      );
      debugPrint(
        'GELEN VERİ: [$response]',
      );
      debugPrint(
        '=====================================',
      );

      final List<String> dtcCodes =
      _dtcParser.parseMode03Response(
        response,
      );

      debugPrint(
        'PARSE EDİLEN DTC LİSTESİ: $dtcCodes',
      );

      return dtcCodes;
    });
  }

  // ==============================================================
  // DTC TEMİZLEME
  //
  // Standart OBD-II Mode 04.
  // ==============================================================

  @override
  Future<bool> clearDtcCodes() {
    return _runExclusiveOneOff<bool>(() async {
      final String response =
      await _sendOneOffCommandInSession(
        ObdConstants.clearDtc,
      );

      debugPrint(
        '======== DTC SİLME HAM YANIT ========',
      );
      debugPrint(
        'GELEN VERİ: [$response]',
      );
      debugPrint(
        '=====================================',
      );

      final bool success =
      _dtcParser.isClearDtcSuccessful(
        response,
      );

      debugPrint(
        'DTC SİLME SONUCU: '
            '${success ? "BAŞARILI" : "BAŞARISIZ"}',
      );

      return success;
    });
  }

  // ==============================================================
  // CANLI VERİ RESPONSE
  // ==============================================================

  void _processLiveResponse(String response) {
    _packetCount++;

    try {
      final ObdDataEntity entity = _liveDataParser.parse(
        response,
        hz: _currentHz,
      );

      _dataController.add(entity);
    } catch (e) {
      debugPrint(
        'Canlı veri parse hatası: $e',
      );
    }
  }

  // ==============================================================
  // BAĞLANTIYI KAPAT
  // ==============================================================

  @override
  Future<void> disconnect() async {
    if (_isDisconnecting) {
      return;
    }

    _isDisconnecting = true;

    _requestTimer?.cancel();
    _hzTimer?.cancel();

    _requestTimer = null;
    _hzTimer = null;

    _isWaitingForResponse = false;
    _isOneOffCommandRunning = false;
    _isInitializing = false;

    _buffer = '';
    _oneOffResponse = '';

    _packetCount = 0;
    _currentHz = 0;
    _loopCounter = 0;

    _liveDataParser.reset();

    try {
      await _connection?.close();
    } catch (e) {
      debugPrint(
        'Bluetooth bağlantısı kapatılırken hata: $e',
      );
    } finally {
      _connection = null;
      _isDisconnecting = false;
    }
  }
}

// Logcat'te kullanılabilecek filtreler:
//
// ONE-OFF
// DTC
// ELM RESPONSE
// PROTOCOL
// P0118 Motor sıcaklığı sensörü hatası verdi bizimki po101 hatası verdi