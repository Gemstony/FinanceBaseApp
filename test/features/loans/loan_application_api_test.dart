import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:financebaseapp/core/config/app_config.dart';
import 'package:financebaseapp/core/network/api_client.dart';
import 'package:financebaseapp/features/loans/data/loan_application_api.dart';

void main() {
  test(
    'uses the customer application API contract and idempotency header',
    () async {
      final dio = Dio();
      final requests = <RequestOptions>[];
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            requests.add(options);
            final path = options.uri.path;
            final data = switch (path) {
              '/api/v1/loan-products' => {
                'items': [_productJson()],
              },
              '/api/v1/loan-applications' when options.method == 'GET' => {
                'items': [_applicationJson()],
              },
              '/api/v1/loan-applications/9/cancel' => {
                'application': _applicationJson(status: 'cancelled'),
              },
              _ => {'application': _applicationJson()},
            };
            handler.resolve(
              Response<Map<String, dynamic>>(
                requestOptions: options,
                statusCode:
                    path == '/api/v1/loan-applications' &&
                        options.method == 'POST'
                    ? 201
                    : 200,
                data: {
                  'success': true,
                  'data': data,
                  'meta': {
                    'current_page': 1,
                    'last_page': 1,
                    'per_page': 20,
                    'total': 1,
                  },
                },
              ),
            );
          },
        ),
      );
      final api = CustomerLoanApplicationApiService(
        apiClient: ApiClient(
          config: AppConfig.forEnvironment(AppEnvironment.development),
          dio: dio,
        ),
      );

      final products = await api.getProducts();
      final applications = await api.getApplications();
      final fields = {
        'loan_product_id': 3,
        'requested_amount': 1500.0,
        'requested_term': 6,
        'purpose': 'School fees',
        'declared_monthly_income': 5000.0,
        'declared_monthly_expenses': 1800.0,
      };
      final submitted = await api.submitApplication(
        fields: fields,
        idempotencyKey: 'customer-application-0001',
      );
      final detail = await api.getApplication(9);
      final cancelled = await api.cancelApplication(9);

      expect(products.single.name, 'Personal Loan');
      expect(products.single.interestRate, 12);
      expect(applications.items.single.status, 'submitted');
      expect(applications.items.single.declaredMonthlyIncome, 5000);
      expect(submitted.applicationNumber, 'APP-2026-000001');
      expect(detail.id, 9);
      expect(cancelled.status, 'cancelled');
      expect(requests.map((request) => request.uri.path), [
        '/api/v1/loan-products',
        '/api/v1/loan-applications',
        '/api/v1/loan-applications',
        '/api/v1/loan-applications/9',
        '/api/v1/loan-applications/9/cancel',
      ]);
      expect(
        requests[2].headers['Idempotency-Key'],
        'customer-application-0001',
      );
      expect(requests[2].data, fields);
      expect(requests[1].queryParameters, {'page': 1, 'per_page': 20});
    },
  );

  test('idempotency keys conform to the backend contract', () {
    final key = CustomerLoanApplicationApiService.createIdempotencyKey();
    expect(key, matches(RegExp(r'^[A-Za-z0-9]{16,128}$')));
  });
}

Map<String, dynamic> _productJson() => {
  'id': 3,
  'name': 'Personal Loan',
  'minimum_amount': '500.00',
  'maximum_amount': '20000.00',
  'minimum_term': 3,
  'maximum_term': 12,
  'term_unit': 'months',
  'interest_rate': '12.0000',
  'interest_method': 'flat',
  'interest_frequency': 'monthly',
  'repayment_frequency': 'monthly',
  'requires_collateral': false,
  'requires_guarantor': false,
};

Map<String, dynamic> _applicationJson({String status = 'submitted'}) => {
  'id': 9,
  'application_number': 'APP-2026-000001',
  'product': {'id': 3, 'name': 'Personal Loan'},
  'requested_amount': '1500.00',
  'declared_monthly_income': '5000.00',
  'declared_monthly_expenses': '1800.00',
  'requested_term': 6,
  'term_unit': 'months',
  'purpose': 'School fees',
  'application_date': '2026-11-29',
  'status': status,
  'created_at': '2026-11-29T10:00:00.000000Z',
};
