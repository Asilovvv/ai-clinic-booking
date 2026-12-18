import 'package:equatable/equatable.dart';

/// What the app remembers on the device between launches.
class AppSettings extends Equatable {
  const AppSettings({this.onboardingDone = false, this.theme = 'system', this.lang = 'ru', this.serverUrl = ''});

  /// The welcome pages were seen.
  final bool onboardingDone;

  /// "system", "light" or "dark".
  final String theme;

  /// "ru", "ky" or "en".
  final String lang;

  /// Server address typed by the user; empty means the built-in one.
  final String serverUrl;

  @override
  List<Object?> get props => [onboardingDone, theme, lang, serverUrl];
}
