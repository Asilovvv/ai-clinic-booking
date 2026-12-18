import 'package:ai_clinic/core/api_client.dart';
import 'package:ai_clinic/settings/data/settings_data_source.dart';
import 'package:ai_clinic/settings/domain/app_settings.dart';
import 'package:ai_clinic/settings/domain/settings_repository.dart';

/// Settings live on the device; the server address also goes to the HTTP client.
class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl({required this.local, required this.api});

  final SettingsDataSourceLocal local;

  /// The client whose address follows the setting.
  final ApiClient api;

  @override
  Future<AppSettings> load() async {
    final serverUrl = await local.readServerUrl();
    if (serverUrl.isNotEmpty) api.baseUrl = serverUrl;
    return AppSettings(
      onboardingDone: await local.readOnboardingDone(),
      theme: await local.readTheme() ?? 'system',
      lang: await local.readLang() ?? 'ru',
      serverUrl: serverUrl,
    );
  }

  @override
  Future<void> saveTheme(String theme) => local.saveTheme(theme);

  @override
  Future<void> saveLang(String lang) => local.saveLang(lang);

  @override
  Future<void> saveOnboardingDone() => local.saveOnboardingDone();

  @override
  Future<void> saveServerUrl(String url) {
    // Before the first await: the next request already goes to the new address.
    api.baseUrl = url;
    return local.saveServerUrl(url);
  }
}
