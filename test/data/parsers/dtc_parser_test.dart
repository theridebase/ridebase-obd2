import 'package:flutter_test/flutter_test.dart';
import 'package:moto_diag_app/data/parsers/dtc_parser.dart';

void main() {
  late DtcParser parser;

  setUp(() {
    parser = DtcParser();
  });

  // ==============================================================
  // MODE 03 - STORED DTC
  // ==============================================================

  group('DtcParser - Mode 03', () {
    test('43 01 05 cevabını P0105 olarak parse etmeli', () {
      final result = parser.parseMode03Response(
        '43 01 05',
      );

      expect(result, ['P0105']);
    });

    test('43 03 00 cevabını P0300 olarak parse etmeli', () {
      final result = parser.parseMode03Response(
        '43 03 00',
      );

      expect(result, ['P0300']);
    });

    test('birden fazla DTC doğru parse edilmeli', () {
      final result = parser.parseMode03Response(
        '43 03 00 01 13',
      );

      expect(
        result,
        [
          'P0300',
          'P0113',
        ],
      );
    });

    test('header bulunan CAN cevabını doğru parse etmeli', () {
      final result = parser.parseMode03Response(
        '7E8 06 43 01 05 00 00 00',
      );

      expect(result, ['P0105']);
    });

    test('43 00 00 00 cevabı DTC yok olarak kabul edilmeli', () {
      final result = parser.parseMode03Response(
        '43 00 00 00',
      );

      expect(result, isEmpty);
    });

    test('sadece 43 cevabı DTC yok olarak kabul edilmeli', () {
      final result = parser.parseMode03Response(
        '43',
      );

      expect(result, isEmpty);
    });

    test('NO DATA cevabı exception üretmeli', () {
      expect(
            () => parser.parseMode03Response(
          'NO DATA',
        ),
        throwsA(isA<FormatException>()),
      );
    });

    test('STOPPED cevabı exception üretmeli', () {
      expect(
            () => parser.parseMode03Response(
          'STOPPED',
        ),
        throwsA(isA<FormatException>()),
      );
    });

    test('CAN ERROR cevabı exception üretmeli', () {
      expect(
            () => parser.parseMode03Response(
          'CAN ERROR',
        ),
        throwsA(isA<FormatException>()),
      );
    });

    test('Mode 03 negative response exception üretmeli', () {
      expect(
            () => parser.parseMode03Response(
          '7F 03 11',
        ),
        throwsA(isA<FormatException>()),
      );
    });

    test('header ile gelen negative response exception üretmeli', () {
      expect(
            () => parser.parseMode03Response(
          '7E8 03 7F 03 11',
        ),
        throwsA(isA<FormatException>()),
      );
    });

    test('Mode 03 cevabında 43 yoksa exception üretmeli', () {
      expect(
            () => parser.parseMode03Response(
          '41 0C 0F A0',
        ),
        throwsA(isA<FormatException>()),
      );
    });

    // ============================================================
    // MULTI ECU
    // ============================================================

    test('birden fazla ECU cevabı birbirine karıştırılmamalı', () {
      final result = parser.parseMode03Response(
        '''
7E8 06 43 01 05 00 00 00
7E9 06 43 03 00 00 00 00
''',
      );

      expect(
        result,
        [
          'P0105',
          'P0300',
        ],
      );
    });

    test('aynı DTC birden fazla ECU tarafından gelirse tekrar edilmemeli', () {
      final result = parser.parseMode03Response(
        '''
7E8 06 43 01 05 00 00 00
7E9 06 43 01 05 00 00 00
''',
      );

      expect(
        result,
        ['P0105'],
      );
    });

    // ============================================================
    // ISO-TP MULTI-FRAME
    //
    // Toplam payload:
    //
    // 43
    // 01 05 -> P0105
    // 03 00 -> P0300
    // 01 13 -> P0113
    // 00 00 -> padding
    //
    // Payload toplam uzunluğu = 9 byte
    // ============================================================

    test('ISO-TP multi-frame Mode 03 cevabı doğru birleştirilmeli', () {
      final result = parser.parseMode03Response(
        '''
7E8 10 09 43 01 05 03 00 01
7E8 21 13 00 00 00 00 00 00
''',
      );

      expect(
        result,
        [
          'P0105',
          'P0300',
          'P0113',
        ],
      );
    });

    test('first frame olmadan gelen consecutive frame kullanılmamalı', () {
      expect(
            () => parser.parseMode03Response(
          '7E8 21 43 01 05 00 00 00 00',
        ),
        throwsA(isA<FormatException>()),
      );
    });

    // ============================================================
    // ELM327 METİN / ECHO
    // ============================================================

    test('ELM327 komut echo satırı parse işlemini bozmamalı', () {
      final result = parser.parseMode03Response(
        '''
03
43 01 05
>
''',
      );

      expect(
        result,
        ['P0105'],
      );
    });

    test('SEARCHING satırı parse işlemini bozmamalı', () {
      final result = parser.parseMode03Response(
        '''
SEARCHING...
43 01 05
>
''',
      );

      expect(
        result,
        ['P0105'],
      );
    });

    test('ELM multiline sıra numarası temizlenebilmeli', () {
      final result = parser.parseMode03Response(
        '''
0: 43 01 05 03 00
''',
      );

      expect(
        result,
        [
          'P0105',
          'P0300',
        ],
      );
    });
  });

  // ==============================================================
  // DTC BYTE DECODE
  // ==============================================================

  group('DtcParser - DTC Byte Decode', () {
    test('01 05 -> P0105', () {
      expect(
        parser.decodeDtcBytes(
          0x01,
          0x05,
        ),
        'P0105',
      );
    });

    test('03 00 -> P0300', () {
      expect(
        parser.decodeDtcBytes(
          0x03,
          0x00,
        ),
        'P0300',
      );
    });

    test('01 13 -> P0113', () {
      expect(
        parser.decodeDtcBytes(
          0x01,
          0x13,
        ),
        'P0113',
      );
    });

    test('C tipi DTC doğru decode edilmeli', () {
      expect(
        parser.decodeDtcBytes(
          0x40,
          0x01,
        ),
        'C0001',
      );
    });

    test('B tipi DTC doğru decode edilmeli', () {
      expect(
        parser.decodeDtcBytes(
          0x80,
          0x01,
        ),
        'B0001',
      );
    });

    test('U tipi DTC doğru decode edilmeli', () {
      expect(
        parser.decodeDtcBytes(
          0xC0,
          0x01,
        ),
        'U0001',
      );
    });

    test('0xFF üzerindeki byte değeri kabul edilmemeli', () {
      expect(
            () => parser.decodeDtcBytes(
          0x100,
          0x00,
        ),
        throwsArgumentError,
      );
    });

    test('negatif byte değeri kabul edilmemeli', () {
      expect(
            () => parser.decodeDtcBytes(
          -1,
          0x00,
        ),
        throwsArgumentError,
      );
    });
  });

  // ==============================================================
  // MODE 04 - CLEAR DTC
  // ==============================================================

  group('DtcParser - Mode 04', () {
    test('44 cevabı başarılı kabul edilmeli', () {
      expect(
        parser.isClearDtcSuccessful(
          '44',
        ),
        true,
      );
    });

    test('header ile gelen 44 cevabı başarılı kabul edilmeli', () {
      expect(
        parser.isClearDtcSuccessful(
          '7E8 01 44',
        ),
        true,
      );
    });

    test('Mode 04 echo cevabı sonucu bozmamalı', () {
      expect(
        parser.isClearDtcSuccessful(
          '''
04
44
>
''',
        ),
        true,
      );
    });

    test('header ile gelen negative Mode 04 başarısız olmalı', () {
      expect(
        parser.isClearDtcSuccessful(
          '7E8 03 7F 04 22',
        ),
        false,
      );
    });

    test('7F 04 22 başarısız kabul edilmeli', () {
      expect(
        parser.isClearDtcSuccessful(
          '7F 04 22',
        ),
        false,
      );
    });

    test('NO DATA başarısız kabul edilmeli', () {
      expect(
        parser.isClearDtcSuccessful(
          'NO DATA',
        ),
        false,
      );
    });

    test('STOPPED başarısız kabul edilmeli', () {
      expect(
        parser.isClearDtcSuccessful(
          'STOPPED',
        ),
        false,
      );
    });

    test('alakasız Mode 01 cevabı clear başarılı sayılmamalı', () {
      expect(
        parser.isClearDtcSuccessful(
          '41 0C 0F A0',
        ),
        false,
      );
    });
  });
}