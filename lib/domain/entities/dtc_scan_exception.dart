enum DtcScanFailureType {
  mode03Unsupported,
  stopped,
  noData,
  communication,
  unknown,
}

class DtcScanException implements Exception {
  final DtcScanFailureType type;
  final String message;

  const DtcScanException({
    required this.type,
    required this.message,
  });

  @override
  String toString() => message;
}