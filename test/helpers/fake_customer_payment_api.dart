import 'dart:typed_data';

import 'package:financebaseapp/features/payments/data/customer_payment_api.dart';
import 'package:financebaseapp/features/payments/data/payment_models.dart';

class FakeCustomerPaymentApi implements CustomerPaymentApi {
  PaymentInstructions instructions = const PaymentInstructions(
    loanNumber: 'LN-100',
    available: true,
    controlNumber: ' 00123456789 ',
    reference: 'LOAN-REF-100',
    provider: 'clickpesa',
    outstandingBalance: 420.5,
    generatedAt: null,
    expiresAt: null,
    regenerationSupported: false,
  );
  final requests = <String>[];
  final statuses = <PaymentStatus>[];
  Object? error;

  @override
  Future<PaymentInstructions> getInstructions(int loanId) async {
    requests.add('instructions:$loanId');
    if (error != null) throw error!;
    return instructions;
  }

  @override
  Future<void> requestControlNumber(int loanId) async {
    requests.add('request-number:$loanId');
    if (error != null) throw error!;
  }

  @override
  Future<PaymentStatus> getStatus(int loanId) async {
    requests.add('status:$loanId');
    if (error != null) throw error!;
    if (statuses.isEmpty) {
      return const PaymentStatus(
        status: 'pending',
        confirmed: false,
        requiresReconciliation: false,
        outstandingBalance: 420.5,
        lastPayment: null,
        expiresAt: null,
      );
    }
    return statuses.removeAt(0);
  }

  @override
  Future<Uint8List> getReceipt(int repaymentId) async {
    requests.add('receipt:$repaymentId');
    if (error != null) throw error!;
    return Uint8List.fromList(const [37, 80, 68, 70, 45]);
  }

  @override
  Future<Uint8List> getStatement(int loanId) async {
    requests.add('statement:$loanId');
    if (error != null) throw error!;
    return Uint8List.fromList(const [37, 80, 68, 70, 45]);
  }
}
