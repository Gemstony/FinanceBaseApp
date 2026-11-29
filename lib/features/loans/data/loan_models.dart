class LoanSummary {
  const LoanSummary({
    required this.id,
    required this.loanNumber,
    required this.status,
    required this.principalAmount,
    required this.disbursedAmount,
    required this.term,
    required this.termUnit,
    required this.repaymentFrequency,
    required this.outstandingBalance,
    this.disbursementDate,
  });

  final int id;
  final String loanNumber;
  final String status;
  final double principalAmount;
  final double? disbursedAmount;
  final int term;
  final String termUnit;
  final String repaymentFrequency;
  final DateTime? disbursementDate;
  final double outstandingBalance;

  factory LoanSummary.fromJson(Map<String, dynamic> json) {
    return LoanSummary(
      id: _intValue(json['id']),
      loanNumber: _stringValue(json['loan_number']),
      status: _stringValue(json['status']),
      principalAmount: _doubleValue(json['principal_amount']),
      disbursedAmount: _nullableDouble(json['disbursed_amount']),
      term: _intValue(json['term']),
      termUnit: _stringValue(json['term_unit']),
      repaymentFrequency: _stringValue(json['repayment_frequency']),
      disbursementDate: _dateValue(json['disbursement_date']),
      outstandingBalance: _doubleValue(json['outstanding_balance']),
    );
  }
}

class LoanDetail {
  const LoanDetail({
    required this.summary,
    required this.interestRate,
    required this.interestMethod,
    required this.interestFrequency,
    required this.gracePeriod,
    required this.totalInterest,
    required this.totalFees,
    required this.totalPenalties,
    required this.totalPaid,
    this.firstRepaymentDate,
    this.maturityDate,
    this.isStale = false,
  });

  final LoanSummary summary;
  final double interestRate;
  final String interestMethod;
  final String interestFrequency;
  final int gracePeriod;
  final DateTime? firstRepaymentDate;
  final DateTime? maturityDate;
  final double totalInterest;
  final double totalFees;
  final double totalPenalties;
  final double totalPaid;
  final bool isStale;

  factory LoanDetail.fromJson(
    Map<String, dynamic> json, {
    bool isStale = false,
  }) {
    return LoanDetail(
      summary: LoanSummary.fromJson(json),
      interestRate: _doubleValue(json['interest_rate']),
      interestMethod: _stringValue(json['interest_method']),
      interestFrequency: _stringValue(json['interest_frequency']),
      gracePeriod: _intValue(json['grace_period']),
      firstRepaymentDate: _dateValue(json['first_repayment_date']),
      maturityDate: _dateValue(json['maturity_date']),
      totalInterest: _doubleValue(json['total_interest']),
      totalFees: _doubleValue(json['total_fees']),
      totalPenalties: _doubleValue(json['total_penalties']),
      totalPaid: _doubleValue(json['total_paid']),
      isStale: isStale,
    );
  }
}

class RepaymentScheduleItem {
  const RepaymentScheduleItem({
    required this.installmentNumber,
    required this.principalDue,
    required this.interestDue,
    required this.feesDue,
    required this.penaltyDue,
    required this.totalDue,
    required this.amountPaid,
    required this.balance,
    required this.status,
    this.dueDate,
  });

  final int installmentNumber;
  final DateTime? dueDate;
  final double principalDue;
  final double interestDue;
  final double feesDue;
  final double penaltyDue;
  final double totalDue;
  final double amountPaid;
  final double balance;
  final String status;

  factory RepaymentScheduleItem.fromJson(Map<String, dynamic> json) {
    return RepaymentScheduleItem(
      installmentNumber: _intValue(json['installment_number']),
      dueDate: _dateValue(json['due_date']),
      principalDue: _doubleValue(json['principal_due']),
      interestDue: _doubleValue(json['interest_due']),
      feesDue: _doubleValue(json['fees_due']),
      penaltyDue: _doubleValue(json['penalty_due']),
      totalDue: _doubleValue(json['total_due']),
      amountPaid: _doubleValue(json['amount_paid']),
      balance: _doubleValue(json['balance']),
      status: _stringValue(json['status']),
    );
  }
}

class LoanRepaymentItem {
  const LoanRepaymentItem({
    required this.id,
    required this.paymentNumber,
    required this.purpose,
    required this.purposeLabel,
    required this.amount,
    required this.principalPaid,
    required this.interestPaid,
    required this.feesPaid,
    required this.penaltyPaid,
    required this.status,
    this.loanNumber,
    this.paymentDate,
    this.reference,
  });

  final int id;
  final String paymentNumber;
  final String? loanNumber;
  final String purpose;
  final String purposeLabel;
  final double amount;
  final double principalPaid;
  final double interestPaid;
  final double feesPaid;
  final double penaltyPaid;
  final DateTime? paymentDate;
  final String? reference;
  final String status;

  factory LoanRepaymentItem.fromJson(Map<String, dynamic> json) {
    return LoanRepaymentItem(
      id: _intValue(json['id']),
      paymentNumber: _stringValue(json['payment_number']),
      loanNumber: _optionalString(json['loan_number']),
      purpose: _stringValue(json['purpose']),
      purposeLabel: _stringValue(json['purpose_label']),
      amount: _doubleValue(json['amount']),
      principalPaid: _doubleValue(json['principal_paid']),
      interestPaid: _doubleValue(json['interest_paid']),
      feesPaid: _doubleValue(json['fees_paid']),
      penaltyPaid: _doubleValue(json['penalty_paid']),
      paymentDate: _dateValue(json['payment_date']),
      reference: _optionalString(json['reference']),
      status: _stringValue(json['status']),
    );
  }
}

String _stringValue(Object? value) => value is String ? value : '';

String? _optionalString(Object? value) =>
    value is String && value.trim().isNotEmpty ? value : null;

double _doubleValue(Object? value) => value is num
    ? value.toDouble()
    : double.tryParse(value?.toString() ?? '') ?? 0;

double? _nullableDouble(Object? value) {
  if (value == null) return null;
  return value is num ? value.toDouble() : double.tryParse(value.toString());
}

int _intValue(Object? value) =>
    value is num ? value.toInt() : int.tryParse(value?.toString() ?? '') ?? 0;

DateTime? _dateValue(Object? value) =>
    value is String ? DateTime.tryParse(value) : null;
