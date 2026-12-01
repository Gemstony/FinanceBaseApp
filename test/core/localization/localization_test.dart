import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:financebaseapp/core/localization/app_strings.dart';
import 'package:financebaseapp/core/localization/locale_controller.dart';
import 'package:financebaseapp/l10n/app_localizations.dart';

void main() {
  testWidgets('switching language updates visible text and is persisted', (
    tester,
  ) async {
    final storage = _MemoryLocaleStorage();
    final controller = LocaleController(storage: storage);
    addTearDown(controller.dispose);

    await tester.pumpWidget(_LocaleHarness(controller: controller));
    await tester.pumpAndSettle();

    expect(controller.locale, const Locale('sw'));
    expect(find.text('Ingia'), findsOneWidget);
    expect(find.text('Faragha na data yako'), findsOneWidget);

    await tester.tap(find.byType(DropdownButton<Locale>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English').last);
    await tester.pumpAndSettle();

    expect(find.text('Sign in'), findsOneWidget);
    expect(find.text('Privacy and your data'), findsOneWidget);
    expect(storage.languageCode, 'en');
  });

  test('the saved language is restored on the next app launch', () async {
    final storage = _MemoryLocaleStorage()..languageCode = 'en';
    final controller = LocaleController(storage: storage);
    addTearDown(controller.dispose);

    await Future<void>.delayed(Duration.zero);

    expect(controller.locale, const Locale('en'));
  });
}

class _LocaleHarness extends StatelessWidget {
  const _LocaleHarness({required this.controller});

  final LocaleController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => MaterialApp(
        locale: controller.locale,
        localizationsDelegates: [
          ...AppLocalizations.localizationsDelegates,
          const AppStringsDelegate(),
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => LocaleScope(
          controller: controller,
          child: child ?? const SizedBox.shrink(),
        ),
        home: const Scaffold(
          body: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              LocalizedText('Sign in'),
              LocalizedText('Privacy and your data'),
              LocaleSelector(),
            ],
          ),
        ),
      ),
    );
  }
}

class _MemoryLocaleStorage implements LocalePreferenceStorage {
  String? languageCode;

  @override
  Future<String?> read() async => languageCode;

  @override
  Future<void> write(String languageCode) async {
    this.languageCode = languageCode;
  }
}
