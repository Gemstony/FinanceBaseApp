import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:financebaseapp/core/config/app_config.dart';
import 'package:financebaseapp/core/errors/api_exception.dart';
import 'package:financebaseapp/core/network/api_client.dart';
import 'package:financebaseapp/features/payments/data/customer_payment_api.dart';

void main() {
  test('uses backend payment endpoints and validates PDF responses', () async {
    final dio = Dio();
    final requests = <RequestOptions>[];
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          requests.add(options);
          final path = options.uri.path;
          final data = path.endsWith('/control-number')
              ? {
                  'loan_number': 'LN-100',
                  'available': true,
                  'control_number': '00123456789',
                  'reference': 'REF-100',
                  'provider': 'clickpesa',
                  'outstanding_balance': '420.50',
                  'generated_at': '2026-10-07T10:30:00Z',
                  'expires_at': null,
                  'regeneration_supported': false,
                }
              : path.endsWith('/payment-status')
              ? {
                  'status': 'confirmed',
                  'confirmed': true,
                  'requires_reconciliation': false,
                  'outstanding_balance': '390.50',
                  'last_payment': {'amount': '30.00'},
                  'expires_at': null,
                }
              : {'status': 'generation_requested'};
          handler.resolve(
            Response<dynamic>(
              requestOptions: options,
              statusCode: options.method == 'POST' ? 202 : 200,
              data: path.endsWith('/receipt') || path.endsWith('/statement')
                  ? <int>[37, 80, 68, 70, 45, 49]
                  : {'success': true, 'data': data},
            ),
          );
        },
      ),
    );
    final api = CustomerPaymentApiService(
      apiClient: ApiClient(
        config: AppConfig.forEnvironment(AppEnvironment.development),
        dio: dio,
      ),
    );

    final instructions = await api.getInstructions(8);
    await api.requestControlNumber(8);
    final status = await api.getStatus(8);
    final receipt = await api.getReceipt(11);
    final statement = await api.getStatement(8);

    expect(instructions.controlNumber, '00123456789');
    expect(instructions.outstandingBalance, 420.5);
    expect(instructions.expiresAt, isNull);
    expect(status.isConfirmed, isTrue);
    expect(status.lastPayment?.amount, 30);
    expect(String.fromCharCodes(receipt.take(4)), '%PDF');
    expect(String.fromCharCodes(statement.take(4)), '%PDF');
    expect(requests.map((request) => request.uri.path), [
      '/api/v1/loans/8/control-number',
      '/api/v1/loans/8/control-number/request',
      '/api/v1/loans/8/payment-status',
      '/api/v1/repayments/11/receipt',
      '/api/v1/loans/8/statement',
    ]);
    expect(requests[3].responseType, ResponseType.bytes);
    expect(requests[4].responseType, ResponseType.bytes);
  });

  test('rejects a non-PDF download instead of opening it', () async {
    final dio = Dio();
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) => handler.resolve(
          Response<dynamic>(
            requestOptions: options,
            statusCode: 200,
            data: <int>[1, 2, 3, 4],
          ),
        ),
      ),
    );
    final api = CustomerPaymentApiService(
      apiClient: ApiClient(
        config: AppConfig.forEnvironment(AppEnvironment.development),
        dio: dio,
      ),
    );
    await expectLater(api.getStatement(1), throwsA(isA<ApiException>()));
  });
}
