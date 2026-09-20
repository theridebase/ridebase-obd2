import 'package:flutter_test/flutter_test.dart';
import 'package:moto_diag_app/data/parsers/live_data_parser.dart';

void main() {
  late LiveDataParser parser;

  setUp(() {
    parser = LiveDataParser();
  });

  group(
    'LiveDataParser - RPM',
        () {
      test(
        '41 0C 1A F8 cevabını doğru RPM olarak parse etmeli',
            () {
          final data = parser.parse(
            '41 0C 1A F8',
            hz: 4,
          );

          // 0x1AF8 = 6904
          // 6904 / 4 = 1726 RPM
          expect(
            data.rpm,
            1726.0,
          );

          expect(
            data.hz,
            4,
          );
        },
      );

      test(
        'RPM 0 cevabını doğru parse etmeli',
            () {
          final data = parser.parse(
            '41 0C 00 00',
            hz: 1,
          );

          expect(
            data.rpm,
            0.0,
          );
        },
      );
    },
  );

  group(
    'LiveDataParser - Speed',
        () {
      test(
        '41 0D 32 cevabını 50 km/h olarak parse etmeli',
            () {
          final data = parser.parse(
            '41 0D 32',
            hz: 3,
          );

          expect(
            data.speed,
            50.0,
          );
        },
      );
    },
  );

  group(
    'LiveDataParser - Coolant Temperature',
        () {
      test(
        '41 05 64 cevabını 60 derece olarak parse etmeli',
            () {
          final data = parser.parse(
            '41 05 64',
            hz: 2,
          );

          // 0x64 = 100
          // 100 - 40 = 60
          expect(
            data.engineTemp,
            60.0,
          );
        },
      );
    },
  );

  group(
    'LiveDataParser - Throttle Position',
        () {
      test(
        '41 11 FF cevabını yüzde 100 olarak parse etmeli',
            () {
          final data = parser.parse(
            '41 11 FF',
            hz: 2,
          );

          expect(
            data.throttlePosition,
            closeTo(
              100.0,
              0.001,
            ),
          );
        },
      );

      test(
        '41 11 00 cevabını yüzde 0 olarak parse etmeli',
            () {
          final data = parser.parse(
            '41 11 00',
            hz: 2,
          );

          expect(
            data.throttlePosition,
            0.0,
          );
        },
      );
    },
  );

  group(
    'LiveDataParser - Engine Load',
        () {
      test(
        '41 04 80 cevabını yaklaşık yüzde 50.2 olarak parse etmeli',
            () {
          final data = parser.parse(
            '41 04 80',
            hz: 2,
          );

          expect(
            data.engineLoad,
            closeTo(
              50.196,
              0.01,
            ),
          );
        },
      );
    },
  );

  group(
    'LiveDataParser - MAP',
        () {
      test(
        '41 0B 41 cevabını 65 kPa olarak parse etmeli',
            () {
          final data = parser.parse(
            '41 0B 41',
            hz: 2,
          );

          expect(
            data.manifoldPressure,
            65.0,
          );
        },
      );
    },
  );

  group(
    'LiveDataParser - Timing Advance',
        () {
      test(
        '41 0E 80 cevabını 0 derece olarak parse etmeli',
            () {
          final data = parser.parse(
            '41 0E 80',
            hz: 2,
          );

          // 128 / 2 - 64 = 0
          expect(
            data.timingAdvance,
            0.0,
          );
        },
      );

      test(
        '41 0E A0 cevabını 16 derece olarak parse etmeli',
            () {
          final data = parser.parse(
            '41 0E A0',
            hz: 2,
          );

          // 160 / 2 - 64 = 16
          expect(
            data.timingAdvance,
            16.0,
          );
        },
      );
    },
  );

  group(
    'LiveDataParser - Intake Air Temperature',
        () {
      test(
        '41 0F 50 cevabını 40 derece olarak parse etmeli',
            () {
          final data = parser.parse(
            '41 0F 50',
            hz: 2,
          );

          // 0x50 = 80
          // 80 - 40 = 40
          expect(
            data.intakeAirTemp,
            40.0,
          );
        },
      );
    },
  );

  group(
    'LiveDataParser - Voltage',
        () {
      test(
        '12.6V cevabını doğru parse etmeli',
            () {
          final data = parser.parse(
            '12.6V',
            hz: 1,
          );

          expect(
            data.voltage,
            12.6,
          );
        },
      );

      test(
        '13.85 V cevabındaki boşluğu desteklemeli',
            () {
          final data = parser.parse(
            '13.85 V',
            hz: 1,
          );

          expect(
            data.voltage,
            13.85,
          );
        },
      );
    },
  );

  group(
    'LiveDataParser - State',
        () {
      test(
        'farklı PID cevaplarında önceki değerleri korumalı',
            () {
          parser.parse(
            '41 0C 1A F8',
            hz: 1,
          );

          final data = parser.parse(
            '41 0D 32',
            hz: 2,
          );

          expect(
            data.rpm,
            1726.0,
          );

          expect(
            data.speed,
            50.0,
          );
        },
      );

      test(
        'reset sonrası bütün değerler sıfırlanmalı',
            () {
          parser.parse(
            '41 0C 1A F8',
            hz: 1,
          );

          parser.parse(
            '41 0D 32',
            hz: 1,
          );

          parser.parse(
            '12.6V',
            hz: 1,
          );

          parser.reset();

          final data = parser.parse(
            'NO DATA',
            hz: 0,
          );

          expect(
            data.rpm,
            0.0,
          );

          expect(
            data.speed,
            0.0,
          );

          expect(
            data.voltage,
            0.0,
          );
        },
      );

      test(
        'tanınmayan response son bilinen değerleri bozmamalı',
            () {
          parser.parse(
            '41 0D 32',
            hz: 1,
          );

          final data = parser.parse(
            'NO DATA',
            hz: 1,
          );

          expect(
            data.speed,
            50.0,
          );
        },
      );
    },
  );

  group(
    'LiveDataParser - Raw Data',
        () {
      test(
        'rawHex normalize edilmiş response içermeli',
            () {
          final data = parser.parse(
            '41 0C 1A F8\r\n',
            hz: 3,
          );

          expect(
            data.rawHex,
            '410C1AF8',
          );
        },
      );
    },
  );
}