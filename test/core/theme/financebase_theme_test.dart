import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:financebaseapp/core/theme/financebase_theme.dart';

void main() {
  test('defines matching light and dark brand themes', () {
    expect(FinanceBaseTheme.light.brightness, Brightness.light);
    expect(FinanceBaseTheme.dark.brightness, Brightness.dark);
    expect(FinanceBaseTheme.light.colorScheme.primary, FinanceBaseColors.navy);
    expect(
      FinanceBaseTheme.light.scaffoldBackgroundColor,
      FinanceBaseColors.lightSurface,
    );
    expect(
      FinanceBaseTheme.dark.scaffoldBackgroundColor,
      FinanceBaseColors.darkSurface,
    );
    expect(AppSpacing.md, 16);
    expect(AppSpacing.radius, 12);
  });
}
