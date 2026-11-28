class SavingsAccount {
  const SavingsAccount({
    required this.id,
    required this.accountNumber,
    required this.status,
    required this.balance,
    this.productName,
    this.openedDate,
    this.closedDate,
  });

  final int id;
  final String accountNumber;
  final String? productName;
  final String status;
  final double balance;
  final DateTime? openedDate;
  final DateTime? closedDate;

  factory SavingsAccount.fromJson(Map<String, dynamic> json) {
    return SavingsAccount(
      id: _intValue(json['id']),
      accountNumber: _stringValue(json['account_number']),
      productName: _optionalString(json['product_name']),
      status: _stringValue(json['status']),
      balance: _doubleValue(json['balance']),
      openedDate: _dateValue(json['opened_date']),
      closedDate: _dateValue(json['closed_date']),
    );
  }
}

class SavingsTransaction {
  const SavingsTransaction({
    required this.reference,
    required this.transactionType,
    required this.amount,
    required this.balanceAfter,
    required this.createdAt,
    this.description,
  });

  final String reference;
  final String transactionType;
  final double amount;
  final double balanceAfter;
  final DateTime? createdAt;
  final String? description;

  factory SavingsTransaction.fromJson(Map<String, dynamic> json) {
    return SavingsTransaction(
      reference: _stringValue(json['reference']),
      transactionType: _stringValue(json['transaction_type']),
      amount: _doubleValue(json['amount']),
      balanceAfter: _doubleValue(json['balance_after']),
      description: _optionalString(json['description']),
      createdAt: _dateValue(json['created_at']),
    );
  }
}

String _stringValue(Object? value) => value is String ? value : '';

String? _optionalString(Object? value) =>
    value is String && value.trim().isNotEmpty ? value : null;

double _doubleValue(Object? value) => value is num
    ? value.toDouble()
    : double.tryParse(value?.toString() ?? '') ?? 0;

int _intValue(Object? value) =>
    value is num ? value.toInt() : int.tryParse(value?.toString() ?? '') ?? 0;

DateTime? _dateValue(Object? value) =>
    value is String ? DateTime.tryParse(value) : null;
