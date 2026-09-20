// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appName => 'Ridebase Moto-Diag';

  @override
  String get connecting => 'Bağlanıyor...';

  @override
  String get waitingForHardwareConnection => 'Donanım bağlantısı bekleniyor...';

  @override
  String get selectAndConnectDevice => 'Cihaz Seç ve Bağlan';

  @override
  String get selectAndConnectDeviceMock => 'Cihaz Seç ve Bağlan (Mock Modu)';

  @override
  String get performanceTest => 'Performans Testi (0-100 km/sa)';

  @override
  String get selectDeviceMockMode => 'Cihaz Seç (Ev Mock Modu)';

  @override
  String get searchingSimulatedObdDevice =>
      'Simüle edilmiş OBD cihazı aranıyor...';

  @override
  String get compatibleDevicesFound => 'Bulunan Uyumlu Cihazlar';

  @override
  String get mockObdDeviceName => 'OBDLink ELM327 (Simülasyon)';

  @override
  String get singleTapSimulatedConnection => 'Tek Tıkla Simüle Bağlantı';

  @override
  String get dashboard => 'Gösterge Paneli';

  @override
  String get diagnostics => 'Arıza Tespiti';

  @override
  String get liveData => 'Canlı Veri';

  @override
  String get graph => 'Grafik';

  @override
  String get garage => 'Garaj';

  @override
  String get liveDataStream => 'Canlı Veri Akışı';

  @override
  String get engineRpm => 'Motor Devri';

  @override
  String get vehicleSpeed => 'Araç Hızı';

  @override
  String get temperature => 'Hararet';

  @override
  String get throttlePosition => 'Gaz (TPS)';

  @override
  String get batteryVoltage => 'Akü Voltajı';

  @override
  String get engineLoad => 'Motor Yükü';

  @override
  String get intakeAirTemperature => 'Emme Havası';

  @override
  String get manifoldPressure => 'Manifold Basıncı';

  @override
  String get ignitionTiming => 'Ateşleme';

  @override
  String get readChassis => 'Şasi Oku';

  @override
  String get readFaultCodes => 'Arıza Oku';

  @override
  String get clearFaultCodes => 'Arıza Sil';

  @override
  String get exportDataAsJson => 'Verileri JSON Olarak İndir';

  @override
  String get noDataToExport => 'Dışa aktarılacak veri henüz yok!';

  @override
  String get preparingJsonFile => 'JSON dosyası hazırlanıyor...';

  @override
  String jsonExportSuccessful(String filePath) {
    return 'Başarılı!\n$filePath';
  }

  @override
  String get readingVin => 'Şasi numarası okunuyor...';

  @override
  String get vinNumber => 'Şasi Numarası';

  @override
  String get readingFaultCodes => 'Arıza kodları okunuyor...';

  @override
  String get noFaultCodesFound => 'Araçta arıza kodu bulunamadı.';

  @override
  String foundFaultCodes(String codes) {
    return 'Bulunan kodlar:\n$codes';
  }

  @override
  String get faultScan => 'Arıza Taraması';

  @override
  String get clearingFaultCodes => 'Arıza kodları siliniyor...';

  @override
  String get faultCodeClearing => 'Arıza Silme';

  @override
  String get faultCodesCleared => 'Arıza kodları başarıyla silindi!';

  @override
  String get operationFailedOrUnsupported =>
      'İşlem başarısız oldu veya desteklenmiyor.';

  @override
  String get ok => 'TAMAM';

  @override
  String get connectToViewLiveData =>
      'Canlı verileri görebilmek için cihaza bağlanın.';

  @override
  String get waitingForVehicleData => 'Araçtan veri bekleniyor...';

  @override
  String get diagnosticTitle => 'Arıza Teşhis (DTC)';

  @override
  String get noConnection => 'Bağlantı Yok';

  @override
  String get connectFromDashboardForDiagnostics =>
      'Arıza taraması yapabilmek için lütfen Gösterge Paneli üzerinden cihaza bağlanın.';

  @override
  String get electronicControlUnit => 'Elektronik Kontrol Ünitesi (ECU)';

  @override
  String get scanningSystem => 'Sistem taranıyor, lütfen bekleyin...';

  @override
  String get scanCompleted => 'Tarama tamamlandı.';

  @override
  String get startScanToViewFaultRecords =>
      'Arıza kayıtlarını görmek için taramayı başlatın.';

  @override
  String get scanning => 'Taranıyor...';

  @override
  String get scanSystem => 'Sistemi Tara';

  @override
  String get noScanPerformedYet => 'Henüz tarama yapılmadı.';

  @override
  String get systemCleanNoFaults => 'Sistem Temiz! Arıza Bulunamadı.';

  @override
  String get multipleCylinderMisfire => 'Çoklu Silindir Teklemesi';

  @override
  String get multipleCylinderMisfireDescription =>
      'Motorda rastgele tekleme tespit edildi. Buji veya bobini kontrol edin.';

  @override
  String get intakeAirTemperatureSensorFault => 'Emme Havası Sıcaklık Sensörü';

  @override
  String get intakeAirTemperatureSensorFaultDescription =>
      'IAT sensörü devresinde yüksek giriş sinyali tespit edildi.';

  @override
  String get injectorCircuitFault => 'Enjektör Devresi Arızası';

  @override
  String get injectorCircuitFaultDescription =>
      'Silindir enjektör devresinde açık veya kısa devre tespit edildi.';

  @override
  String get unknownFaultCode => 'Bilinmeyen Arıza Kodu';

  @override
  String get unknownFaultCodeDescription =>
      'Tanımlanmamış hata kodu. Servis kılavuzuna başvurun.';

  @override
  String get scanFailed =>
      'Tarama başarısız oldu. ECU bağlantısını kontrol edin.';

  @override
  String get faultCodesClearedSuccessfully =>
      'Arıza kodları ECU belleğinden başarıyla silindi!';

  @override
  String get faultCodesCouldNotBeCleared =>
      'Kodlar silinemedi! Motor çalışmıyorken ve yalnızca kontak açıkken tekrar deneyin.';

  @override
  String get download => 'İndir';

  @override
  String get share => 'Paylaş';

  @override
  String get clearErrorCodes => 'Hata Kodlarını Temizle';

  @override
  String get connectedVehicle => 'Bağlı Araç';

  @override
  String get retrievedFromObdSystem => 'OBD Sisteminden Çekildi';

  @override
  String get reportDownloaded =>
      'Rapor indirildi! Bildirimlerden açabilirsiniz.';

  @override
  String get systemOnline => 'Sistem Çevrimiçi';

  @override
  String get hardwareInformation => 'Donanım Bilgileri';

  @override
  String get vinLabel => 'VIN';

  @override
  String get ecuVersion => 'ECU Sürümü';

  @override
  String get connectionType => 'Bağlantı Türü';

  @override
  String get obdTwoStandard => 'OBD-II Standardı';

  @override
  String get bluetoothSpp => 'Bluetooth SPP';

  @override
  String get applicationSettings => 'Uygulama Ayarları';

  @override
  String get darkMode => 'Karanlık Mod';

  @override
  String get darkModeDescription => 'Uygulamayı karanlık tema ile kullanın.';

  @override
  String get voiceAssistant => 'Sesli Asistan';

  @override
  String get voiceAssistantDescription =>
      'Sesli araç uyarılarını etkinleştirin.';

  @override
  String get languageSetting => 'Dil';

  @override
  String get querying => 'Sorgulanıyor...';

  @override
  String get vinCouldNotBeRead => 'Okunamadı (Bağlantı Yok)';

  @override
  String get performanceTestTitle => '0-100 km/sa Performans Testi';

  @override
  String get vehicleStoppedTestCancelled => 'Araç durdu, test iptal edildi.';

  @override
  String get performanceTestReadyMessage =>
      'ARAÇ DURURKEN TESTE HAZIR (HIZ: 0)\nHareket ettiğiniz an süre başlar.';

  @override
  String get performanceTestRunningMessage =>
      'TEST SÜRÜYOR!\nGazlamaya devam edin!';

  @override
  String get performanceTestFinishedMessage =>
      'TEST TAMAMLANDI!\nSonuç kaydedildi.';

  @override
  String get currentSpeedTitle => 'ANLIK HIZ';

  @override
  String get kilometersPerHour => 'km/sa';

  @override
  String get zeroToHundredTime => '0-100 SÜRESİ';

  @override
  String get topSpeedTitle => 'EN YÜKSEK HIZ';

  @override
  String get resetTest => 'Başa Sar';

  @override
  String secondsValue(String value) {
    return '$value sn';
  }

  @override
  String get telemetryCharts => 'Telemetri Grafikleri';

  @override
  String get connectFromDashboardForTelemetry =>
      'Canlı telemetri grafiklerini görebilmek için lütfen Gösterge Paneli üzerinden cihaza bağlanın.';

  @override
  String get collectingChartData => 'Grafik verisi toplanıyor...';

  @override
  String get engineRpmChartTitle => 'Motor Devri (RPM)';

  @override
  String get vehicleSpeedChartTitle => 'Araç Hızı (km/sa)';

  @override
  String rpmValue(int value) {
    return '$value RPM';
  }

  @override
  String speedValue(int value) {
    return '$value km/sa';
  }

  @override
  String temperatureValue(num value) {
    return '$value °C';
  }

  @override
  String voltageValue(num value) {
    return '$value V';
  }

  @override
  String percentageValue(num value) {
    return '%$value';
  }

  @override
  String pressureValue(num value) {
    return '$value kPa';
  }

  @override
  String degreeValue(num value) {
    return '$value°';
  }

  @override
  String get analyzeWithAiAssistant => 'Yapay Zeka Asistanı ile Analiz Et';

  @override
  String get aiDiagnosisTitle => 'Kestirimci Bakım & AI Teşhis';

  @override
  String get aiDiagnosisDescription =>
      'Ham OBD2 verileri termodinamik modellerle işlenerek sentetik özelliklere dönüştürülür ve TFLite ile anomali tespiti yapılır.';

  @override
  String get aiStartAnalysis => 'Kestirimci Analizi Başlat';

  @override
  String get aiAnalyzing => 'Yapay Zeka Modeli Çalışıyor...';

  @override
  String get aiDerivedMetrics => 'Türetilmiş Sentetik Metrikler';

  @override
  String get aiSyntheticMaf => 'Sentetik MAF';

  @override
  String get aiInstantFuel => 'Anlık Yakıt';

  @override
  String get aiCo2Emission => 'CO2 Salınımı';

  @override
  String get aiEffortRatio => 'Efor Katsayısı';

  @override
  String get aiFaultNormal => 'Normal';

  @override
  String get aiFaultAlternator => 'Alternatör Arızası';

  @override
  String get aiFaultVacuumLeak => 'Vakum Kaçağı';

  @override
  String get aiFaultIdleMisfire => 'Rölanti Tekleme';

  @override
  String get aiFaultUnknown => 'Bilinmeyen Arıza';
}
