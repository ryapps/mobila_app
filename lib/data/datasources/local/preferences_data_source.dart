import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../models/user_profile_model.dart';

class PreferencesDataSource {
  PreferencesDataSource(this._preferences);

  static const _profileKey = 'mobila_profile';

  final SharedPreferences _preferences;

  Future<UserProfileModel?> getProfile() async {
    final raw = _preferences.getString(_profileKey);
    if (raw == null) {
      return null;
    }
    final map = jsonDecode(raw) as Map<String, dynamic>;
    return UserProfileModel.fromMap(map);
  }

  Future<void> saveProfile(UserProfileModel profile) async {
    final raw = jsonEncode(profile.toMap());
    await _preferences.setString(_profileKey, raw);
  }

  Future<void> clearProfile() async {
    await _preferences.remove(_profileKey);
  }
}
