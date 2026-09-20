enum DtcClearStatus {
  verifiedCleared,
  codesRemain,
  clearFailed,
  verifyFailed,
}

class DtcClearResult {
  final DtcClearStatus status;
  final List<String> remainingCodes;

  const DtcClearResult({
    required this.status,
    this.remainingCodes = const [],
  });

  bool get isVerifiedCleared =>
      status == DtcClearStatus.verifiedCleared;

  bool get hasRemainingCodes =>
      status == DtcClearStatus.codesRemain;

  bool get clearCommandFailed =>
      status == DtcClearStatus.clearFailed;

  bool get verificationFailed =>
      status == DtcClearStatus.verifyFailed;
}