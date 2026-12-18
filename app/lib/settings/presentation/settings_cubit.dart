import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:ai_clinic/core/strings.dart';
import 'package:ai_clinic/settings/domain/settings_use_case.dart';

class SettingsState extends Equatable {
  const SettingsState({
    this.loaded = false,
    this.onboardingDone = false,
    this.themeMode = ThemeMode.system,
    this.lang = AppLang.ru,
    this.serverUrl = '',
  });

  /// False until saved settings are read from the device.
  final bool loaded;
  final bool onboardingDone;
  final ThemeMode themeMode;
  final AppLang lang;

  /// Server address typed by the user; empty means the built-in one.
  final String serverUrl;

  AppStrings get strings => AppStrings(lang);

  SettingsState copyWith({
    bool? loaded,
    bool? onboardingDone,
    ThemeMode? themeMode,
    AppLang? lang,
    String? serverUrl,
  }) =>
      SettingsState(
        loaded: loaded ?? this.loaded,
        onboardingDone: onboardingDone ?? this.onboardingDone,
        themeMode: themeMode ?? this.themeMode,
        lang: lang ?? this.lang,
        serverUrl: serverUrl ?? this.serverUrl,
      );

  @override
  List<Object?> get props => [loaded, onboardingDone, themeMode, lang, serverUrl];
}

/// Theme, language, the "onboarding seen" flag and the server address, saved on the device.
class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this._useCase, {SettingsState initialState = const SettingsState()}) : super(initialState);

  final SettingsUseCase _useCase;

  Future<void> load() async {
    final saved = await _useCase.load();
    emit(SettingsState(
      loaded: true,
      onboardingDone: saved.onboardingDone,
      themeMode: ThemeMode.values.asNameMap()[saved.theme] ?? ThemeMode.system,
      lang: AppLang.values.asNameMap()[saved.lang] ?? AppLang.ru,
      serverUrl: saved.serverUrl,
    ));
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    emit(state.copyWith(themeMode: mode));
    await _useCase.saveTheme(mode.name);
  }

  Future<void> setLang(AppLang lang) async {
    emit(state.copyWith(lang: lang));
    await _useCase.saveLang(lang.name);
  }

  Future<void> completeOnboarding() async {
    emit(state.copyWith(onboardingDone: true));
    await _useCase.completeOnboarding();
  }

  /// Points the app at another server. An empty value restores the built-in
  /// address; "192.168.1.5:8000" is read as "http://192.168.1.5:8000".
  Future<void> setServerUrl(String value) async {
    final url = SettingsUseCase.normalizeServerUrl(value);
    // The app talks to the new server from this line on; the screen learns it next.
    final saved = _useCase.saveServerUrl(url);
    emit(state.copyWith(serverUrl: url));
    await saved;
  }
}

/// Shortcut: `context.strings.login`. Rebuilds the widget when the language
/// changes, so it may only be used inside `build`; callbacks read
/// `context.read<SettingsCubit>().state.strings`.
extension SettingsContext on BuildContext {
  AppStrings get strings => watch<SettingsCubit>().state.strings;
}
