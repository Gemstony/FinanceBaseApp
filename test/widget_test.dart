// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:financebaseapp/features/home/presentation/home_page.dart';
import 'package:financebaseapp/features/home/data/customer_dashboard_api.dart';

void main() {
  testWidgets('dashboard displays backend summary values', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: HomePage(dashboardApi: _FakeDashboardApi(), onOpenSavings: () {}),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Your financial snapshot'), findsOneWidget);
    expect(find.text('1,250.00'), findsNothing);
    expect(find.text('1250.00'), findsOneWidget);
    expect(find.text('Savings accounts'), findsOneWidget);
  });
}

class _FakeDashboardApi implements DashboardApi {
  @override
  Future<DashboardSnapshot> load() async => const DashboardSnapshot(
    totalOutstanding: 1250,
    savingsBalance: 225,
    loanCount: 1,
    savingsAccountCount: 1,
    nextDue: null,
    warnings: [],
    isStale: false,
    hasData: true,
  );
}
