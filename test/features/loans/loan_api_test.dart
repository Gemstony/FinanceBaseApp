import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:financebaseapp/core/auth/auth_session.dart';
import 'package:financebaseapp/core/config/app_config.dart';
import 'package:financebaseapp/core/errors/api_exception.dart';
import 'package:financebaseapp/core/network/api_client.dart';
import 'package:financebaseapp/core/storage/token_storage.dart';
import 'package:financebaseapp/features/loans/data/loan_api.dart';

void main() {
  test(
    'decodes loan, schedule, loan-repayment and all-repayment APIs',
    () async {
      final dio = Dio();
      final requests = <RequestOptions>[];
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            requests.add(options);
            final path = options.uri.path;
            final data = path.endsWith('/schedule')
                ? {
                    'items': [
                      {
                        'installment_number': 2,
                        'due_date': '2026-12-15',
                        'principal_due': '100.00',
                        'interest_due': '12.00',
                        'fees_due': '0.00',
                        'penalty_due': '5.00',
                        'total_due': '117.00',
                        'amount_paid': '25.00',
                        'balance': '92.00',
                        'status': 'partial',
                      },
                    ],
                  }
                : path.endsWith('/repayments')
                ? {
                    'items': [
                      {
                        'id': 12,
                        'payment_number': 'PAY-2026-000012',
                        'loan_number': 'LN-100',
                        'purpose': 'general',
                        'purpose_label': 'Repayment',
                        'amount': '50.00',
                        'principal_paid': '40.00',
                        'interest_paid': '10.00',
                        'fees_paid': '0.00',
                        'penalty_paid': '0.00',
                        'payment_date': '2026-12-02',
                        'reference': 'RCPT-12',
                        'status': 'posted',
                      },
                    ],
                  }
                : path.endsWith('/loans/7')
                ? {
                    'loan': {
                      ..._loanJson(),
                      'interest_rate': '12.5000',
                      'interest_method': 'flat',
                      'interest_frequency': 'monthly',
                      'grace_period': 1,
                      'first_repayment_date': '2026-12-15',
                      'maturity_date': '2027-06-15',
                      'total_interest': '75.00',
                      'total_fees': '5.00',
                      'total_penalties': '2.00',
                      'total_paid': '250.00',
                    },
                  }
                : {
                    'items': [_loanJson()],
                  };

            handler.resolve(
              Response<Map<String, dynamic>>(
                requestOptions: options,
                data: {
                  'success': true,
                  'data': data,
                  'meta': {
                    'current_page': 2,
                    'last_page': 3,
                    'per_page': 20,
                    'total': 45,
                  },
                },
              ),
            );
          },
        ),
      );
      final api = CustomerLoanApiService(
        apiClient: ApiClient(
          config: AppConfig.forEnvironment(AppEnvironment.development),
          dio: dio,
        ),
      );

      final loans = await api.getLoans(page: 2);
      final detail = await api.getLoan(7);
      final schedule = await api.getSchedule(loanId: 7, page: 2);
      final loanRepayments = await api.getLoanRepayments(loanId: 7, page: 2);
      final repayments = await api.getRepayments(page: 2);

      expect(loans.items.single.loanNumber, 'LN-100');
      expect(loans.items.single.outstandingBalance, 800);
      expect(loans.hasMore, isTrue);
      expect(detail.interestRate, 12.5);
      expect(detail.totalInterest, 75);
      expect(detail.totalPaid, 250);
      expect(schedule.items.single.status, 'partial');
      expect(schedule.items.single.balance, 92);
      expect(loanRepayments.items.single.reference, 'RCPT-12');
      expect(loanRepayments.items.single.id, 12);
      expect(repayments.items.single.loanNumber, 'LN-100');
      expect(requests.map((request) => request.uri.path), [
        '/api/v1/loans',
        '/api/v1/loans/7',
        '/api/v1/loans/7/schedule',
        '/api/v1/loans/7/repayments',
        '/api/v1/repayments',
      ]);
      expect(requests.first.queryParameters, {'page': 2, 'per_page': 20});
    },
  );

  test('401 while loading loans expires the authenticated session', () async {
    final storage = _MemoryTokenStorage('expired-token');
    final session = AuthSession(tokenStorage: storage);
    await session.restoration;
    final dio = Dio();
    final api = CustomerLoanApiService(
      apiClient: ApiClient(
        config: AppConfig.forEnvironment(AppEnvironment.development),
        dio: dio,
        tokenStorage: storage,
        onUnauthorized: session.expireSession,
      ),
    );
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          handler.reject(
            DioException(
              requestOptions: options,
              type: DioExceptionType.badResponse,
              response: Response<dynamic>(
                requestOptions: options,
                statusCode: 401,
              ),
            ),
          );
        },
      ),
    );

    await expectLater(api.getLoans(), throwsA(isA<ApiException>()));
    expect(session.isAuthenticated, isFalse);
    expect(storage.token, isNull);
    session.dispose();
  });
}

Map<String, dynamic> _loanJson() => {
  'id': 7,
  'loan_number': 'LN-100',
  'status': 'active',
  'principal_amount': '1000.00',
  'disbursed_amount': '950.00',
  'term': 6,
  'term_unit': 'months',
  'repayment_frequency': 'monthly',
  'disbursement_date': '2026-11-15',
  'outstanding_balance': '800.00',
};

class _MemoryTokenStorage implements TokenStorage {
  _MemoryTokenStorage(this.token);

  String? token;

  @override
  Future<void> deleteToken() async => token = null;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> writeToken(String token) async => this.token = token;
}
