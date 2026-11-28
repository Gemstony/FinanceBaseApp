class PasswordResetFlow {
  PasswordResetFlow({DateTime Function()? now}) : _now = now ?? DateTime.now;

  final DateTime Function() _now;
  String? _resetToken;
  DateTime? _expiresAt;

  bool get hasResetToken {
    if (_resetToken == null) return false;
    if (_expiresAt == null || !_now().isBefore(_expiresAt!)) {
      clear();
      return false;
    }
    return true;
  }

  String? get resetToken => hasResetToken ? _resetToken : null;

  void storeResetToken(String token, {required int expiresIn}) {
    if (!RegExp(r'^[a-f0-9]{64}$').hasMatch(token) || expiresIn <= 0) {
      throw ArgumentError.value(
        token,
        'token',
        'Invalid password reset token.',
      );
    }
    _resetToken = token;
    _expiresAt = _now().add(Duration(seconds: expiresIn));
  }

  void clear() {
    _resetToken = null;
    _expiresAt = null;
  }
}

class PasswordResetOtpArgs {
  const PasswordResetOtpArgs({
    required this.customerNumber,
    required this.notice,
  });

  final String customerNumber;
  final String notice;
}
