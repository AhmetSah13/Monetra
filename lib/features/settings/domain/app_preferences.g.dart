// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_preferences.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AppPreferences _$AppPreferencesFromJson(Map<String, dynamic> json) =>
    _AppPreferences(
      themeMode:
          $enumDecodeNullable(_$ThemeModeEnumMap, json['themeMode']) ??
          ThemeMode.system,
      currency:
          $enumDecodeNullable(_$CurrencyEnumMap, json['currency']) ??
          Currency.lira,
      numberStyle:
          $enumDecodeNullable(_$NumberStyleEnumMap, json['numberStyle']) ??
          NumberStyle.automatic,
      language:
          $enumDecodeNullable(_$AppLanguageEnumMap, json['language']) ??
          AppLanguage.system,
      dateStyle:
          $enumDecodeNullable(_$DateStyleEnumMap, json['dateStyle']) ??
          DateStyle.written,
    );

Map<String, dynamic> _$AppPreferencesToJson(_AppPreferences instance) =>
    <String, dynamic>{
      'themeMode': _$ThemeModeEnumMap[instance.themeMode]!,
      'currency': _$CurrencyEnumMap[instance.currency]!,
      'numberStyle': _$NumberStyleEnumMap[instance.numberStyle]!,
      'language': _$AppLanguageEnumMap[instance.language]!,
      'dateStyle': _$DateStyleEnumMap[instance.dateStyle]!,
    };

const _$ThemeModeEnumMap = {
  ThemeMode.system: 'system',
  ThemeMode.light: 'light',
  ThemeMode.dark: 'dark',
};

const _$CurrencyEnumMap = {
  Currency.lira: 'lira',
  Currency.usd: 'usd',
  Currency.eur: 'eur',
  Currency.gbp: 'gbp',
};

const _$NumberStyleEnumMap = {
  NumberStyle.automatic: 'automatic',
  NumberStyle.turkish: 'turkish',
  NumberStyle.english: 'english',
};

const _$AppLanguageEnumMap = {
  AppLanguage.system: 'system',
  AppLanguage.english: 'english',
  AppLanguage.turkish: 'turkish',
};

const _$DateStyleEnumMap = {
  DateStyle.dayFirst: 'dayFirst',
  DateStyle.written: 'written',
  DateStyle.iso: 'iso',
};
