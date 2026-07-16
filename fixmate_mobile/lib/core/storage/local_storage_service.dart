import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  LocalStorageService._();

  static const _onboardingSeenKey = 'onboarding_seen';
  static const _selectedRoleKey = 'selected_role';

  static late SharedPreferences _preferences;

  static Future<void> init() async {
    _preferences = await SharedPreferences.getInstance();
  }

  static bool get hasSeenOnboarding =>
      _preferences.getBool(_onboardingSeenKey) ?? false;

  static Future<void> saveBool(String key, bool value) =>
      _preferences.setBool(key, value);

  static bool getBool(String key, {bool defaultValue = false}) =>
      _preferences.getBool(key) ?? defaultValue;

  static Future<void> saveString(String key, String value) =>
      _preferences.setString(key, value);

  static String? getString(String key) => _preferences.getString(key);

  static Future<void> remove(String key) => _preferences.remove(key);

  static Future<void> clear() => _preferences.clear();

  static Future<void> setOnboardingSeen(bool value) =>
      saveBool(_onboardingSeenKey, value);

  static String? get selectedRole => getString(_selectedRoleKey);

  static Future<void> setSelectedRole(String role) => saveString(
        _selectedRoleKey,
        role,
      );

  static Future<void> clearSessionState() async {
    await remove(_selectedRoleKey);
  }
}
