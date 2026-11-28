import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:financebaseapp/core/theme/financebase_theme.dart';

void main() {
  test('defines matching light and dark brand themes', () {
    expect(FinanceBaseTheme.light.brightness, Brightness.light);
    expect(FinanceBaseTheme.dark.brightness, Brightness.dark);
    expect(FinanceBaseTheme.light.colorScheme.primary, const Color(0xFF696CFF));
    expect(
      FinanceBaseTheme.light.scaffoldBackgroundColor,
      const Color(0xFFF5F5F9),
    );
    expect(
      FinanceBaseTheme.light.colorScheme.surfaceContainerLow,
      Colors.white,
    );
    expect(
      FinanceBaseTheme.dark.scaffoldBackgroundColor,
      const Color(0xFF2B2C40),
    );
    expect(
      FinanceBaseTheme.dark.colorScheme.surfaceContainerLow,
      const Color(0xFF2F3349),
    );
    expect(
      FinanceBaseTheme.dark.colorScheme.secondary,
      const Color(0xFFA5A7FF),
    );
    expect(AppSpacing.md, 16);
    expect(AppSpacing.radius, 12);
  });
}
