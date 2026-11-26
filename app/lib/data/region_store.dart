import 'package:shared_preferences/shared_preferences.dart';

import '../domain/region_store.dart';

/// Only the selected region ID is stored, never responses or credentials.
class PreferencesRegionStore implements RegionStore {
  final SharedPreferencesAsync _preferences = SharedPreferencesAsync();
  static const _key = 'selected_region_id';
  @override
  Future<String?> readId() => _preferences.getString(_key);
  @override
  Future<void> writeId(String id) => _preferences.setString(_key, id);
}
