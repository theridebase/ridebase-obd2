class DtcParser {
  // ==============================================================
  // MODE 03 RAW RESPONSE -> DTC LISTESİ
  //
  // Desteklenen yaygın formatlar:
  //
  // Standart / header kapalı:
  // 43 01 05 03 00
  // -> P0105, P0300
  //
  // Bazı ECU / adapter kombinasyonlarında görülebilen
  // count-prefixed varyant:
  //
  // 43 01 01 18
  //    ^^ ^^^^^
  //    |  P0118
  //    1 adet DTC
  //
  // ÖNEMLİ:
  // İlk byte'ı körlemesine count kabul etmiyoruz.
  // Sadece kalan byte sayısıyla matematiksel olarak tam uyuşuyorsa
  // count-prefixed format olarak değerlendiriyoruz.
  //
  // CAN header açık:
  // 7E8 06 43 01 05 00 00 00
  //
  // ISO-TP:
  // 7E8 10 08 43 01 05 03 00 01
  // 7E8 21 13 00 00 00 00 00 00
  //
  // Negative:
  // 7F 03 11
  // 7E8 03 7F 03 11
  // ==============================================================

  List<String> parseMode03Response(String response) {
    if (_isInvalidResponse(response)) {
      throw FormatException(
        'Geçersiz OBD DTC cevabı: $response',
      );
    }

    final List<List<int>> payloads = _extractPayloads(response);

    if (payloads.isEmpty) {
      throw const FormatException(
        'DTC cevabında geçerli OBD payload bulunamadı.',
      );
    }

    final List<String> dtcCodes = [];
    String? negativeResponseNrc;
    bool positiveResponseFound = false;

    for (final List<int> payload in payloads) {
      if (payload.isEmpty) {
        continue;
      }

      // ==========================================================
      // NEGATIVE RESPONSE
      // 7F 03 XX
      // ==========================================================

      final int negativeIndex = _findByteSequence(
        payload,
        const [0x7F, 0x03],
      );

      if (negativeIndex != -1) {
        if (negativeIndex + 2 < payload.length) {
          negativeResponseNrc = payload[negativeIndex + 2]
              .toRadixString(16)
              .padLeft(2, '0')
              .toUpperCase();
        } else {
          negativeResponseNrc = 'UNKNOWN';
        }

        continue;
      }

      // ==========================================================
      // POSITIVE RESPONSE
      // 43
      // ==========================================================

      final int positiveIndex = payload.indexOf(0x43);

      if (positiveIndex == -1) {
        continue;
      }

      positiveResponseFound = true;

      final List<int> rawDtcPayload = payload.sublist(
        positiveIndex + 1,
      );

      if (rawDtcPayload.isEmpty ||
          rawDtcPayload.every((byte) => byte == 0x00)) {
        continue;
      }

      // ==========================================================
      // DTC PAYLOAD FORMATINI BELİRLE
      //
      // Standart:
      // 43 01 05 03 00
      //
      // rawDtcPayload:
      // 01 05 03 00
      //
      // Count-prefixed örnek:
      // 43 01 01 18
      //
      // rawDtcPayload:
      // 01 01 18
      //
      // İlk 01 = DTC sayısı
      // Sonraki 01 18 = P0118
      // ==============================================================

      final List<int> dtcPayload =
      _normalizeMode03DtcPayload(rawDtcPayload);

      if (dtcPayload.isEmpty ||
          dtcPayload.every((byte) => byte == 0x00)) {
        continue;
      }

      // ==========================================================
      // HER DTC 2 BYTE
      // ==============================================================

      for (int i = 0; i + 1 < dtcPayload.length; i += 2) {
        final int firstByte = dtcPayload[i];
        final int secondByte = dtcPayload[i + 1];

        // ECU padding byte'ları.
        if (firstByte == 0x00 && secondByte == 0x00) {
          continue;
        }

        final String code = decodeDtcBytes(
          firstByte,
          secondByte,
        );

        if (!dtcCodes.contains(code)) {
          dtcCodes.add(code);
        }
      }
    }

    // En az bir ECU düzgün Mode 03 positive response gönderdiyse
    // elde ettiğimiz sonucu kullanıyoruz.
    if (positiveResponseFound) {
      return dtcCodes;
    }

    if (negativeResponseNrc != null) {
      throw FormatException(
        'ECU Mode 03 isteğini reddetti. NRC: $negativeResponseNrc',
      );
    }

    throw const FormatException(
      'DTC cevabında Mode 03 positive response (0x43) bulunamadı.',
    );
  }

  // ==============================================================
  // MODE 03 DTC PAYLOAD NORMALİZASYONU
  //
  // Standart:
  //
  // 01 05 03 00
  // -> aynen kalır
  //
  // Count-prefixed:
  //
  // 01 01 18
  // ^^
  // 1 DTC
  //
  // -> 01 18
  //
  // Bu heuristic özellikle gerçek motosiklet testinde görülen:
  //
  // 43 01 01 18
  //
  // cevabını doğru şekilde P0118 olarak çözebilmek için eklendi.
  //
  // İlk byte ancak:
  //
  // remainingBytes == declaredDtcCount * 2
  //
  // koşulu TAM olarak sağlanıyorsa count olarak kabul edilir.
  //
  // Böylece standart:
  //
  // 43 01 05 03 00
  //
  // cevabındaki 01 yanlışlıkla count kabul edilmez.
  // ==============================================================

  List<int> _normalizeMode03DtcPayload(
      List<int> rawPayload,
      ) {
    if (rawPayload.isEmpty) {
      return const [];
    }

    // Standart DTC payload'ları 2 byte'lık çiftlerden oluşur.
    //
    // Payload zaten çift uzunluktaysa önceliği standart formata
    // veriyoruz.
    if (rawPayload.length.isEven) {
      return List<int>.from(rawPayload);
    }

    // Count-prefixed response olabilmesi için en az:
    //
    // count + 1 DTC
    //
    // yani toplam 3 byte gerekir.
    if (rawPayload.length < 3) {
      return List<int>.from(rawPayload);
    }

    final int declaredDtcCount = rawPayload.first;
    final int remainingByteCount = rawPayload.length - 1;

    // Mantıksız count değerlerini kabul etme.
    if (declaredDtcCount <= 0) {
      return List<int>.from(rawPayload);
    }

    final int expectedDtcByteCount = declaredDtcCount * 2;

    // KRİTİK:
    //
    // Count byte'ını sadece kalan veri miktarıyla TAM eşleşiyorsa
    // kabul ediyoruz.
    //
    // Ör:
    //
    // 01 01 18
    //
    // declared = 1
    // remaining = 2
    // expected = 2
    //
    // => count-prefixed format.
    if (remainingByteCount == expectedDtcByteCount) {
      return List<int>.from(
        rawPayload.sublist(1),
      );
    }

    // Matematik uyuşmuyorsa response'u standart Mode 03 payload
    // olarak bırakıyoruz.
    return List<int>.from(rawPayload);
  }

  // ==============================================================
  // 2 BYTE -> PXXXX / CXXXX / BXXXX / UXXXX
  // ==============================================================

  String decodeDtcBytes(
      int firstByte,
      int secondByte,
      ) {
    if (firstByte < 0 ||
        firstByte > 0xFF ||
        secondByte < 0 ||
        secondByte > 0xFF) {
      throw ArgumentError(
        'DTC byte değerleri 0x00 - 0xFF arasında olmalıdır.',
      );
    }

    final int systemBits = (firstByte & 0xC0) >> 6;

    final String prefix = switch (systemBits) {
      0 => 'P',
      1 => 'C',
      2 => 'B',
      _ => 'U',
    };

    final int secondCharacter = (firstByte & 0x30) >> 4;

    final String thirdCharacter = (firstByte & 0x0F)
        .toRadixString(16)
        .toUpperCase();

    final String lastTwoCharacters = secondByte
        .toRadixString(16)
        .padLeft(2, '0')
        .toUpperCase();

    return '$prefix'
        '$secondCharacter'
        '$thirdCharacter'
        '$lastTwoCharacters';
  }

  // ==============================================================
  // MODE 04 CLEAR DTC RESPONSE
  //
  // Positive:
  // 44
  //
  // Header:
  // 7E8 01 44
  //
  // Negative:
  // 7F 04 XX
  //
  // Response pending + positive:
  // 7F 04 78
  // 44
  //
  // Böyle bir cevapta son pozitif 44 bulunduğu için işlem
  // başarılı kabul edilir.
  // ==============================================================

  bool isClearDtcSuccessful(String response) {
    if (_isInvalidResponse(response)) {
      return false;
    }

    final List<List<int>> payloads = _extractPayloads(response);

    if (payloads.isEmpty) {
      return false;
    }

    bool positiveResponseFound = false;

    for (final List<int> payload in payloads) {
      if (payload.isEmpty) {
        continue;
      }

      final int negativeIndex = _findByteSequence(
        payload,
        const [0x7F, 0x04],
      );

      // Aynı response içerisinde ayrı bir payload'da 44 varsa
      // aşağıdaki diğer payload'larda bulunmaya devam edeceğiz.
      //
      // Ör:
      //
      // 7F 04 78
      // 44
      if (negativeIndex != -1) {
        continue;
      }

      if (payload.contains(0x44)) {
        positiveResponseFound = true;
      }
    }

    return positiveResponseFound;
  }

  // ==============================================================
  // RAW ELM327 RESPONSE -> OBD PAYLOAD'LARI
  //
  // Parser:
  // - satır satır işler,
  // - CAN ID'yi ayırır,
  // - ISO-TP PCI byte'larını temizler,
  // - aynı ECU'ya ait multi-frame cevabı birleştirir.
  // ==============================================================

  List<List<int>> _extractPayloads(String response) {
    final String normalized = response
        .replaceAll('>', '\n')
        .replaceAll('\r', '\n')
        .toUpperCase();

    final List<String> lines = normalized
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();

    final Map<String, _IsoTpAccumulator> isoTpGroups = {};
    final List<List<int>> completePayloads = [];

    for (String line in lines) {
      if (_shouldIgnoreLine(line)) {
        continue;
      }

      // ELM'nin multiline numaralandırması:
      //
      // 0: 43 01 05
      // 1: 03 00 ...
      line = line.replaceFirst(
        RegExp(r'^\d+\s*:\s*'),
        '',
      );

      final List<String> tokens = RegExp(r'[0-9A-F]+')
          .allMatches(line)
          .map((match) => match.group(0)!)
          .toList();

      if (tokens.isEmpty) {
        continue;
      }

      String ecuId = 'DEFAULT';
      int startIndex = 0;

      // ==========================================================
      // CAN HEADER
      //
      // 11-bit:
      // 7E8
      //
      // 29-bit:
      // 18DAF110
      // ==========================================================

      if (_isCanId(tokens.first)) {
        ecuId = tokens.first;
        startIndex = 1;
      }

      final List<int> bytes = [];

      for (int i = startIndex; i < tokens.length; i++) {
        final String token = tokens[i];

        // Byte dışında kalan token'ları alma.
        if (token.length != 2) {
          continue;
        }

        final int? value = int.tryParse(
          token,
          radix: 16,
        );

        if (value != null) {
          bytes.add(value);
        }
      }

      if (bytes.isEmpty) {
        continue;
      }

      // ==========================================================
      // ISO-TP FRAME TYPE
      //
      // 0x0X -> Single Frame
      // 0x1X -> First Frame
      // 0x2X -> Consecutive Frame
      // ==============================================================

      final int frameType = (bytes.first & 0xF0) >> 4;

      // ==========================================================
      // SINGLE FRAME
      //
      // 06 43 01 05 00 00 ...
      // veya
      // 03 7F 03 11
      // ==============================================================

      if (frameType == 0x0) {
        final int payloadLength = bytes.first & 0x0F;

        if (payloadLength == 0) {
          continue;
        }

        final int availableLength = bytes.length - 1;

        final int actualLength = payloadLength < availableLength
            ? payloadLength
            : availableLength;

        if (actualLength <= 0) {
          continue;
        }

        completePayloads.add(
          List<int>.from(
            bytes.sublist(
              1,
              1 + actualLength,
            ),
          ),
        );

        continue;
      }

      // ==========================================================
      // FIRST FRAME
      //
      // 10 0A ...
      // ==============================================================

      if (frameType == 0x1 && bytes.length >= 2) {
        final int expectedLength =
        ((bytes[0] & 0x0F) << 8) | bytes[1];

        final List<int> firstPayload = bytes.length > 2
            ? List<int>.from(bytes.sublist(2))
            : <int>[];

        isoTpGroups[ecuId] = _IsoTpAccumulator(
          expectedLength: expectedLength,
          payload: firstPayload,
        );

        continue;
      }

      // ==========================================================
      // CONSECUTIVE FRAME
      //
      // 21 ...
      // 22 ...
      // ==============================================================

      if (frameType == 0x2) {
        final _IsoTpAccumulator? accumulator =
        isoTpGroups[ecuId];

        // First frame görmeden consecutive frame geldiyse
        // bunu kullanmıyoruz. Böylece rastgele DTC üretmiyoruz.
        if (accumulator == null) {
          continue;
        }

        if (bytes.length > 1) {
          accumulator.payload.addAll(
            bytes.sublist(1),
          );
        }

        if (accumulator.payload.length >=
            accumulator.expectedLength) {
          completePayloads.add(
            List<int>.from(
              accumulator.payload.take(
                accumulator.expectedLength,
              ),
            ),
          );

          isoTpGroups.remove(ecuId);
        }

        continue;
      }

      // ==========================================================
      // HEADER'SIZ / ELM TARAFINDAN ZATEN REASSEMBLE EDİLMİŞ CEVAP
      //
      // Ör:
      // 43 01 05 03 00
      // 43 01 01 18
      // 7F 03 11
      // 44
      // ==============================================================

      completePayloads.add(
        List<int>.from(bytes),
      );
    }

    // Bazı adapter'lar son frame'de expectedLength kadar byte
    // vermeden padding davranışı gösterebilir.
    //
    // Burada sadece gerçekten yeterli veri toplanmış frame'leri
    // kabul ediyoruz. Eksik ISO-TP cevabından DTC üretmiyoruz.
    for (final _IsoTpAccumulator accumulator
    in isoTpGroups.values) {
      if (accumulator.payload.length >=
          accumulator.expectedLength) {
        completePayloads.add(
          List<int>.from(
            accumulator.payload.take(
              accumulator.expectedLength,
            ),
          ),
        );
      }
    }

    return completePayloads;
  }

  // ==============================================================
  // CAN ID KONTROLÜ
  // ==============================================================

  bool _isCanId(String token) {
    // Yaygın 11-bit CAN header:
    //
    // 7E8
    // 7E9
    //
    // veya 29-bit:
    //
    // 18DAF110
    return token.length == 3 || token.length == 8;
  }

  // ==============================================================
  // ELM SATIRI FİLTRESİ
  // ==============================================================

  bool _shouldIgnoreLine(String line) {
    final String trimmed = line.trim().toUpperCase();

    if (trimmed.isEmpty) {
      return true;
    }

    // Gönderdiğimiz komutun echo'su.
    if (trimmed == '03' || trimmed == '04') {
      return true;
    }

    if (trimmed.startsWith('SEARCHING')) {
      return true;
    }

    if (trimmed.startsWith('BUS INIT')) {
      return true;
    }

    return false;
  }

  // ==============================================================
  // BYTE SEQUENCE BUL
  // ==============================================================

  int _findByteSequence(
      List<int> source,
      List<int> target,
      ) {
    if (target.isEmpty || source.length < target.length) {
      return -1;
    }

    for (int i = 0; i <= source.length - target.length; i++) {
      bool matches = true;

      for (int j = 0; j < target.length; j++) {
        if (source[i + j] != target[j]) {
          matches = false;
          break;
        }
      }

      if (matches) {
        return i;
      }
    }

    return -1;
  }

  // ==============================================================
  // INVALID RESPONSE
  // ==============================================================

  bool _isInvalidResponse(String response) {
    final String upper = response
        .trim()
        .toUpperCase();

    return upper.isEmpty ||
        upper.contains('NO DATA') ||
        upper.contains('STOPPED') ||
        upper.contains('UNABLE TO CONNECT') ||
        upper.contains('BUS ERROR') ||
        upper.contains('CAN ERROR');
  }
}

// ==============================================================
// ISO-TP MULTI-FRAME GEÇİCİ TOPLAYICI
// ==============================================================

class _IsoTpAccumulator {
  final int expectedLength;
  final List<int> payload;

  _IsoTpAccumulator({
    required this.expectedLength,
    required this.payload,
  });
}