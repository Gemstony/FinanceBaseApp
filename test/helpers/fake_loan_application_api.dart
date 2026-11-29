import 'package:financebaseapp/features/loans/data/loan_application_api.dart';
import 'package:financebaseapp/features/loans/data/loan_application_models.dart';
import 'package:financebaseapp/features/profile/data/paginated_result.dart';

class FakeLoanApplicationApi implements LoanApplicationApi {
  final requests = <String>[];
  final products = <LoanProduct>[];
  final applications = <LoanApplication>[];
  final detailById = <int, LoanApplication>{};
  final keysBySubmission = <String, Map<String, dynamic>>{};
  Object? error;
  int _nextApplicationId = 1;

  @override
  Future<List<LoanProduct>> getProducts() async {
    requests.add('products');
    if (error != null) throw error!;
    return products;
  }

  @override
  Future<PaginatedResult<LoanApplication>> getApplications({
    int page = 1,
  }) async {
    requests.add('applications:$page');
    if (error != null) throw error!;
    const pageSize = 20;
    final start = (page - 1) * pageSize;
    final end = (start + pageSize).clamp(0, applications.length);
    return PaginatedResult<LoanApplication>(
      items: start >= applications.length
          ? const []
          : applications.sublist(start, end),
      currentPage: page,
      lastPage: (applications.length / pageSize).ceil().clamp(1, 999),
      total: applications.length,
    );
  }

  @override
  Future<LoanApplication> getApplication(int applicationId) async {
    requests.add('application:$applicationId');
    if (error != null) throw error!;
    final application = detailById[applicationId];
    if (application == null) throw StateError('Missing application detail.');
    return application;
  }

  @override
  Future<LoanApplication> submitApplication({
    required Map<String, dynamic> fields,
    required String idempotencyKey,
  }) async {
    requests.add('submit:$idempotencyKey');
    if (error != null) throw error!;
    final previous = keysBySubmission[idempotencyKey];
    if (previous != null) {
      if (!_sameFields(previous, fields)) {
        throw StateError('Idempotency key reused with different payload.');
      }
      return detailById.values.last;
    }
    keysBySubmission[idempotencyKey] = Map.of(fields);
    final product = products.singleWhere(
      (candidate) => candidate.id == fields['loan_product_id'],
    );
    final application = LoanApplication(
      id: _nextApplicationId++,
      applicationNumber: 'APP-2026-000001',
      productName: product.name,
      requestedAmount: fields['requested_amount'] as double,
      requestedTerm: fields['requested_term'] as int,
      termUnit: product.termUnit,
      purpose: fields['purpose'] as String? ?? '',
      declaredMonthlyIncome: fields['declared_monthly_income'] as double,
      declaredMonthlyExpenses: fields['declared_monthly_expenses'] as double,
      status: 'submitted',
      applicationDate: DateTime.utc(2026, 11, 29),
      createdAt: DateTime.utc(2026, 11, 29),
    );
    applications.insert(0, application);
    detailById[application.id] = application;
    return application;
  }

  @override
  Future<LoanApplication> cancelApplication(int applicationId) async {
    requests.add('cancel:$applicationId');
    if (error != null) throw error!;
    final old = detailById[applicationId];
    if (old == null) throw StateError('Missing application detail.');
    final updated = LoanApplication(
      id: old.id,
      applicationNumber: old.applicationNumber,
      productName: old.productName,
      requestedAmount: old.requestedAmount,
      requestedTerm: old.requestedTerm,
      termUnit: old.termUnit,
      purpose: old.purpose,
      declaredMonthlyIncome: old.declaredMonthlyIncome,
      declaredMonthlyExpenses: old.declaredMonthlyExpenses,
      status: 'cancelled',
      applicationDate: old.applicationDate,
      createdAt: old.createdAt,
    );
    detailById[applicationId] = updated;
    final index = applications.indexWhere((item) => item.id == applicationId);
    if (index >= 0) applications[index] = updated;
    return updated;
  }

  void updateStatus(int applicationId, String status) {
    final old = detailById[applicationId];
    if (old == null) throw StateError('Missing application detail.');
    final updated = LoanApplication(
      id: old.id,
      applicationNumber: old.applicationNumber,
      productName: old.productName,
      requestedAmount: old.requestedAmount,
      requestedTerm: old.requestedTerm,
      termUnit: old.termUnit,
      purpose: old.purpose,
      declaredMonthlyIncome: old.declaredMonthlyIncome,
      declaredMonthlyExpenses: old.declaredMonthlyExpenses,
      status: status,
      applicationDate: old.applicationDate,
      createdAt: old.createdAt,
    );
    detailById[applicationId] = updated;
    final index = applications.indexWhere((item) => item.id == applicationId);
    if (index >= 0) applications[index] = updated;
  }

  bool _sameFields(Map<String, dynamic> left, Map<String, dynamic> right) {
    if (left.length != right.length) return false;
    return left.entries.every((entry) => right[entry.key] == entry.value);
  }
}

LoanProduct testLoanProduct({int id = 3, String name = 'Personal Loan'}) =>
    LoanProduct(
      id: id,
      name: name,
      minimumAmount: 500,
      maximumAmount: 20000,
      minimumTerm: 3,
      maximumTerm: 12,
      termUnit: 'months',
      interestRate: 12,
      interestMethod: 'flat',
      repaymentFrequency: 'monthly',
    );
