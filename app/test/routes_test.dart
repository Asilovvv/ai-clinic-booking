// The router's guard and the service locator.
import 'package:ai_clinic/auth/domain/auth_use_case.dart';
import 'package:ai_clinic/auth/domain/user.dart';
import 'package:ai_clinic/auth/presentation/auth_bloc.dart';
import 'package:ai_clinic/booking/domain/booking_use_case.dart';
import 'package:ai_clinic/catalog/domain/catalog_use_case.dart';
import 'package:ai_clinic/chat/domain/chat_use_case.dart';
import 'package:ai_clinic/core/api_client.dart';
import 'package:ai_clinic/core/clock.dart';
import 'package:ai_clinic/di.dart';
import 'package:ai_clinic/owner/domain/owner_use_case.dart';
import 'package:ai_clinic/routes/app_route.dart';
import 'package:ai_clinic/settings/domain/settings_use_case.dart';
import 'package:ai_clinic/settings/presentation/settings_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_api.dart';
import 'support.dart';

const _client = User(id: 1, name: 'Айдай', email: 'demo@smile.kg');
const _owner = User(id: 2, name: 'Асель', email: 'owner@smile.kg', role: 'owner');
const _ready = SettingsState(loaded: true, onboardingDone: true);

void main() {
  group('guardRoute before sign-in', () {
    String? guard(String location, {SettingsState settings = _ready, AuthState auth = const AuthUnauthenticated()}) =>
        guardRoute(location, user: null, settings: settings, auth: auth);

    test('the splash stays until the saved settings are read', () {
      expect(guard(AppRoutes.splash, settings: const SettingsState()), isNull);
      expect(guard(AppRoutes.login, settings: const SettingsState()), AppRoutes.splash);
    });

    test('the first launch shows the onboarding, whatever the sign-in state', () {
      const firstLaunch = SettingsState(loaded: true);
      expect(guard(AppRoutes.splash, settings: firstLaunch), AppRoutes.onboarding);
      expect(guard(AppRoutes.splash, settings: firstLaunch, auth: const AuthInitial()), AppRoutes.onboarding);
      expect(guard(AppRoutes.onboarding, settings: firstLaunch), isNull);
    });

    test('the splash waits for the saved session, then the sign-in form opens', () {
      expect(guard(AppRoutes.splash, auth: const AuthInitial()), isNull);
      expect(guard(AppRoutes.splash), AppRoutes.login);
      expect(guard(AppRoutes.onboarding), AppRoutes.login);
      expect(guard(AppRoutes.login), isNull);
    });

    test('the sign-in form stays on screen while a request is in flight and after it fails', () {
      expect(guard(AppRoutes.login, auth: const AuthLoading()), isNull);
      expect(guard(AppRoutes.login, auth: const AuthUnauthenticated(error: 'Неверный пароль')), isNull);
    });

    test('pages of an account cannot be opened by address', () {
      expect(guard(AppRoutes.home), AppRoutes.login);
      expect(guard(AppRoutes.business(7)), AppRoutes.login);
      expect(guard(AppRoutes.owner), AppRoutes.login);
    });

    test('after a sign-in the page stays as it is: the app of the new session takes over', () {
      expect(guard(AppRoutes.login, auth: const AuthAuthenticated(_client)), isNull);
    });
  });

  group('guardRoute after sign-in', () {
    String? guard(String location, User user) =>
        guardRoute(location, user: user, settings: _ready, auth: AuthAuthenticated(user));

    test('a client opens the catalog, a business and its chat', () {
      expect(guard(AppRoutes.home, _client), isNull);
      expect(guard(AppRoutes.business(7), _client), isNull);
      expect(guard(AppRoutes.businessChat(7), _client), isNull);
    });

    test('a client is sent home from every other address', () {
      expect(guard(AppRoutes.owner, _client), AppRoutes.home);
      expect(guard(AppRoutes.login, _client), AppRoutes.home);
      expect(guard('/business/seven', _client), AppRoutes.home);
      expect(guard('/business/7/reviews', _client), AppRoutes.home);
    });

    test('an owner sees the cabinet only', () {
      expect(guard(AppRoutes.owner, _owner), isNull);
      expect(guard(AppRoutes.home, _owner), AppRoutes.owner);
      expect(guard(AppRoutes.business(7), _owner), AppRoutes.owner);
    });

    test('a sign-out leaves the page as it is: the signed-out app takes over', () {
      expect(guardRoute(AppRoutes.home, user: _client, settings: _ready, auth: const AuthUnauthenticated()), isNull);
    });
  });

  group('setupLocator', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('builds every use case on the given server and clock', () async {
      final now = DateTime(2030, 1, 7, 12, 30);
      final api = FakeApi(now: now);
      final di = locatorFor(api, clock: AppClock(() => now));

      expect(di<ApiClient>(), same(api));
      expect(di<AppClock>().now(), now);
      expect(await di<AuthUseCase>().demoLogin('customer'), isA<User>());
      expect(await di<CatalogUseCase>().categories(), hasLength(10));
      expect(await di<BookingUseCase>().appointments(), isA<List<Object>>());
      expect(di<ChatUseCase>(), isNotNull);
      expect(di<OwnerUseCase>(), isNotNull);
      expect((await di<SettingsUseCase>().load()).onboardingDone, isFalse);
    });

    test('one use case per locator, and two locators share nothing', () {
      final first = locatorFor(FakeApi(now: DateTime(2030)));
      final second = locatorFor(FakeApi(now: DateTime(2030)));

      expect(first<CatalogUseCase>(), same(first<CatalogUseCase>()));
      expect(first<CatalogUseCase>(), isNot(same(second<CatalogUseCase>())));
      expect(first<ApiClient>(), isNot(same(second<ApiClient>())));
    });

    test('a second start of the app replaces what the first one registered', () {
      final firstServer = FakeApi(now: DateTime(2030));
      final secondServer = FakeApi(now: DateTime(2031));

      setupLocator(api: firstServer);
      final before = sl<CatalogUseCase>();
      setupLocator(api: secondServer);

      expect(sl<ApiClient>(), same(secondServer));
      expect(sl<CatalogUseCase>(), isNot(same(before)));
    });
  });

  test('a server address is kept with its scheme; an empty one means the built-in server', () {
    expect(SettingsUseCase.normalizeServerUrl(' 192.168.1.5:8000 '), 'http://192.168.1.5:8000');
    expect(SettingsUseCase.normalizeServerUrl('https://api.example.kg'), 'https://api.example.kg');
    expect(SettingsUseCase.normalizeServerUrl('  '), isEmpty);
  });
}
