import 'package:flutter_bloc/flutter_bloc.dart';

class LocalizationCubit extends Cubit<String> {
  LocalizationCubit() : super('tr');

  void changeLanguage(String langCode) {
    if (langCode == 'tr' || langCode == 'en') {
      emit(langCode);
    }
  }

  static final Map<String, Map<String, String>> _localizedValues = {
    'tr': {
      // Genel & Menü
      'app_title': 'Ridebase Moto-Diag',
      'dashboard': 'Gösterge',
      'diagnostic': 'Teşhis',
      'live_data': 'Canlı Veri',
      'graph': 'Grafik',
      'garage': 'Garaj',

      // Dashboard Ekranı
      'perf_test': 'Performans Testi (0-100 km/h)',
      'vehicle_speed': 'ARAÇ HIZI',
      'engine_temp': 'HARARET',
      'throttle': 'GAZ (TPS)',
      'voltage': 'VOLTAJ',

      // Canlı Veri Ekranı
      'live_data_title': 'Canlı Veri Akışı',
      'rpm_label': 'Motor Devri',
      'speed_label': 'Araç Hızı',
      'temp_label': 'Hararet',
      'tps_label': 'Gaz (TPS)',
      'battery_label': 'Akü Voltajı',
      'load_label': 'Motor Yükü',
      'intake_label': 'Emme Havası',
      'manifold_label': 'Manifold',
      'btn_vin': 'Şasi Oku',
      'btn_dtc': 'Arıza Oku',
      'btn_clear': 'Arıza Sil',

      // Teşhis (Diagnostic) Ekranı
      'dtc_title': 'Arıza Teşhis (DTC)',
      'ecu_title': 'Elektronik Kontrol Ünitesi (ECU)',
      'scan_prompt': 'Arıza kayıtlarını görmek için taramayı başlatın.',
      'scan_btn': 'Sistemi Tara',
      'scan_done': 'Tarama tamamlandı.',
      'no_scan_yet': 'Henüz tarama yapılmadı.',
      'download_btn': 'İndir',
      'share_btn': 'Paylaş',
      'clear_dtc_btn': 'Hata Kodlarını Temizle',

      // Garaj & Ayarlar Ekranı
      'garage_title': 'Garajım & Ayarlar',
      'connected_vehicle': 'Bağlı Araç',
      'system_online': 'Sistem Durumu: Çevrimiçi',
      'hw_info': 'Sistem ve Donanım Bilgileri',
      'vin_label': 'Şasi Numarası (VIN)',
      'ecu_version': 'ECU Versiyonu',
      'connection_type': 'Bağlantı',
      'app_settings': 'Uygulama Ayarları',
      'dark_mode': 'Karanlık Mod',
      'dark_mode_desc': 'Göz yormayan arayüz',
      'voice_assistant': 'Sesli Asistan & Uyarılar',
      'voice_desc': 'Tehlike anında sesli bildirimler okur',
      'lang_setting': 'Dil / Language',

      // Grafik (Telemetry) Ekranı
      'graph_title': 'Telemetri Grafikleri',
    },
    'en': {
      // General & Menu
      'app_title': 'Ridebase Moto-Diag',
      'dashboard': 'Dashboard',
      'diagnostic': 'Diagnostic',
      'live_data': 'Live Data',
      'graph': 'Graph',
      'garage': 'Garage',

      // Dashboard Screen
      'perf_test': 'Performance Test (0-100 km/h)',
      'vehicle_speed': 'VEHICLE SPEED',
      'engine_temp': 'ENGINE TEMP',
      'throttle': 'THROTTLE (TPS)',
      'voltage': 'VOLTAGE',

      // Live Data Screen
      'live_data_title': 'Live Data Stream',
      'rpm_label': 'Engine RPM',
      'speed_label': 'Vehicle Speed',
      'temp_label': 'Engine Temp',
      'tps_label': 'Throttle (TPS)',
      'battery_label': 'Battery Voltage',
      'load_label': 'Engine Load',
      'intake_label': 'Intake Air',
      'manifold_label': 'Manifold',
      'btn_vin': 'Read VIN',
      'btn_dtc': 'Read DTC',
      'btn_clear': 'Clear DTC',

      // Diagnostic Screen
      'dtc_title': 'Diagnostic Trouble Codes',
      'ecu_title': 'Electronic Control Unit (ECU)',
      'scan_prompt': 'Start scan to view diagnostic records.',
      'scan_btn': 'Scan System',
      'scan_done': 'Scan completed.',
      'no_scan_yet': 'No scan performed yet.',
      'download_btn': 'Download',
      'share_btn': 'Share',
      'clear_dtc_btn': 'Clear Error Codes',

      // Garage & Settings Screen
      'garage_title': 'Garage & Settings',
      'connected_vehicle': 'Connected Vehicle',
      'system_online': 'System Status: Online',
      'hw_info': 'System & Hardware Info',
      'vin_label': 'Vehicle ID (VIN)',
      'ecu_version': 'ECU Version',
      'connection_type': 'Connection',
      'app_settings': 'App Settings',
      'dark_mode': 'Dark Mode',
      'dark_mode_desc': 'Easy on the eyes UI',
      'voice_assistant': 'Voice Assistant & Alerts',
      'voice_desc': 'Reads voice alerts on danger',
      'lang_setting': 'Language / Dil',

      // Graph (Telemetry) Screen
      'graph_title': 'Telemetry Graphs',
    },
  };

  String translate(String key) {
    return _localizedValues[state]?[key] ?? _localizedValues['tr']?[key] ?? key;
  }
}