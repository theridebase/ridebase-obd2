import 'package:flutter_test/flutter_test.dart';
import 'package:moto_diag_app/data/parsers/vin_parser.dart';

void main() {
  late VinParser parser;

  setUp(() {
    parser = VinParser();
  });

  group(
    'VinParser - Standard OBD-II 0902',
        () {
      test(
        'gerçek multi-line VIN cevabını doğru parse etmeli',
            () {
          const String response = '''
014
0: 49 02 01 56 42 4B
1: 4A 47 44 34 30 37 50
2: 4E 30 30 32 38 32 36
''';

          final String result = parser.parseStandardObdVin(
            response,
          );

          expect(
            result,
            'VBKJGD407PN002826',
          );
        },
      );

      test(
        'tek satırlı 0902 cevabını doğru parse etmeli',
            () {
          const String response =
              '49 02 01 56 42 4B 4A 47 44 34 30 37 50 4E 30 30 32 38 32 36';

          final String result = parser.parseStandardObdVin(
            response,
          );

          expect(
            result,
            'VBKJGD407PN002826',
          );
        },
      );

      test(
        'NO DATA cevabında NO DATA dönmeli',
            () {
          expect(
            parser.parseStandardObdVin(
              'NO DATA',
            ),
            'NO DATA',
          );
        },
      );

      test(
        '0902 positive header yoksa NO DATA dönmeli',
            () {
          expect(
            parser.parseStandardObdVin(
              '41 0C 0F A0',
            ),
            'NO DATA',
          );
        },
      );

      test(
        '17 karakter olmayan VIN geçersiz sayılmalı',
            () {
          const String response =
              '49 02 01 56 42 4B 4A 47 44';

          expect(
            parser.parseStandardObdVin(
              response,
            ),
            'NO DATA',
          );
        },
      );

      test(
        'I karakteri içeren VIN geçersiz sayılmalı',
            () {
          const String response =
              '49 02 01 41 42 43 44 45 46 47 48 49 4A 4B 4C 4D 4E 50 52 53';

          expect(
            parser.parseStandardObdVin(
              response,
            ),
            'NO DATA',
          );
        },
      );
    },
  );

  group(
    'VinParser - UDS 22F190',
        () {
      test(
        '62 F1 90 cevabını doğru VIN olarak parse etmeli',
            () {
          const String response =
              '62 F1 90 56 42 4B 4A 47 44 34 30 37 50 4E 30 30 32 38 32 36';

          final String result = parser.parseUdsVin(
            response,
          );

          expect(
            result,
            'VBKJGD407PN002826',
          );
        },
      );

      test(
        'CAN header bulunan UDS cevabını doğru parse etmeli',
            () {
          const String response =
              '7E9 14 62 F1 90 56 42 4B 4A 47 44 34 30 37 50 4E 30 30 32 38 32 36';

          final String result = parser.parseUdsVin(
            response,
          );

          expect(
            result,
            'VBKJGD407PN002826',
          );
        },
      );

      test(
        '7F 22 11 negative response için NO DATA dönmeli',
            () {
          expect(
            parser.parseUdsVin(
              '7F 22 11',
            ),
            'NO DATA',
          );
        },
      );

      test(
        '7F 22 22 negative response için NO DATA dönmeli',
            () {
          expect(
            parser.parseUdsVin(
              '7F 22 22',
            ),
            'NO DATA',
          );
        },
      );

      test(
        '62 F1 90 header yoksa NO DATA dönmeli',
            () {
          expect(
            parser.parseUdsVin(
              '50 03',
            ),
            'NO DATA',
          );
        },
      );

      test(
        'ERROR cevabında NO DATA dönmeli',
            () {
          expect(
            parser.parseUdsVin(
              'ERROR',
            ),
            'NO DATA',
          );
        },
      );
    },
  );

  group(
    'VinParser - Validasyon',
        () {
      test(
        'padding byte bulunan VIN temizlenmeli',
            () {
          const String response =
              '62 F1 90 00 FF 56 42 4B 4A 47 44 34 30 37 50 4E 30 30 32 38 32 36 00 FF';

          final String result = parser.parseUdsVin(
            response,
          );

          expect(
            result,
            'VBKJGD407PN002826',
          );
        },
      );

      test(
        'boş response NO DATA dönmeli',
            () {
          expect(
            parser.parseStandardObdVin(
              '',
            ),
            'NO DATA',
          );

          expect(
            parser.parseUdsVin(
              '',
            ),
            'NO DATA',
          );
        },
      );
    },
  );
}