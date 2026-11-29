import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract interface class LocalePreferenceStorage {
  Future<String?> read();
  Future<void> write(String languageCode);
}

class SecureLocalePreferenceStorage implements LocalePreferenceStorage {
  SecureLocalePreferenceStorage({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const _key = 'preferred_language';
  final FlutterSecureStorage _storage;

  @override
  Future<String?> read() => _storage.read(key: _key);

  @override
  Future<void> write(String languageCode) =>
      _storage.write(key: _key, value: languageCode);
}

class LocaleController extends ChangeNotifier {
  LocaleController({LocalePreferenceStorage? storage})
    : _storage = storage ?? SecureLocalePreferenceStorage() {
    _restorePreference();
  }

  static const supportedLocales = [Locale('sw'), Locale('en')];
  final LocalePreferenceStorage _storage;
  Locale _locale = const Locale('sw');
  bool _disposed = false;
  bool _hasExplicitSelection = false;

  Locale get locale => _locale;

  Future<void> _restorePreference() async {
    try {
      final languageCode = await _storage.read();
      if (_disposed ||
          _hasExplicitSelection ||
          languageCode == null ||
          !supportedLocales.any(
            (locale) => locale.languageCode == languageCode,
          )) {
        return;
      }
      _locale = Locale(languageCode);
      notifyListeners();
    } catch (_) {
      // Language preference failures must not prevent the app from starting.
    }
  }

  Future<void> setLocale(Locale locale) async {
    if (!supportedLocales.any(
      (supported) => supported.languageCode == locale.languageCode,
    )) {
      return;
    }
    final next = Locale(locale.languageCode);
    _hasExplicitSelection = true;
    if (_locale == next) {
      try {
        await _storage.write(next.languageCode);
      } catch (_) {
        // Keep the current in-memory selection if persistence is unavailable.
      }
      return;
    }
    _locale = next;
    notifyListeners();
    try {
      await _storage.write(next.languageCode);
    } catch (_) {
      // Keep the current in-memory selection if persistence is unavailable.
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

class LocaleScope extends InheritedWidget {
  const LocaleScope({
    required this.controller,
    required super.child,
    super.key,
  });

  final LocaleController controller;

  static LocaleController? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LocaleScope>()?.controller;

  static LocaleController of(BuildContext context) {
    final scope = maybeOf(context);
    assert(scope != null, 'LocaleScope is missing from the widget tree.');
    return scope!;
  }

  @override
  bool updateShouldNotify(LocaleScope oldWidget) =>
      controller != oldWidget.controller;
}
