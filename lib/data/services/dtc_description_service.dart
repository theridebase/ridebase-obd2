import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:moto_diag_app/l10n/app_localizations.dart';

class DtcDescriptionService {
  DtcDescriptionService();

  Map<String, Map<String, String>>? _cachedDictionary;

  // ==============================================================
  // JSON DTC VERİTABANINI YÜKLE
  //
  // İlk çağrıda JSON asset okunur.
  // Sonraki sorgularda tekrar dosya okumamak için bellekte tutulur.
  // ==============================================================

  Future<Map<String, Map<String, String>>> _loadDictionary() async {
    if (_cachedDictionary != null) {
      return _cachedDictionary!;
    }

    final String jsonString = await rootBundle.loadString(
      'assets/dtc/generic_powertrain_codes.json',
    );

    final Map<String, dynamic> decoded =
    jsonDecode(jsonString) as Map<String, dynamic>;

    final Map<String, Map<String, String>> dictionary = {};

    decoded.forEach((String rawCode, dynamic rawData) {
      if (rawData is! Map<String, dynamic>) {
        return;
      }

      final String code = rawCode.trim().toUpperCase();

      dictionary[code] = {
        'title_tr': rawData['title_tr']?.toString() ?? '',
        'title_en': rawData['title_en']?.toString() ?? '',
        'description_tr':
        rawData['description_tr']?.toString() ?? '',
        'description_en':
        rawData['description_en']?.toString() ?? '',
        'color': rawData['color']?.toString() ?? 'orange',
      };
    });

    _cachedDictionary = dictionary;

    return dictionary;
  }

  // ==============================================================
  // UYGULAMA DİLİNİ BELİRLE
  // ==============================================================

  String _getLanguageCode(AppLocalizations l10n) {
    return l10n.localeName.toLowerCase().startsWith('tr')
        ? 'tr'
        : 'en';
  }

  // ==============================================================
  // RAW DTC KODLARINI UI MODELİNE ÇEVİR
  //
  // Ör:
  //
  // [P0118]
  //
  // JSON:
  // P0118 -> title_tr / title_en / description / color
  //
  // UI:
  // {
  //   code: P0118,
  //   title: ...,
  //   description: ...,
  //   color: red
  // }
  // ==============================================================

  Future<List<Map<String, String>>> mapCodes(
      List<String> rawCodes,
      AppLocalizations l10n,
      ) async {
    final Map<String, Map<String, String>> dictionary =
    await _loadDictionary();

    final String languageCode = _getLanguageCode(l10n);

    return rawCodes.map((String rawCode) {
      final String code = rawCode.trim().toUpperCase();
      final Map<String, String>? data = dictionary[code];

      if (data != null) {
        final String title =
            data['title_$languageCode']?.trim() ?? '';

        final String description =
            data['description_$languageCode']?.trim() ?? '';

        return {
          'code': code,
          'title': title.isNotEmpty
              ? title
              : l10n.unknownFaultCode,
          'description': description.isNotEmpty
              ? description
              : '${l10n.unknownFaultCodeDescription} (Kod: $code)',
          'color': data['color'] ?? 'orange',
        };
      }

      return {
        'code': code,
        'title': l10n.unknownFaultCode,
        'description':
        '${l10n.unknownFaultCodeDescription} (Kod: $code)',
        'color': 'orange',
      };
    }).toList();
  }

  // ==============================================================
  // TEK DTC KODU VERİTABANINDA VAR MI?
  // ==============================================================

  Future<bool> containsCode(String rawCode) async {
    final Map<String, Map<String, String>> dictionary =
    await _loadDictionary();

    final String code = rawCode.trim().toUpperCase();

    return dictionary.containsKey(code);
  }

  // ==============================================================
  // VERİTABANINDA KAÇ KOD VAR?
  //
  // Debug / test amacıyla faydalı olabilir.
  // ==============================================================

  Future<int> getCodeCount() async {
    final Map<String, Map<String, String>> dictionary =
    await _loadDictionary();

    return dictionary.length;
  }

  // ==============================================================
  // CACHE TEMİZLE
  //
  // Normal kullanımda gerekmez.
  // Unit test veya geliştirme sırasında kullanılabilir.
  // ==============================================================

  void clearCache() {
    _cachedDictionary = null;
  }
}