import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:financebaseapp/features/payments/data/payment_models.dart';
import 'package:financebaseapp/features/payments/presentation/payment_information_page.dart';

import '../../helpers/fake_customer_payment_api.dart';

void main() {
  testWidgets('shows backend balance and copies the exact control number', (
    tester,
  ) async {
    final api = FakeCustomerPaymentApi();
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );

    await tester.pumpWidget(
      MaterialApp(home: PaymentInformationPage(paymentApi: api, loanId: 8)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Outstanding loan balance'), findsOneWidget);
    expect(find.text('420.50'), findsOneWidget);
    expect(find.text('No expiry information was provided.'), findsOneWidget);
    final number = tester.widget<SelectableText>(
      find.byKey(const Key('payment-control-number')),
    );
    expect(number.data, ' 00123456789 ');

    await tester.tap(find.text('Copy exact number'));
    await tester.pumpAndSettle();
    expect(copied, ' 00123456789 ');
    expect(find.text('Control number copied.'), findsOneWidget);
  });

  testWidgets('only reports payment success after backend confirmation', (
    tester,
  ) async {
    final api = FakeCustomerPaymentApi()
      ..statuses.addAll([
        const PaymentStatus(
          status: 'pending',
          confirmed: false,
          requiresReconciliation: false,
          outstandingBalance: 420.5,
          lastPayment: null,
          expiresAt: null,
        ),
        const PaymentStatus(
          status: 'confirmed',
          confirmed: true,
          requiresReconciliation: false,
          outstandingBalance: 390.5,
          lastPayment: null,
          expiresAt: null,
        ),
      ]);
    await tester.pumpWidget(
      MaterialApp(home: PaymentInformationPage(paymentApi: api, loanId: 8)),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Check payment status'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Check payment status'));
    await tester.pump();
    expect(find.text('Payment pending confirmation'), findsOneWidget);
    expect(find.text('Payment confirmed'), findsNothing);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text('Payment confirmed'), findsOneWidget);
    expect(api.requests.where((item) => item == 'status:8').length, 2);
  });

  testWidgets(
    'payment methods are foldable and show the requested safety notes',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: PaymentInformationPage(
            paymentApi: FakeCustomerPaymentApi(),
            loanId: 8,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('How to pay'),
        220,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Mixx by Yas'), findsNothing);
      await tester.tap(find.text('How to pay'));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Mixx by Yas'),
        220,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('USSD: *150*01#'), findsOneWidget);
      await tester.tap(find.text('Mixx by Yas'));
      await tester.pumpAndSettle();
      expect(find.text('Dial *150*01#.'), findsOneWidget);
      expect(find.text('Enter the ClickPesa Merchant Number.'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Payment security'),
        220,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        find.text('Never share your mobile money PIN with anyone.'),
        findsOneWidget,
      );
      expect(
        find.textContaining('receives payment confirmation.'),
        findsOneWidget,
      );
    },
  );
}
