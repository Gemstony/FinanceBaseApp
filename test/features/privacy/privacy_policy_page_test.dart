import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:financebaseapp/features/privacy/data/data_deletion_request.dart';
import 'package:financebaseapp/features/privacy/data/data_deletion_request_api.dart';
import 'package:financebaseapp/features/privacy/presentation/privacy_policy_page.dart';

void main() {
  testWidgets(
    'privacy page explains retention and submits a confirmed request',
    (tester) async {
      final api = _FakeDataDeletionRequestApi();
      await tester.pumpWidget(
        MaterialApp(home: PrivacyPolicyPage(deletionRequestApi: api)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Information we use'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Retention'), 400);
      expect(find.text('Retention'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.textContaining(
          'does not guarantee that every record can be erased',
        ),
        400,
      );
      expect(
        find.textContaining(
          'does not guarantee that every record can be erased',
        ),
        findsOneWidget,
      );

      await tester.ensureVisible(find.byType(FilledButton).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Request data deletion'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('does not immediately close your account'),
        findsOneWidget,
      );
      await tester.tap(find.text('Submit request'));
      await tester.pumpAndSettle();

      expect(api.submissions, 1);
      expect(find.text('Request status: Pending review'), findsOneWidget);
      expect(find.text('Request data deletion'), findsOneWidget);
    },
  );
}

class _FakeDataDeletionRequestApi implements DataDeletionRequestApi {
  int submissions = 0;
  DataDeletionRequest? request;

  @override
  Future<DataDeletionRequest?> getRequest() async => request;

  @override
  Future<DataDeletionRequest> submitRequest() async {
    submissions++;
    request = DataDeletionRequest(
      status: 'pending',
      createdAt: DateTime.utc(2026, 12, 1),
      updatedAt: DateTime.utc(2026, 12, 1),
    );
    return request!;
  }
}
