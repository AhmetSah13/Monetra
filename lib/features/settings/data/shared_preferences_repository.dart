import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/app_preferences.dart';

class SharedPreferencesRepository implements PreferencesRepository {
  SharedPreferencesRepository(this._prefs);
  final SharedPreferences _prefs;
  static const _key = 'app_preferences';

  @override
  AppPreferences load() {
    final raw = _prefs.getString(_key);
    if (raw == null) return const AppPreferences();
    try {
      return AppPreferences.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on Object {
      // Unreadable preferences must not block startup; fall back to defaults.
      return const AppPreferences();
    }
  }

  @override
  Future<void> save(AppPreferences p) =>
      _prefs.setString(_key, jsonEncode(p.toJson()));
}
