import 'package:ai_clinic/settings/domain/app_settings.dart';
import 'package:ai_clinic/settings/domain/settings_repository.dart';

/// What the app does with its settings: read them at start, save every change.
class SettingsUseCase {
  SettingsUseCase(this._repository);

  final SettingsRepository _repository;

  Future<AppSettings> load() => _repository.load();

  Future<void> saveTheme(String theme) => _repository.saveTheme(theme);

  Future<void> saveLang(String lang) => _repository.saveLang(lang);

  Future<void> completeOnboarding() => _repository.saveOnboardingDone();

  /// A server address as it is kept: "192.168.1.5:8000" is read as
  /// "http://192.168.1.5:8000", an empty value stays empty (the built-in address).
  static String normalizeServerUrl(String value) {
    final url = value.trim();
    return url.isNotEmpty && !url.contains('://') ? 'http://$url' : url;
  }

  /// Points the app at [url] at once and saves it. [url] comes from [normalizeServerUrl].
  Future<void> saveServerUrl(String url) => _repository.saveServerUrl(url);
}
