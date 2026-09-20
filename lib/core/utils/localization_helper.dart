import 'package:flutter/material.dart';

class LocalizationHelper {
  // Varsayılan dil Türkçe
  static String _currentLang = 'tr';

  static void setLanguage(String langCode) {
    if (langCode == 'tr' || langCode == 'en') {
      _currentLang = langCode;
    }
  }

  static String get currentLang => _currentLang;

  // Sözlük Havuzu
  static final Map<String, Map<String, String>> _localizedValues = {
    'tr': {
      'app_title': 'Ridebase Moto Diag',
      'dashboard': 'Gösterge',
      'diagnostic': 'Teşhis',
      'live_data': 'Canlı Veri',
      'graph': 'Grafik',
      'garage': 'Garaj',
      'rpm': 'Motor Devri',
      'speed': 'Araç Hızı',
      'temp': 'Hararet',
      'tps': 'Gaz (TPS)',
      'battery': 'Akü Voltajı',
      'load': 'Motor Yükü',
      'intake_air': 'Emme Havası',
      'manifold': 'Manifold',
      'scan_system': 'Sistemi Tara',
      'scan_vin': 'Şasi Oku',
      'read_dtc': 'Arıza Oku',
      'clear_dtc': 'Arıza Sil',
      'connected': 'Sistem Durumu: Çevrimiçi',
      'disconnected': 'Sistem Durumu: Çevrimdışı',
    },
    'en': {
      'app_title': 'Ridebase Moto Diag',
      'dashboard': 'Dashboard',
      'diagnostic': 'Diagnostic',
      'live_data': 'Live Data',
      'graph': 'Graph',
      'garage': 'Garage',
      'rpm': 'Engine RPM',
      'speed': 'Vehicle Speed',
      'temp': 'Engine Temp',
      'tps': 'Throttle (TPS)',
      'battery': 'Battery Voltage',
      'load': 'Engine Load',
      'intake_air': 'Intake Air',
      'manifold': 'Manifold',
      'scan_system': 'Scan System',
      'scan_vin': 'Read VIN',
      'read_dtc': 'Read DTC',
      'clear_dtc': 'Clear DTC',
      'connected': 'System Status: Online',
      'disconnected': 'System Status: Offline',
    },
  };

  static String translate(String key) {
    return _localizedValues[_currentLang]?[key] ?? _localizedValues['tr']?[key] ?? key;
  }
}

// Kolay kullanım için kısa yol fonksiyonu
String tr(String key) => LocalizationHelper.translate(key);