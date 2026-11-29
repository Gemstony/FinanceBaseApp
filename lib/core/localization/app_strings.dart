import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'locale_controller.dart';

class AppStrings {
  const AppStrings(this.locale, this._messages, this._sourceMessages);

  final Locale locale;
  final Map<String, dynamic> _messages;
  final Map<String, dynamic> _sourceMessages;

  static AppStrings? maybeOf(BuildContext context) =>
      Localizations.of<AppStrings>(context, AppStrings);

  static const _englishFallback = AppStrings(Locale('en'), {}, {});

  static AppStrings of(BuildContext context) =>
      maybeOf(context) ?? _englishFallback;

  String text(String source) {
    final translated = _messages[_messageKey(source)];
    if (translated is String) return translated;

    String? bestSource;
    String? bestTranslation;
    for (final entry in _sourceMessages.entries) {
      final candidate = entry.value;
      if (candidate is! String ||
          candidate.length <= (bestSource?.length ?? 0) ||
          !source.startsWith(candidate) ||
          !_hasWordBoundary(source, candidate.length)) {
        continue;
      }
      final value = _messages[entry.key];
      if (value is String) {
        bestSource = candidate;
        bestTranslation = value;
      }
    }
    return bestSource == null
        ? source
        : '$bestTranslation${source.substring(bestSource.length)}';
  }

  static bool _hasWordBoundary(String value, int index) =>
      index == value.length ||
      !RegExp(r'[A-Za-z0-9]').hasMatch(value.substring(index, index + 1));

  static String _messageKey(String source) {
    final normalized = source
        .replaceAll(RegExp(r'[^A-Za-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    return 'msg_${normalized.isEmpty ? 'text' : normalized}';
  }
}

class AppStringsDelegate extends LocalizationsDelegate<AppStrings> {
  const AppStringsDelegate();

  @override
  bool isSupported(Locale locale) =>
      const {'en', 'sw'}.contains(locale.languageCode);

  @override
  Future<AppStrings> load(Locale locale) async {
    final languageCode = locale.languageCode == 'sw' ? 'sw' : 'en';
    final englishContents = await rootBundle.loadString(
      'assets/l10n/app_en.arb',
    );
    final contents = languageCode == 'en'
        ? englishContents
        : await rootBundle.loadString('assets/l10n/app_sw.arb');
    return AppStrings(
      Locale(languageCode),
      jsonDecode(contents) as Map<String, dynamic>,
      jsonDecode(englishContents) as Map<String, dynamic>,
    );
  }

  @override
  bool shouldReload(AppStringsDelegate old) => false;
}

class LocalizedText extends StatelessWidget {
  const LocalizedText(
    this.data, {
    super.key,
    this.style,
    this.strutStyle,
    this.textAlign,
    this.textDirection,
    this.locale,
    this.softWrap,
    this.overflow,
    this.textScaler,
    @Deprecated('Use textScaler instead.') this.textScaleFactor,
    this.maxLines,
    this.semanticsLabel,
    this.textWidthBasis,
    this.textHeightBehavior,
    this.selectionColor,
  });

  final String data;
  final TextStyle? style;
  final StrutStyle? strutStyle;
  final TextAlign? textAlign;
  final TextDirection? textDirection;
  final Locale? locale;
  final bool? softWrap;
  final TextOverflow? overflow;
  final TextScaler? textScaler;
  @Deprecated('Use textScaler instead.')
  final double? textScaleFactor;
  final int? maxLines;
  final String? semanticsLabel;
  final TextWidthBasis? textWidthBasis;
  final TextHeightBehavior? textHeightBehavior;
  final Color? selectionColor;

  @override
  Widget build(BuildContext context) {
    return Text(
      AppStrings.maybeOf(context)?.text(data) ?? data,
      style: style,
      strutStyle: strutStyle,
      textAlign: textAlign,
      textDirection: textDirection,
      locale: locale,
      softWrap: softWrap,
      overflow: overflow,
      textScaler:
          textScaler ??
          (textScaleFactor == null
              ? null
              : TextScaler.linear(textScaleFactor!)),
      maxLines: maxLines,
      semanticsLabel: semanticsLabel,
      textWidthBasis: textWidthBasis,
      textHeightBehavior: textHeightBehavior,
      selectionColor: selectionColor,
    );
  }
}

class LocaleSelector extends StatelessWidget {
  const LocaleSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = LocaleScope.maybeOf(context);
    if (controller == null) return const SizedBox.shrink();
    return DropdownButton<Locale>(
      value: controller.locale,
      underline: const SizedBox.shrink(),
      icon: const Icon(Icons.language),
      onChanged: (locale) {
        if (locale != null) controller.setLocale(locale);
      },
      items: const [
        DropdownMenuItem(value: Locale('sw'), child: Text('Kiswahili')),
        DropdownMenuItem(value: Locale('en'), child: Text('English')),
      ],
    );
  }
}
