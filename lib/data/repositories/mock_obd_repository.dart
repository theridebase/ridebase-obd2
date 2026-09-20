import 'dart:async';
import 'dart:math';
import '../../domain/entities/obd_data_entity.dart';
import '../../domain/repositories/obd_repository.dart';

class MockObdRepository implements ObdRepository {
  final _dataController = StreamController<ObdDataEntity>.broadcast();
  Timer? _mockTimer;

  // Başlangıç değerleri
  double _currentRpm = 1200.0;
  double _currentSpeed = 0.0;
  double _currentTemp = 85.0;
  double _currentVoltage = 14.1;

  // Yeni Pro Parametre Başlangıçları
  double _currentEngineLoad = 25.0;
  double _currentIntakeAirTemp = 30.0;
  double _currentMap = 40.0;
  double _currentTimingAdvance = 10.0;

  final Random _random = Random();

  @override
  Stream<ObdDataEntity> get obdDataStream => _dataController.stream;

  @override
  Future<void> connect(String deviceId) async {
    print("MOCK DEBUG: Sahte OBD Cihazına bağlanılıyor - ID: $deviceId");
    await Future.delayed(const Duration(seconds: 2));
    print("MOCK DEBUG: Bağlantı başarılı! Sahte veri akışı başlatılıyor...");

    _startMockDataLoop();
  }

  void _startMockDataLoop() {
    _mockTimer?.cancel();
    _mockTimer = Timer.periodic(const Duration(milliseconds: 400), (timer) {

      // --- SİMÜLASYON MATEMATİĞİ ---
      double rpmDelta = (_random.nextDouble() - 0.48) * 100;
      _currentRpm = (_currentRpm + rpmDelta).clamp(900.0, 6000.0);

      if (_random.nextDouble() > 0.7) {
        double speedDelta = (_random.nextDouble() - 0.5) * 5;
        _currentSpeed = (_currentSpeed + speedDelta).clamp(0.0, 120.0);
      }

      double currentTps = (_currentRpm / 6000) * 100;
      currentTps = currentTps.clamp(0.0, 100.0);

      if (_random.nextDouble() > 0.8) {
        _currentTemp = (_currentTemp + (_random.nextDouble() - 0.3)).clamp(80.0, 105.0);
      }

      _currentVoltage = 13.8 + (_random.nextDouble() * 0.6);

      // YENİ PRO VERİLERİN SİMÜLASYONU
      // Motor yükü, gaza (TPS) paralel artar
      _currentEngineLoad = (currentTps * 0.8 + 20).clamp(0.0, 100.0);
      // Havanın sıcaklığı yavaş değişir
      if (_random.nextDouble() > 0.9) _currentIntakeAirTemp = (_currentIntakeAirTemp + (_random.nextDouble() - 0.5)).clamp(20.0, 50.0);
      // Manifold basıncı devire göre değişir
      _currentMap = (_currentRpm / 60).clamp(20.0, 100.0);
      // Ateşleme avansı devirle artar
      _currentTimingAdvance = (_currentRpm / 150).clamp(5.0, 45.0);


      // --- HEX ÜRETİMİ ---
      int rpmHexValue = (_currentRpm * 4).toInt();
      String rpmHex = rpmHexValue.toRadixString(16).padLeft(4, '0').toUpperCase();
      String speedHex = _currentSpeed.toInt().toRadixString(16).padLeft(2, '0').toUpperCase();
      String tempHex = (_currentTemp + 40).toInt().toRadixString(16).padLeft(2, '0').toUpperCase();
      String tpsHex = (currentTps * 255 / 100).toInt().toRadixString(16).padLeft(2, '0').toUpperCase();

      // Pro Verilerin Hex Dönüşümleri
      String loadHex = (_currentEngineLoad * 255 / 100).toInt().toRadixString(16).padLeft(2, '0').toUpperCase();
      String iatHex = (_currentIntakeAirTemp + 40).toInt().toRadixString(16).padLeft(2, '0').toUpperCase();
      String mapHex = _currentMap.toInt().toRadixString(16).padLeft(2, '0').toUpperCase();
      String timingHex = ((_currentTimingAdvance + 64) * 2).toInt().toRadixString(16).padLeft(2, '0').toUpperCase();

      String simulatedHex = "410C${rpmHex}410D${speedHex}4105${tempHex}4111${tpsHex}4104${loadHex}410F${iatHex}410B${mapHex}410E${timingHex}";

      // Arayüze / Cubit kanalına veriyi bas
      _dataController.add(ObdDataEntity(
        rpm: _currentRpm,
        speed: _currentSpeed,
        engineTemp: _currentTemp,
        throttlePosition: currentTps,
        voltage: _currentVoltage,
        engineLoad: _currentEngineLoad,
        intakeAirTemp: _currentIntakeAirTemp,
        manifoldPressure: _currentMap,
        timingAdvance: _currentTimingAdvance,
        rawHex: simulatedHex,
      ));
    });
  }

  @override
  Future<void> disconnect() async {
    print("MOCK DEBUG: Bağlantı kesildi.");
    _mockTimer?.cancel();
    _mockTimer = null;
  }

  @override
  Future<String> getVehicleVin() async {
    // 0.5 saniye sanki araçtan geliyormuş gibi bekletelim
    await Future.delayed(const Duration(milliseconds: 500));
    return "MOCK-VIN-MT07-2023"; // Sahte şasi numarası
  }

  @override
  Future<List<String>> getDtcCodes() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return ["P0300", "P0113"]; // Sahte arıza kodları
  }

  @override
  Future<bool> clearDtcCodes() async {
    await Future.delayed(const Duration(milliseconds: 800));
    return true; // Başarıyla silindi simülasyonu
  }
}