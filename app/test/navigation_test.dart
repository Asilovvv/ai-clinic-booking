// What the router puts on screen when the address changes without a tap (the
// address bar of a browser, a link, a reload) and before somebody signs in.
import 'package:ai_clinic/app/app.dart';
import 'package:ai_clinic/app/splash_screen.dart';
import 'package:ai_clinic/auth/domain/auth_use_case.dart';
import 'package:ai_clinic/auth/presentation/auth_bloc.dart';
import 'package:ai_clinic/auth/presentation/login_screen.dart';
import 'package:ai_clinic/core/clock.dart';
import 'package:ai_clinic/routes/app_route.dart';
import 'package:ai_clinic/settings/presentation/settings_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_api.dart';
import 'support.dart';

/// A Monday at 12:30, so every business is open and the day still has free time.
final _now = DateTime(2030, 1, 7, 12, 30);

/// The router of the session on screen.
GoRouter _router(WidgetTester tester) => GoRouter.of(tester.element(find.byType(Scaffold).first));

String _address(WidgetTester tester) => _router(tester).routerDelegate.currentConfiguration.uri.path;

/// Changes the address the way a browser's address bar does: no tap, nothing handed over.
Future<void> _open(WidgetTester tester, String address) async {
  _router(tester).go(address);
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Ends the session on screen, as the "Sign out" button does.
Future<void> _signOut(WidgetTester tester) async {
  tester.element(find.byType(Scaffold).first).read<AuthBloc>().add(const AuthLogoutRequested());
  await tester.pumpAndSettle();
}

/// Starts the app from a link: the platform hands [address] over as the route
/// the app was launched with, and keeps saying so for the whole run, as
/// Android and iOS do.
Future<void> _startFromLink(WidgetTester tester, String address) async {
  tester.platformDispatcher.defaultRouteNameTestValue = address;
  addTearDown(tester.platformDispatcher.clearDefaultRouteNameTestValue);
  await startApp(tester, now: _now);
}

void main() {
  setUpAll(loadAppFonts);

  group('the page of a business', () {
    testWidgets('follows the id in the address', (tester) async {
      final api = await startApp(tester, now: _now, demo: 'customer');

      await _open(tester, AppRoutes.business(1));
      expect(find.text('Стоматология Smile'), findsWidgets);

      await _open(tester, AppRoutes.business(2));
      expect(api.calls, contains('GET /businesses/2'));
      expect(find.text('Барбершоп Blade'), findsWidgets);
      expect(find.text('Стоматология Smile'), findsNothing);
    });

    testWidgets('an id too long to be a number opens the catalog instead of an error', (tester) async {
      await startApp(tester, now: _now, demo: 'customer');

      await _open(tester, '/business/99999999999999999999');
      expect(tester.takeException(), isNull);
      expect(_address(tester), AppRoutes.home);
    });
  });

  group('the chat of a business', () {
    testWidgets('opens by its address alone and loads the business itself', (tester) async {
      final api = await startApp(tester, now: _now, demo: 'customer');

      await _open(tester, AppRoutes.businessChat(1));
      expect(_address(tester), AppRoutes.businessChat(1));
      expect(api.calls, contains('GET /businesses/1'));
      expect(find.textContaining('Я ИИ-администратор «Стоматология Smile»'), findsOneWidget);
    });

    testWidgets('opened from the page of the business asks the server for nothing more', (tester) async {
      final api = await startApp(tester, now: _now, demo: 'customer');
      await _tap(tester, find.text('Стоматология Smile'));
      final before = api.calls.length;

      await _tap(tester, find.text('Спросить ИИ-администратора'));
      expect(find.textContaining('Я ИИ-администратор «Стоматология Smile»'), findsOneWidget);
      expect(api.calls.sublist(before), isEmpty);
    });

    testWidgets('stays open and keeps the talk when the settings change', (tester) async {
      await startApp(tester, now: _now, demo: 'customer');
      await _tap(tester, find.text('Стоматология Smile'));
      await _tap(tester, find.text('Спросить ИИ-администратора'));
      await tester.enterText(find.byType(TextField).last, 'Хочу чистку зубов');
      await _tap(tester, find.byIcon(Icons.arrow_upward));
      expect(find.text('Хочу чистку зубов'), findsOneWidget);

      // Any change of the settings makes the router ask its guard again.
      await tester.element(find.byType(TextField).last).read<SettingsCubit>().setThemeMode(ThemeMode.dark);
      await tester.pumpAndSettle();

      expect(_address(tester), AppRoutes.businessChat(1));
      expect(find.text('Хочу чистку зубов'), findsOneWidget);
    });

    testWidgets('follows the id in the address', (tester) async {
      await startApp(tester, now: _now, demo: 'customer');

      await _open(tester, AppRoutes.businessChat(1));
      await _open(tester, AppRoutes.businessChat(2));
      expect(find.textContaining('Я ИИ-администратор «Барбершоп Blade»'), findsOneWidget);
      expect(find.textContaining('Я ИИ-администратор «Стоматология Smile»'), findsNothing);
    });

    testWidgets('of a business that does not exist shows the reason instead of a chat', (tester) async {
      await startApp(tester, now: _now, demo: 'customer');

      await _open(tester, AppRoutes.businessChat(4040));
      expect(_address(tester), AppRoutes.businessChat(4040));
      expect(find.text('Заведение не найдено'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
    });
  });

  group('a page asked for before sign-in', () {
    testWidgets('opens right after the sign-in', (tester) async {
      await startApp(tester, now: _now);

      await _open(tester, AppRoutes.business(2));
      expect(_address(tester), AppRoutes.login);
      expect(find.text('Вход'), findsOneWidget);

      await _tap(tester, find.byKey(const ValueKey('demo-customer')));
      expect(_address(tester), AppRoutes.business(2));
      expect(find.text('Барбершоп Blade'), findsWidgets);

      // The catalog is under it: Back leads there, as after a tap in the catalog.
      await _tap(tester, find.byType(BackButton));
      expect(_address(tester), AppRoutes.home);
    });

    testWidgets('opens after a reload: the saved session returns to the address in the browser', (tester) async {
      usePhoneScreen(tester);
      SharedPreferences.setMockInitialValues({'onboarding_done': true});
      final api = FakeApi(now: _now);
      await locatorFor(api)<AuthUseCase>().demoLogin('customer');
      api.token = null;
      setupAppLocator(api, clock: AppClock(() => _now));
      // A browser gives a freshly loaded app the address in its address bar...
      tester.platformDispatcher.defaultRouteNameTestValue = AppRoutes.businessChat(2);
      addTearDown(tester.platformDispatcher.clearDefaultRouteNameTestValue);

      await tester.pumpWidget(const SmileApp());
      expect(_address(tester), AppRoutes.splash);
      // ...and forgets it once the app has shown its first page: from then on
      // the browser reports "/" as the address the app was started with.
      tester.platformDispatcher.defaultRouteNameTestValue = AppRoutes.home;
      await tester.pumpAndSettle();

      expect(_address(tester), AppRoutes.businessChat(2));
      expect(find.textContaining('Я ИИ-администратор «Барбершоп Blade»'), findsOneWidget);
    });

    testWidgets('is not opened for an owner, and the next client starts from the catalog', (tester) async {
      await startApp(tester, now: _now);
      await _open(tester, AppRoutes.business(2));

      await _tap(tester, find.byKey(const ValueKey('demo-owner')));
      expect(_address(tester), AppRoutes.owner);

      await _signOut(tester);
      await _tap(tester, find.byKey(const ValueKey('demo-customer')));
      expect(_address(tester), AppRoutes.home);
    });

    testWidgets('is forgotten when the visitor asks for another page before signing in', (tester) async {
      await startApp(tester, now: _now);
      await _open(tester, AppRoutes.business(2));
      await _open(tester, AppRoutes.home);

      await _tap(tester, find.byKey(const ValueKey('demo-customer')));
      expect(_address(tester), AppRoutes.home);
    });

    testWidgets('a link that started the app opens once: the next sign-in starts from the catalog', (tester) async {
      await _startFromLink(tester, AppRoutes.business(2));
      expect(_address(tester), AppRoutes.login);

      await _tap(tester, find.byKey(const ValueKey('demo-customer')));
      expect(_address(tester), AppRoutes.business(2));

      await _signOut(tester);
      expect(_address(tester), AppRoutes.login);
      await _tap(tester, find.byKey(const ValueKey('demo-customer')));
      expect(_address(tester), AppRoutes.home);
    });

    testWidgets('a link that started the app is not for an owner, nor for the client after the owner', (tester) async {
      await _startFromLink(tester, AppRoutes.business(2));

      await _tap(tester, find.byKey(const ValueKey('demo-owner')));
      expect(_address(tester), AppRoutes.owner);

      await _signOut(tester);
      await _tap(tester, find.byKey(const ValueKey('demo-customer')));
      expect(_address(tester), AppRoutes.home);
    });
  });

  group('an address the app does not have', () {
    testWidgets('opens the sign-in form before sign-in', (tester) async {
      await startApp(tester, now: _now);

      await _open(tester, '/no-such-page');
      expect(tester.takeException(), isNull);
      expect(_address(tester), AppRoutes.login);
      expect(find.text('Вход'), findsOneWidget);
    });

    testWidgets('opens the catalog for a client and the cabinet for an owner', (tester) async {
      await startApp(tester, now: _now, demo: 'customer');
      await _open(tester, '/no-such-page');
      expect(tester.takeException(), isNull);
      expect(_address(tester), AppRoutes.home);

      await _signOut(tester);
      await _tap(tester, find.byKey(const ValueKey('demo-owner')));
      await _open(tester, '/no-such-page/at-all');
      expect(tester.takeException(), isNull);
      expect(_address(tester), AppRoutes.owner);
    });
  });

  group('before sign-in', () {
    testWidgets('the sign-in form replaces the splash at once, without a page animation', (tester) async {
      usePhoneScreen(tester);
      SharedPreferences.setMockInitialValues({'onboarding_done': true});
      setupAppLocator(FakeApi(now: _now), clock: AppClock(() => _now));

      await tester.pumpWidget(const SmileApp());
      expect(find.byType(SplashScreen), findsOneWidget);
      for (var frame = 0; frame < 100 && find.byType(LoginScreen).evaluate().isEmpty; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(find.byType(LoginScreen), findsOneWidget);

      // One more frame lets the navigator drop the page it has just replaced.
      await tester.pump();
      expect(find.byType(SplashScreen, skipOffstage: false), findsNothing);
      await tester.pumpAndSettle();
    });

    testWidgets('a saved session on a device that has not seen the onboarding starts with it', (tester) async {
      usePhoneScreen(tester);
      SharedPreferences.setMockInitialValues({});
      final api = FakeApi(now: _now);
      // An earlier start signed in and saved the token; this start has only the device's memory.
      await locatorFor(api)<AuthUseCase>().demoLogin('customer');
      api.token = null;
      setupAppLocator(api, clock: AppClock(() => _now));

      await tester.pumpWidget(const SmileApp());
      await tester.pumpAndSettle();
      expect(api.calls, contains('GET /me'));
      expect(find.text('Запись одной фразой'), findsOneWidget);

      await _tap(tester, find.text('Пропустить'));
      expect(find.descendant(of: find.byType(NavigationBar), matching: find.text('Каталог')), findsOneWidget);
    });
  });
}
