class PaymentInstructions {
  const PaymentInstructions({
    required this.loanNumber,
    required this.available,
    required this.controlNumber,
    required this.reference,
    required this.provider,
    required this.outstandingBalance,
    required this.generatedAt,
    required this.expiresAt,
    required this.regenerationSupported,
  });

  final String loanNumber;
  final bool available;
  final String? controlNumber;
  final String? reference;
  final String? provider;
  final double? outstandingBalance;
  final DateTime? generatedAt;
  final DateTime? expiresAt;
  final bool regenerationSupported;

  factory PaymentInstructions.fromJson(Map<String, dynamic> json) =>
      PaymentInstructions(
        loanNumber: _stringValue(json['loan_number']),
        available: json['available'] == true,
        controlNumber: _optionalString(json['control_number']),
        reference: _optionalString(json['reference']),
        provider: _optionalString(json['provider']),
        outstandingBalance: _nullableDouble(json['outstanding_balance']),
        generatedAt: _dateTime(json['generated_at']),
        expiresAt: _dateTime(json['expires_at']),
        regenerationSupported: json['regeneration_supported'] == true,
      );
}

class PaymentLastTransaction {
  const PaymentLastTransaction({
    required this.amount,
    required this.recordedAt,
  });

  final double? amount;
  final DateTime? recordedAt;

  factory PaymentLastTransaction.fromJson(Map<String, dynamic> json) =>
      PaymentLastTransaction(
        amount: _nullableDouble(json['amount']),
        recordedAt: _dateTime(json['recorded_at']),
      );
}

class PaymentStatus {
  const PaymentStatus({
    required this.status,
    required this.confirmed,
    required this.requiresReconciliation,
    required this.outstandingBalance,
    required this.lastPayment,
    required this.expiresAt,
  });

  final String? status;
  final bool confirmed;
  final bool requiresReconciliation;
  final double? outstandingBalance;
  final PaymentLastTransaction? lastPayment;
  final DateTime? expiresAt;

  bool get isConfirmed => confirmed && status == 'confirmed';

  bool get isFinal =>
      isConfirmed || status == 'failed' || requiresReconciliation;

  factory PaymentStatus.fromJson(Map<String, dynamic> json) {
    final lastPayment = _asMap(json['last_payment']);
    return PaymentStatus(
      status: _optionalString(json['status']),
      confirmed: json['confirmed'] == true,
      requiresReconciliation: json['requires_reconciliation'] == true,
      outstandingBalance: _nullableDouble(json['outstanding_balance']),
      lastPayment: lastPayment == null
          ? null
          : PaymentLastTransaction.fromJson(lastPayment),
      expiresAt: _dateTime(json['expires_at']),
    );
  }
}

String _stringValue(Object? value) => value is String ? value : '';

String? _optionalString(Object? value) =>
    value is String && value.trim().isNotEmpty ? value : null;

double? _nullableDouble(Object? value) => value == null
    ? null
    : value is num
    ? value.toDouble()
    : double.tryParse(value.toString());

DateTime? _dateTime(Object? value) =>
    value is String ? DateTime.tryParse(value) : null;

Map<String, dynamic>? _asMap(Object? value) {
  if (value is! Map) return null;
  return value.map((key, value) => MapEntry(key.toString(), value));
}
