import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/translation.dart';

class PreferencesAppStore implements AppPreferencesStore {
  final _preferences = SharedPreferencesAsync();
  static const key = 'sky_state.language_onboarding.v1';
  @override
  Future<AppPreferences> read() async {
    final raw = await _preferences.getString(key);
    if (raw == null) return const AppPreferences();
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final language = AppLanguage.fromCode(json['language'] as String?);
    final step = json['step'];
    if (language == null || step is! int || step < 0 || step > 2) {
      throw const FormatException('Unsupported local language preference');
    }
    return AppPreferences(language: language, onboardingStep: step);
  }

  @override
  Future<void> write(AppPreferences value) => _preferences.setString(
    key,
    jsonEncode({'language': value.language.code, 'step': value.onboardingStep}),
  );
}

class MemoryAppStore implements AppPreferencesStore {
  MemoryAppStore([this.value = const AppPreferences(onboardingStep: 2)]);
  AppPreferences value;
  @override
  Future<AppPreferences> read() async => value;
  @override
  Future<void> write(AppPreferences preferences) async {
    value = preferences;
  }
}

/// Stores only successful translations of app-owned, non-personal guidance.
/// A single bounded map avoids unbounded disk usage and is serialized by the service.
class PreferencesTranslationCache implements TranslationCache {
  final _preferences = SharedPreferencesAsync();
  static const _key = 'sky_state.translation_cache.v1';
  static const maximumEntries = 200;
  Future<Map<String, dynamic>> _readAll() async {
    final raw = await _preferences.getString(_key);
    if (raw == null) return {};
    try {
      return Map<String, dynamic>.from(jsonDecode(raw) as Map);
    } catch (_) {
      return {};
    }
  }

  @override
  Future<String?> read(String key) async {
    final entry = (await _readAll())[key];
    return entry is Map && entry['text'] is String
        ? entry['text'] as String
        : null;
  }

  @override
  Future<void> write(String key, String value, AppLanguage target) async {
    final entries = await _readAll();
    entries.remove(key);
    entries[key] = {'text': value, 'target': target.code};
    while (entries.length > maximumEntries) {
      entries.remove(entries.keys.first);
    }
    await _preferences.setString(_key, jsonEncode(entries));
  }

  @override
  Future<void> removeLanguage(AppLanguage target) async {
    final entries = await _readAll();
    entries.removeWhere(
      (_, value) => value is Map && value['target'] == target.code,
    );
    await _preferences.setString(_key, jsonEncode(entries));
  }
}
