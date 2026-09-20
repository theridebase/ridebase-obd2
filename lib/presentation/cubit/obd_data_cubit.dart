import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/dtc_clear_result.dart';
import '../../domain/entities/dtc_scan_exception.dart';
import '../../domain/entities/obd_data_entity.dart';
import '../../domain/repositories/obd_repository.dart';
import 'obd_data_state.dart';

class ObdDataCubit extends Cubit<ObdDataState> {
  final ObdRepository repository;

  // JSON ve AI için verileri biriktireceğimiz liste
  List<ObdDataEntity> sessionLogs = [];

  // Şasi numarasını bellekte tutuyoruz.
  //
  // ÖNEMLİ:
  // Buraya sadece doğrulanmış, gerçek 17 karakterlik VIN yazılacak.
  // "NO DATA", "ERROR", "Bilinmiyor" gibi cevaplar cache'lenmeyecek.
  String? cachedVin;

  ObdDataCubit(this.repository) : super(ObdDataInitial()) {
    repository.obdDataStream.listen((data) {
      sessionLogs.add(data);
      emit(ObdDataReceived(data));
    });
  }

  // ==============================================================
  // VIN DOĞRULAMA
  // ==============================================================

  bool _isValidVin(String vin) {
    final String normalizedVin = vin.trim().toUpperCase();
    final RegExp vinRegex = RegExp(r'^[A-HJ-NPR-Z0-9]{17}$');

    return vinRegex.hasMatch(normalizedVin);
  }

  // ==============================================================
  // ŞASİ NUMARASI OKUMA
  // ==============================================================

  Future<String> readVin() async {
    debugPrint("==========================================");
    debugPrint("CUBIT -> readVin() ÇAĞRILDI");
    debugPrint("Mevcut cachedVin: $cachedVin");
    debugPrint("==========================================");

    if (cachedVin != null && _isValidVin(cachedVin!)) {
      debugPrint(
        "CUBIT -> Geçerli VIN cache'ten döndürülüyor: $cachedVin",
      );
      return cachedVin!;
    }

    if (cachedVin != null) {
      debugPrint(
        "CUBIT -> Cache'teki VIN geçersiz. Temizleniyor: $cachedVin",
      );
      cachedVin = null;
    }

    debugPrint(
      "CUBIT -> VIN repository üzerinden ECU'dan okunacak.",
    );

    final String vin = await repository.getVehicleVin();
    final String normalizedVin = vin.trim().toUpperCase();

    debugPrint(
      "CUBIT <- Repository VIN cevabı: $normalizedVin",
    );

    if (_isValidVin(normalizedVin)) {
      cachedVin = normalizedVin;

      debugPrint(
        "CUBIT -> Geçerli VIN cache'e kaydedildi: $cachedVin",
      );

      return normalizedVin;
    }

    cachedVin = null;

    debugPrint(
      "CUBIT -> Geçerli VIN alınamadı. Cache boş bırakıldı.",
    );

    return normalizedVin.isEmpty ? "NO DATA" : normalizedVin;
  }

  void clearVinCache() {
    debugPrint(
      "CUBIT -> VIN cache temizlendi.",
    );

    cachedVin = null;
  }

  // ==============================================================
  // DTC OKUMA
  //
  // Repository/parser katmanından gelen teknik hatayı burada
  // uygulamanın anlayabileceği hata tiplerine dönüştürüyoruz.
  // ==============================================================

  Future<List<String>> readDtcCodes() async {
    debugPrint(
      "CUBIT -> DTC sorgusu başlatılıyor.",
    );

    try {
      final List<String> codes = await repository.getDtcCodes();

      debugPrint(
        "CUBIT <- DTC sorgusu tamamlandı: $codes",
      );

      return codes;
    } catch (e) {
      final String errorText = e.toString().toUpperCase();

      debugPrint(
        "CUBIT <- DTC sorgusu hata verdi: $e",
      );

      // ----------------------------------------------------------
      // 7F 03 11
      //
      // NRC 11 = Service Not Supported
      // ECU cevap veriyor ancak standart Mode 03 servisini
      // desteklemiyor.
      // ----------------------------------------------------------

      if (errorText.contains('NRC: 11') ||
          errorText.contains('7F 03 11')) {
        throw const DtcScanException(
          type: DtcScanFailureType.mode03Unsupported,
          message:
          'Bu ECU standart OBD-II Mode 03 arıza kodu servisini desteklemiyor.',
        );
      }

      // ----------------------------------------------------------
      // ELM327 STOPPED
      // ----------------------------------------------------------

      if (errorText.contains('STOPPED')) {
        throw const DtcScanException(
          type: DtcScanFailureType.stopped,
          message:
          'OBD sorgusu ELM327 tarafından durduruldu. Lütfen tekrar deneyin.',
        );
      }

      // ----------------------------------------------------------
      // NO DATA
      //
      // Bunu "arıza yok" olarak yorumlamıyoruz.
      // ECU düzgün Mode 03 positive response göndermedi.
      // ----------------------------------------------------------

      if (errorText.contains('NO DATA')) {
        throw const DtcScanException(
          type: DtcScanFailureType.noData,
          message:
          'ECU standart arıza kodu sorgusuna veri göndermedi.',
        );
      }

      // ----------------------------------------------------------
      // BLUETOOTH / BAĞLANTI
      // ----------------------------------------------------------

      if (errorText.contains('BLUETOOTH') ||
          errorText.contains('BAĞLANTI') ||
          errorText.contains('TIMEOUT') ||
          errorText.contains('ZAMAN AŞIM')) {
        throw const DtcScanException(
          type: DtcScanFailureType.communication,
          message:
          'ECU ile haberleşme sırasında bağlantı problemi oluştu.',
        );
      }

      throw DtcScanException(
        type: DtcScanFailureType.unknown,
        message: 'DTC sorgusu başarısız oldu: $e',
      );
    }
  }

  // ==============================================================
  // DTC TEMİZLEME
  // ==============================================================

  Future<bool> clearDtcCodes() async {
    debugPrint(
      "CUBIT -> DTC temizleme komutu gönderiliyor.",
    );

    final bool success = await repository.clearDtcCodes();

    debugPrint(
      "CUBIT <- DTC temizleme komut sonucu: $success",
    );

    return success;
  }

  // ==============================================================
  // DTC TEMİZLE + YENİDEN TARA + DOĞRULA
  // ==============================================================

  Future<DtcClearResult> clearAndVerifyDtcCodes() async {
    debugPrint(
      "CUBIT -> DTC temizleme + doğrulama işlemi başladı.",
    );

    final bool clearAccepted = await repository.clearDtcCodes();

    if (!clearAccepted) {
      debugPrint(
        "CUBIT <- ECU DTC temizleme komutunu kabul etmedi.",
      );

      return const DtcClearResult(
        status: DtcClearStatus.clearFailed,
      );
    }

    debugPrint(
      "CUBIT <- ECU DTC temizleme komutunu kabul etti.",
    );

    await Future.delayed(
      const Duration(milliseconds: 1000),
    );

    try {
      debugPrint(
        "CUBIT -> DTC temizleme sonrası doğrulama taraması başlıyor.",
      );

      final List<String> remainingCodes =
      await repository.getDtcCodes();

      debugPrint(
        "CUBIT <- Doğrulama taraması sonucu: $remainingCodes",
      );

      if (remainingCodes.isEmpty) {
        debugPrint(
          "CUBIT -> DTC temizleme doğrulandı. Kod kalmadı.",
        );

        return const DtcClearResult(
          status: DtcClearStatus.verifiedCleared,
        );
      }

      debugPrint(
        "CUBIT -> Temizleme komutu kabul edildi ancak "
            "DTC kodları hâlâ mevcut: $remainingCodes",
      );

      return DtcClearResult(
        status: DtcClearStatus.codesRemain,
        remainingCodes: remainingCodes,
      );
    } catch (e) {
      debugPrint(
        "CUBIT -> DTC temizleme sonrası doğrulama başarısız: $e",
      );

      return const DtcClearResult(
        status: DtcClearStatus.verifyFailed,
      );
    }
  }
}