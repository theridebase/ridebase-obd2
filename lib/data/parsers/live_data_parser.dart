import '../../domain/entities/obd_data_entity.dart';

class LiveDataParser {
  double _lastRpm = 0.0;
  double _lastSpeed = 0.0;
  double _lastTemp = 0.0;
  double _lastTps = 0.0;

  double _lastEngineLoad = 0.0;
  double _lastMap = 0.0;
  double _lastTimingAdvance = 0.0;
  double _lastIntakeAir = 0.0;
  double _lastVoltage = 0.0;

  // ==============================================================
  // LIVE OBD RESPONSE PARSER
  //
  // Repository ham ELM327 cevabını buraya gönderir.
  // Parser cevabın hangi PID'e ait olduğunu tespit eder,
  // ilgili değeri günceller ve son canlı veri durumunu döndürür.
  //
  // Örneğin:
  //
  // 41 0C 1A F8 -> RPM
  // 41 0D 32    -> Speed
  // 41 05 64    -> Coolant
  // 12.6V       -> Adapter voltage
  // ==============================================================

  ObdDataEntity parse(
      String response, {
        required int hz,
      }) {
    final String cleanData = _normalizeResponse(
      response,
    );

    // ============================================================
    // ELM327 VOLTAJ CEVABI
    //
    // Örnek:
    // 12.6V
    // ============================================================

    _parseVoltage(
      response,
    );

    try {
      // ==========================================================
      // RPM - PID 010C
      //
      // Response:
      // 41 0C A B
      //
      // Formula:
      // ((A * 256) + B) / 4
      // ==========================================================

      if (cleanData.contains('410C')) {
        final int index = cleanData.indexOf('410C') + 4;

        if (cleanData.length >= index + 4) {
          final int a = _parseHexByte(
            cleanData.substring(
              index,
              index + 2,
            ),
          );

          final int b = _parseHexByte(
            cleanData.substring(
              index + 2,
              index + 4,
            ),
          );

          _lastRpm = ((a * 256) + b) / 4.0;
        }
      }

      // ==========================================================
      // SPEED - PID 010D
      //
      // Response:
      // 41 0D A
      //
      // Formula:
      // A km/h
      // ==========================================================

      else if (cleanData.contains('410D')) {
        final int index = cleanData.indexOf('410D') + 4;

        if (cleanData.length >= index + 2) {
          _lastSpeed = _parseHexByte(
            cleanData.substring(
              index,
              index + 2,
            ),
          ).toDouble();
        }
      }

      // ==========================================================
      // COOLANT TEMPERATURE - PID 0105
      //
      // Response:
      // 41 05 A
      //
      // Formula:
      // A - 40
      // ==========================================================

      else if (cleanData.contains('4105')) {
        final int index = cleanData.indexOf('4105') + 4;

        if (cleanData.length >= index + 2) {
          final int a = _parseHexByte(
            cleanData.substring(
              index,
              index + 2,
            ),
          );

          _lastTemp = (a - 40).toDouble();
        }
      }

      // ==========================================================
      // THROTTLE POSITION - PID 0111
      //
      // Response:
      // 41 11 A
      //
      // Formula:
      // A * 100 / 255
      // ==========================================================

      else if (cleanData.contains('4111')) {
        final int index = cleanData.indexOf('4111') + 4;

        if (cleanData.length >= index + 2) {
          final int a = _parseHexByte(
            cleanData.substring(
              index,
              index + 2,
            ),
          );

          _lastTps = a * 100 / 255;
        }
      }

      // ==========================================================
      // ENGINE LOAD - PID 0104
      //
      // Response:
      // 41 04 A
      //
      // Formula:
      // A * 100 / 255
      // ==========================================================

      else if (cleanData.contains('4104')) {
        final int index = cleanData.indexOf('4104') + 4;

        if (cleanData.length >= index + 2) {
          final int a = _parseHexByte(
            cleanData.substring(
              index,
              index + 2,
            ),
          );

          _lastEngineLoad = a * 100 / 255;
        }
      }

      // ==========================================================
      // MANIFOLD ABSOLUTE PRESSURE - PID 010B
      //
      // Response:
      // 41 0B A
      //
      // Formula:
      // A kPa
      // ==========================================================

      else if (cleanData.contains('410B')) {
        final int index = cleanData.indexOf('410B') + 4;

        if (cleanData.length >= index + 2) {
          _lastMap = _parseHexByte(
            cleanData.substring(
              index,
              index + 2,
            ),
          ).toDouble();
        }
      }

      // ==========================================================
      // TIMING ADVANCE - PID 010E
      //
      // Response:
      // 41 0E A
      //
      // Formula:
      // A / 2 - 64
      // ==========================================================

      else if (cleanData.contains('410E')) {
        final int index = cleanData.indexOf('410E') + 4;

        if (cleanData.length >= index + 2) {
          final int a = _parseHexByte(
            cleanData.substring(
              index,
              index + 2,
            ),
          );

          _lastTimingAdvance = a / 2.0 - 64.0;
        }
      }

      // ==========================================================
      // INTAKE AIR TEMPERATURE - PID 010F
      //
      // Response:
      // 41 0F A
      //
      // Formula:
      // A - 40
      // ==========================================================

      else if (cleanData.contains('410F')) {
        final int index = cleanData.indexOf('410F') + 4;

        if (cleanData.length >= index + 2) {
          final int a = _parseHexByte(
            cleanData.substring(
              index,
              index + 2,
            ),
          );

          _lastIntakeAir = (a - 40).toDouble();
        }
      }
    } catch (_) {
      // Tek bir bozuk PID cevabı mevcut son değerleri bozmamalı.
      //
      // Repository canlı akışa devam edeceği için burada exception
      // fırlatmak yerine önceki değerleri koruyoruz.
    }

    return ObdDataEntity(
      rpm: _lastRpm,
      speed: _lastSpeed,
      engineTemp: _lastTemp,
      throttlePosition: _lastTps,
      voltage: _lastVoltage,
      engineLoad: _lastEngineLoad,
      manifoldPressure: _lastMap,
      timingAdvance: _lastTimingAdvance,
      intakeAirTemp: _lastIntakeAir,
      rawHex: cleanData,
      hz: hz,
    );
  }

  // ==============================================================
  // VOLTAJ PARSER
  // ==============================================================

  void _parseVoltage(
      String response,
      ) {
    final RegExpMatch? match = RegExp(
      r'([0-9]+(?:\.[0-9]+)?)\s*V',
      caseSensitive: false,
    ).firstMatch(
      response,
    );

    if (match == null) {
      return;
    }

    final double? voltage = double.tryParse(
      match.group(1)!,
    );

    if (voltage != null) {
      _lastVoltage = voltage;
    }
  }

  // ==============================================================
  // RESPONSE NORMALIZATION
  //
  // "41 0C 1A F8\r\n"
  //
  // ->
  //
  // "410C1AF8"
  // ==============================================================

  String _normalizeResponse(
      String response,
      ) {
    return response
        .replaceAll(
      RegExp(r'[\s\r\n]'),
      '',
    )
        .toUpperCase();
  }

  // ==============================================================
  // HEX BYTE PARSER
  // ==============================================================

  int _parseHexByte(
      String value,
      ) {
    return int.parse(
      value,
      radix: 16,
    );
  }

  // ==============================================================
  // PARSER STATE RESET
  //
  // Yeni motosiklete bağlanıldığında eski motosikletin son değerleri
  // yeni bağlantıya taşınmasın diye kullanılabilir.
  // ==============================================================

  void reset() {
    _lastRpm = 0.0;
    _lastSpeed = 0.0;
    _lastTemp = 0.0;
    _lastTps = 0.0;

    _lastEngineLoad = 0.0;
    _lastMap = 0.0;
    _lastTimingAdvance = 0.0;
    _lastIntakeAir = 0.0;
    _lastVoltage = 0.0;
  }
}