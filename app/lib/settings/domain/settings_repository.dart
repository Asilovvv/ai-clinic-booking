import 'package:ai_clinic/settings/domain/app_settings.dart';

/// The settings saved on the device. The data layer implements it.
abstract class SettingsRepository {
  /// Reads the saved settings and points the app at the saved server address.
  Future<AppSettings> load();

  Future<void> saveTheme(String theme);

  Future<void> saveLang(String lang);

  Future<void> saveOnboardingDone();

  /// Points the app at [url] at once and saves it; an empty value restores the built-in address.
  Future<void> saveServerUrl(String url);
}
