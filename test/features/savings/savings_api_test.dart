import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:financebaseapp/core/config/app_config.dart';
import 'package:financebaseapp/core/network/api_client.dart';
import 'package:financebaseapp/features/savings/data/savings_api.dart';

void main() {
  test('decodes savings accounts and paginated ledger transactions', () async {
    final dio = Dio();
    final requests = <RequestOptions>[];
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          requests.add(options);
          final isTransactions = options.uri.path.endsWith('/transactions');
          handler.resolve(
            Response<Map<String, dynamic>>(
              requestOptions: options,
              data: {
                'success': true,
                'data': {
                  'items': [
                    isTransactions
                        ? {
                            'reference': 'SAV-REF-001',
                            'transaction_type': 'deposit',
                            'amount': '75.50',
                            'balance_after': '125.50',
                            'description': 'Monthly deposit',
                            'created_at': '2026-12-01T09:30:00Z',
                          }
                        : {
                            'id': 9,
                            'account_number': 'SA-0009',
                            'product_name': 'Everyday savings',
                            'status': 'active',
                            'balance': '125.50',
                            'opened_date': '2026-01-15',
                            'closed_date': null,
                          },
                  ],
                },
                'meta': {
                  'current_page': 1,
                  'last_page': 2,
                  'per_page': 20,
                  'total': 21,
                },
              },
            ),
          );
        },
      ),
    );
    final api = CustomerSavingsApiService(
      apiClient: ApiClient(
        config: AppConfig.forEnvironment(AppEnvironment.development),
        dio: dio,
      ),
    );

    final accounts = await api.getAccounts();
    final transactions = await api.getTransactions(accountId: 9);

    expect(accounts.items.single.accountNumber, 'SA-0009');
    expect(accounts.items.single.balance, 125.5);
    expect(accounts.hasMore, isTrue);
    expect(transactions.items.single.transactionType, 'deposit');
    expect(transactions.items.single.amount, 75.5);
    expect(transactions.items.single.balanceAfter, 125.5);
    expect(requests.map((request) => request.uri.path), [
      '/api/v1/savings',
      '/api/v1/savings/9/transactions',
    ]);
  });
}
