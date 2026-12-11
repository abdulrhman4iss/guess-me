import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/game_settings.dart';

/// حفظ وتحميل إعدادات اللعبة وأسماء اللاعبين عبر SharedPreferences.
class SettingsService {
  SettingsService({SharedPreferences? preferences})
      : _preferences = preferences;

  static const String _settingsKey = 'guess_me_settings';
  static const String _playerNamesKey = 'guess_me_player_names';

  final SharedPreferences? _preferences;

  Future<SharedPreferences> get _prefs async =>
      _preferences ?? await SharedPreferences.getInstance();

  /// حفظ إعدادات اللعبة كاملة.
  Future<bool> saveSettings(GameSettings settings) async {
    final prefs = await _prefs;
    return prefs.setString(_settingsKey, jsonEncode(settings.toJson()));
  }

  /// تحميل إعدادات اللعبة، أو الإعدادات الافتراضية إن لم تُحفظ بعد.
  Future<GameSettings> loadSettings() async {
    final prefs = await _prefs;
    final String? raw = prefs.getString(_settingsKey);
    if (raw == null || raw.isEmpty) {
      return const GameSettings();
    }
    try {
      final Map<String, dynamic> json =
          jsonDecode(raw) as Map<String, dynamic>;
      return GameSettings.fromJson(json);
    } on FormatException {
      return const GameSettings();
    }
  }

  /// حفظ أسماء اللاعبين (تُستخدم لملء شاشة إضافة اللاعبين عند العودة).
  Future<bool> savePlayerNames(List<String> names) async {
    final prefs = await _prefs;
    final List<String> cleaned = names
        .map((name) => name.trim())
        .where((name) => name.isNotEmpty)
        .toList();
    return prefs.setStringList(_playerNamesKey, cleaned);
  }

  /// تحميل أسماء اللاعبين المحفوظة، أو قائمة فارغة.
  Future<List<String>> loadPlayerNames() async {
    final prefs = await _prefs;
    return prefs.getStringList(_playerNamesKey) ?? <String>[];
  }

  /// مسح كل بيانات اللعبة المحفوظة (الإعدادات وأسماء اللاعبين).
  Future<bool> clearAll() async {
    final prefs = await _prefs;
    final bool settingsRemoved = await prefs.remove(_settingsKey);
    final bool namesRemoved = await prefs.remove(_playerNamesKey);
    return settingsRemoved && namesRemoved;
  }
}
