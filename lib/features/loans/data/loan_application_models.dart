class LoanProduct {
  const LoanProduct({
    required this.id,
    required this.name,
    required this.minimumAmount,
    required this.maximumAmount,
    required this.minimumTerm,
    required this.maximumTerm,
    required this.termUnit,
    required this.interestRate,
    required this.interestMethod,
    required this.repaymentFrequency,
    this.requiresCollateral = false,
    this.requiresGuarantor = false,
    this.minimumGuarantors,
  });

  final int id;
  final String name;
  final double minimumAmount;
  final double maximumAmount;
  final int minimumTerm;
  final int maximumTerm;
  final String termUnit;
  final double interestRate;
  final String interestMethod;
  final String repaymentFrequency;
  final bool requiresCollateral;
  final bool requiresGuarantor;
  final int? minimumGuarantors;

  factory LoanProduct.fromJson(Map<String, dynamic> json) => LoanProduct(
    id: _intValue(json['id']),
    name: _stringValue(json['name']),
    minimumAmount: _doubleValue(json['minimum_amount']),
    maximumAmount: _doubleValue(json['maximum_amount']),
    minimumTerm: _intValue(json['minimum_term']),
    maximumTerm: _intValue(json['maximum_term']),
    termUnit: _stringValue(json['term_unit']),
    interestRate: _doubleValue(json['interest_rate']),
    interestMethod: _stringValue(json['interest_method']),
    repaymentFrequency: _stringValue(json['repayment_frequency']),
    requiresCollateral: json['requires_collateral'] == true,
    requiresGuarantor: json['requires_guarantor'] == true,
    minimumGuarantors: _nullableInt(json['min_guarantors']),
  );
}

class LoanApplication {
  const LoanApplication({
    required this.id,
    required this.applicationNumber,
    required this.productName,
    required this.requestedAmount,
    required this.requestedTerm,
    required this.termUnit,
    required this.purpose,
    required this.declaredMonthlyIncome,
    required this.declaredMonthlyExpenses,
    required this.status,
    this.applicationDate,
    this.createdAt,
    this.rejectedReason,
  });

  final int id;
  final String applicationNumber;
  final String productName;
  final double requestedAmount;
  final int requestedTerm;
  final String termUnit;
  final String purpose;
  final double declaredMonthlyIncome;
  final double declaredMonthlyExpenses;
  final String status;
  final DateTime? applicationDate;
  final DateTime? createdAt;
  final String? rejectedReason;

  factory LoanApplication.fromJson(Map<String, dynamic> json) {
    final product = _asMap(json['product']) ?? const {};
    return LoanApplication(
      id: _intValue(json['id']),
      applicationNumber: _stringValue(json['application_number']),
      productName: _stringValue(product['name']),
      requestedAmount: _doubleValue(json['requested_amount']),
      requestedTerm: _intValue(json['requested_term']),
      termUnit: _stringValue(json['term_unit']),
      purpose: _stringValue(json['purpose']),
      declaredMonthlyIncome: _doubleValue(json['declared_monthly_income']),
      declaredMonthlyExpenses: _doubleValue(json['declared_monthly_expenses']),
      status: _stringValue(json['status']),
      applicationDate: _dateValue(json['application_date']),
      createdAt: _dateValue(json['created_at']),
      rejectedReason: _optionalString(json['rejected_reason']),
    );
  }
}

Map<String, dynamic>? _asMap(Object? value) {
  if (value is! Map) return null;
  return value.map((key, value) => MapEntry(key.toString(), value));
}

String _stringValue(Object? value) => value is String ? value : '';

String? _optionalString(Object? value) =>
    value is String && value.trim().isNotEmpty ? value : null;

double _doubleValue(Object? value) => value is num
    ? value.toDouble()
    : double.tryParse(value?.toString() ?? '') ?? 0;

int _intValue(Object? value) =>
    value is num ? value.toInt() : int.tryParse(value?.toString() ?? '') ?? 0;

int? _nullableInt(Object? value) =>
    value == null ? null : int.tryParse(value.toString());

DateTime? _dateValue(Object? value) =>
    value is String ? DateTime.tryParse(value) : null;
