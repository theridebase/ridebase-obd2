class VinParser {
  // ==============================================================
  // STANDART OBD-II VIN PARSER
  //
  // Request:
  // 09 02
  //
  // Pozitif cevap:
  // 49 02 ...
  //
  // ELM327 multi-line örneği:
  //
  // 014
  // 0: 49 02 01 56 42 4B
  // 1: 4A 47 44 34 30 37 50
  // 2: 4E 30 30 32 38 32 36
  //
  // Beklenen VIN:
  // VBKJGD407PN002826
  // ==============================================================

  String parseStandardObdVin(String response) {
    if (_isInvalidResponse(response)) {
      return 'NO DATA';
    }

    try {
      final List<String> lines = response
          .split(RegExp(r'[\r\n]+'))
          .map((line) => line.trim())
          .where((line) => line.isNotEmpty)
          .toList();

      final List<int> vinBytes = [];
      bool vinStarted = false;

      for (final String rawLine in lines) {
        String line = rawLine;

        // ELM327 multi-line indekslerini kaldır:
        //
        // 0:
        // 1:
        // 2:
        line = line.replaceFirst(
          RegExp(r'^\s*[0-9A-Fa-f]+\s*:\s*'),
          '',
        );

        final List<int> lineBytes = _extractHexBytes(line);

        if (lineBytes.isEmpty) {
          continue;
        }

        if (!vinStarted) {
          final int headerIndex = _findByteSequence(
            lineBytes,
            const [0x49, 0x02],
          );

          if (headerIndex == -1) {
            continue;
          }

          // 49 02 XX
          //
          // XX sequence byte olduğu için onu da atlıyoruz.
          final int payloadStart = headerIndex + 3;

          if (payloadStart < lineBytes.length) {
            vinBytes.addAll(
              lineBytes.sublist(payloadStart),
            );
          }

          vinStarted = true;
          continue;
        }

        // VIN başladıktan sonraki continuation satırları.
        vinBytes.addAll(lineBytes);
      }

      if (!vinStarted || vinBytes.isEmpty) {
        return 'NO DATA';
      }

      _removePaddingBytes(vinBytes);

      return _buildAndValidateVin(
        vinBytes,
      );
    } catch (_) {
      return 'NO DATA';
    }
  }

  // ==============================================================
  // UDS VIN PARSER
  //
  // Request:
  // 22 F1 90
  //
  // Pozitif cevap:
  // 62 F1 90 <17 byte VIN>
  // ==============================================================

  String parseUdsVin(String response) {
    if (_isInvalidResponse(response)) {
      return 'NO DATA';
    }

    try {
      final List<int> bytes = _extractHexBytes(
        response,
      );

      if (bytes.isEmpty) {
        return 'NO DATA';
      }

      // UDS negative response:
      //
      // 7F 22 XX
      if (_findByteSequence(
        bytes,
        const [0x7F, 0x22],
      ) !=
          -1) {
        return 'NO DATA';
      }

      final int headerIndex = _findByteSequence(
        bytes,
        const [0x62, 0xF1, 0x90],
      );

      if (headerIndex == -1) {
        return 'NO DATA';
      }

      final int payloadStart = headerIndex + 3;

      if (payloadStart >= bytes.length) {
        return 'NO DATA';
      }

      final List<int> vinBytes = List<int>.from(
        bytes.sublist(payloadStart),
      );

      _removePaddingBytes(vinBytes);

      return _buildAndValidateVin(
        vinBytes,
      );
    } catch (_) {
      return 'NO DATA';
    }
  }

  // ==============================================================
  // VIN BYTE -> STRING + VALIDASYON
  //
  // Standart VIN:
  // - Tam 17 karakter
  // - A-Z / 0-9
  // - I, O ve Q kullanılmaz
  // ==============================================================

  String _buildAndValidateVin(
      List<int> rawBytes,
      ) {
    final List<int> asciiBytes = rawBytes.where(
          (byte) => byte >= 0x20 && byte <= 0x7E,
    ).toList();

    String decodedVin = String.fromCharCodes(
      asciiBytes,
    ).toUpperCase();

    decodedVin = decodedVin.replaceAll(
      RegExp(r'[^A-Z0-9]'),
      '',
    );

    final RegExp vinRegex = RegExp(
      r'^[A-HJ-NPR-Z0-9]{17}$',
    );

    if (vinRegex.hasMatch(decodedVin)) {
      return decodedVin;
    }

    return 'NO DATA';
  }

  // ==============================================================
  // RAW RESPONSE -> HEX BYTE LISTESİ
  //
  // Örnek:
  //
  // 7E8 06 62 F1 90 ...
  //
  // ->
  //
  // [06, 62, F1, 90, ...]
  //
  // 7E8 gibi 3 karakterli CAN ID'leri almaz.
  // ==============================================================

  List<int> _extractHexBytes(
      String input,
      ) {
    final List<int> bytes = [];

    final Iterable<RegExpMatch> matches = RegExp(
      r'(?<![0-9A-Fa-f])[0-9A-Fa-f]{2}(?![0-9A-Fa-f])',
    ).allMatches(
      input,
    );

    for (final RegExpMatch match in matches) {
      final String? value = match.group(0);

      if (value == null) {
        continue;
      }

      final int? byte = int.tryParse(
        value,
        radix: 16,
      );

      if (byte != null) {
        bytes.add(byte);
      }
    }

    return bytes;
  }

  // ==============================================================
  // BYTE DİZİSİ ARAMA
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
  // VIN PADDING BYTE TEMİZLEME
  // ==============================================================

  void _removePaddingBytes(
      List<int> bytes,
      ) {
    while (bytes.isNotEmpty &&
        (bytes.first == 0x00 || bytes.first == 0xFF)) {
      bytes.removeAt(0);
    }

    while (bytes.isNotEmpty &&
        (bytes.last == 0x00 || bytes.last == 0xFF)) {
      bytes.removeLast();
    }
  }

  // ==============================================================
  // GEÇERSİZ OBD RESPONSE KONTROLÜ
  // ==============================================================

  bool _isInvalidResponse(
      String response,
      ) {
    final String upper = response
        .trim()
        .toUpperCase();

    return upper.isEmpty ||
        upper.contains('NO DATA') ||
        upper.contains('STOPPED') ||
        upper.contains('ERROR') ||
        upper.contains('UNABLE TO CONNECT') ||
        upper.contains('BUS ERROR') ||
        upper.contains('CAN ERROR');
  }
}