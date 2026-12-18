import 'package:shared_preferences/shared_preferences.dart';

/// The settings as they lie on the device (SharedPreferences).
class SettingsDataSourceLocal {
  static const _themeKey = 'theme_mode';
  static const _langKey = 'lang';
  static const _onboardingKey = 'onboarding_done';
  static const _serverKey = 'server_url';

  Future<String?> readTheme() async => (await SharedPreferences.getInstance()).getString(_themeKey);

  Future<String?> readLang() async => (await SharedPreferences.getInstance()).getString(_langKey);

  Future<bool> readOnboardingDone() async => (await SharedPreferences.getInstance()).getBool(_onboardingKey) ?? false;

  Future<String> readServerUrl() async => (await SharedPreferences.getInstance()).getString(_serverKey) ?? '';

  Future<void> saveTheme(String theme) async => (await SharedPreferences.getInstance()).setString(_themeKey, theme);

  Future<void> saveLang(String lang) async => (await SharedPreferences.getInstance()).setString(_langKey, lang);

  Future<void> saveOnboardingDone() async => (await SharedPreferences.getInstance()).setBool(_onboardingKey, true);

  Future<void> saveServerUrl(String url) async => (await SharedPreferences.getInstance()).setString(_serverKey, url);
}
