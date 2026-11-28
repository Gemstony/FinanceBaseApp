import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:financebaseapp/core/widgets/app_buttons.dart';
import 'package:financebaseapp/core/widgets/app_empty_state.dart';
import 'package:financebaseapp/core/widgets/app_error_state.dart';
import 'package:financebaseapp/core/widgets/app_loading_state.dart';
import 'package:financebaseapp/core/widgets/app_text_field.dart';
import 'package:financebaseapp/core/widgets/confirmation_dialog.dart';

void main() {
  testWidgets('shows a loading indicator with an optional status message', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: AppLoadingState(message: 'Loading accounts')),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Loading accounts'), findsOneWidget);
  });

  testWidgets('empty state invokes its optional action', (tester) async {
    var actionCalled = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppEmptyState(
            title: 'No accounts',
            message: 'Accounts will appear here.',
            actionLabel: 'Refresh',
            onAction: () => actionCalled = true,
          ),
        ),
      ),
    );

    await tester.tap(find.text('Refresh'));
    expect(actionCalled, isTrue);
  });

  testWidgets('error state invokes retry when supplied', (tester) async {
    var retryCalled = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppErrorState(
            message: 'Unable to load accounts.',
            onRetry: () => retryCalled = true,
          ),
        ),
      ),
    );

    await tester.tap(find.text('Try again'));
    expect(retryCalled, isTrue);
  });

  testWidgets('field displays a validation message', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AppTextField(
            label: 'Customer number',
            errorText: 'Customer number is required.',
          ),
        ),
      ),
    );

    expect(find.text('Customer number'), findsOneWidget);
    expect(find.text('Customer number is required.'), findsOneWidget);
  });

  testWidgets(
    'primary button disables while loading and secondary stays usable',
    (tester) async {
      var primaryCalled = false;
      var secondaryCalled = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                AppPrimaryButton(
                  label: 'Continue',
                  onPressed: () => primaryCalled = true,
                  isLoading: true,
                ),
                AppSecondaryButton(
                  label: 'Cancel',
                  onPressed: () => secondaryCalled = true,
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.tap(find.byType(FilledButton));
      await tester.tap(find.text('Cancel'));
      expect(primaryCalled, isFalse);
      expect(secondaryCalled, isTrue);
    },
  );

  testWidgets('confirmation dialog returns the selected result', (
    tester,
  ) async {
    bool? confirmed;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                confirmed = await showConfirmationDialog(
                  context: context,
                  title: 'Sign out?',
                  message: 'You will need to sign in again.',
                  confirmLabel: 'Sign out',
                  isDestructive: true,
                );
              },
              child: const Text('Open dialog'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open dialog'));
    await tester.pumpAndSettle();
    expect(find.text('Sign out?'), findsOneWidget);
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();

    expect(confirmed, isTrue);
  });
}
