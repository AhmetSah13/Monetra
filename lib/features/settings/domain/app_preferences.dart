import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../../../core/money.dart';

part 'app_preferences.freezed.dart';
part 'app_preferences.g.dart';

enum NumberStyle {
  /// Follows the app language through `Intl.defaultLocale`.
  automatic(null, ''),
  turkish('tr_TR', '1.234,56'),
  english('en_US', '1,234.56');

  const NumberStyle(this.locale, this.sample);
  final String? locale;
  final String sample;
}

enum DateStyle {
  dayFirst('dd.MM.yyyy'),
  written('d MMM yyyy'),
  iso('yyyy-MM-dd');

  const DateStyle(this.pattern);
  final String pattern;
}

/// Null code follows the device.
enum AppLanguage {
  system(null),
  english('en'),
  turkish('tr');

  const AppLanguage(this.code);
  final String? code;
}

@freezed
abstract class AppPreferences with _$AppPreferences {
  const factory AppPreferences({
    @Default(ThemeMode.system) ThemeMode themeMode,
    @Default(Currency.lira) Currency currency,
    @Default(NumberStyle.automatic) NumberStyle numberStyle,
    @Default(AppLanguage.system) AppLanguage language,
    @Default(DateStyle.written) DateStyle dateStyle,
  }) = _AppPreferences;

  factory AppPreferences.fromJson(Map<String, dynamic> json) =>
      _$AppPreferencesFromJson(json);
}

abstract interface class PreferencesRepository {
  AppPreferences load();
  Future<void> save(AppPreferences preferences);
}
