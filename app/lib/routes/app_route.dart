import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import 'package:ai_clinic/app/customer_shell.dart';
import 'package:ai_clinic/app/splash_screen.dart';
import 'package:ai_clinic/auth/domain/user.dart';
import 'package:ai_clinic/auth/presentation/auth_bloc.dart';
import 'package:ai_clinic/auth/presentation/login_screen.dart';
import 'package:ai_clinic/catalog/domain/business.dart';
import 'package:ai_clinic/catalog/presentation/business_loader.dart';
import 'package:ai_clinic/catalog/presentation/business_screen.dart';
import 'package:ai_clinic/chat/presentation/chat_view.dart';
import 'package:ai_clinic/owner/presentation/owner_shell.dart';
import 'package:ai_clinic/settings/presentation/onboarding_screen.dart';
import 'package:ai_clinic/settings/presentation/settings_cubit.dart';

/// The addresses of the app's pages. Screens navigate with them:
/// `context.go(AppRoutes.business(7))`.
abstract final class AppRoutes {
  static const splash = '/splash';
  static const onboarding = '/onboarding';
  static const login = '/login';

  /// The client's side: catalog, AI administrator, bookings and profile.
  static const home = '/';

  /// The owner's cabinet.
  static const owner = '/owner';

  /// The page of one business: /business/7
  static String business(int id) => '/business/$id';

  /// The AI administrator of one business: /business/7/chat
  static String businessChat(int id) => '/business/$id/chat';
}

/// The pages of a business. An id has at most nine digits, so it always fits an int.
final _businessPages = RegExp(r'^/business/\d{1,9}(/chat)?$');

/// The pages before sign-in. The guard sends a visitor there by itself, so they
/// say nothing about where the visitor wants to go.
const _beforeSignIn = {AppRoutes.splash, AppRoutes.onboarding, AppRoutes.login};

/// The address a visitor asked for before signing in: a link to a business, or
/// the page that was open when the browser reloaded. The client's session that
/// starts next opens there instead of the catalog.
class AskedPage {
  String? _location;

  /// Looks at an address asked for before sign-in. A page of a business is
  /// remembered; any other page of the app replaces it with nothing, because
  /// the latest address asked for is the one that counts.
  void note(String location) {
    // "/business/7/" is the same page as "/business/7".
    final page = location.length > 1 && location.endsWith('/') ? location.substring(0, location.length - 1) : location;
    if (_businessPages.hasMatch(page)) {
      _location = page;
    } else if (!_beforeSignIn.contains(page)) {
      _location = null;
    }
  }

  /// The remembered address; it is forgotten once taken.
  String? take() {
    final location = _location;
    _location = null;
    return location;
  }
}

/// The routes of one session. [user] is null until somebody signs in; the app
/// builds a new router when a session starts or ends, so a page of one account
/// never stays on screen for another. [refresh] makes the router ask [guardRoute]
/// again when the settings or the sign-in state change. [asked] carries a page
/// asked for before the sign-in over to the session after it.
GoRouter createAppRoute({
  required User? user,
  required SettingsCubit settings,
  required AuthBloc auth,
  required Listenable refresh,
  required AskedPage asked,
}) {
  // Taken by every new session, so an address noted long ago never opens later.
  final askedPage = user == null ? null : asked.take();
  final String start;
  if (user == null) {
    start = AppRoutes.splash;
  } else if (user.isOwner) {
    start = AppRoutes.owner;
  } else {
    start = askedPage ?? AppRoutes.home;
  }
  return GoRouter(
    initialLocation: start,
    // Every router starts on the page chosen here. The address the app was
    // launched with is read once, when the app starts (see SmileApp), so it
    // cannot come back with a later session.
    overridePlatformDefaultLocation: true,
    // The pages before sign-in share one entry of the browser's history, so
    // Back never returns to the sign-in form of a session that has started.
    routerNeglect: user == null,
    refreshListenable: refresh,
    redirect: (context, state) {
      if (user == null) asked.note(state.uri.path);
      return guardRoute(state.uri.path, user: user, settings: settings.state, auth: auth.state);
    },
    routes: <RouteBase>[
      // The three pages before sign-in replace each other at once, without a page animation.
      GoRoute(path: AppRoutes.splash, pageBuilder: (context, state) => _instant(state, const SplashScreen())),
      GoRoute(path: AppRoutes.onboarding, pageBuilder: (context, state) => _instant(state, const OnboardingScreen())),
      GoRoute(path: AppRoutes.login, pageBuilder: (context, state) => _instant(state, const LoginScreen())),
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => user == null ? const SplashScreen() : CustomerShell(user: user),
        routes: <RouteBase>[
          GoRoute(
            path: 'business/:id',
            builder: (context, state) {
              final id = _businessId(state);
              // The key gives every id a page of its own: after /business/1 the address
              // /business/2 loads the second business instead of keeping the first on screen.
              return BusinessScreen(key: ValueKey('business-$id'), businessId: id, preview: _preview(state, id));
            },
            routes: <RouteBase>[
              GoRoute(
                path: 'chat',
                builder: (context, state) {
                  final id = _businessId(state);
                  // The page of the business hands the business over. An address typed by
                  // hand or a reload has none, so the chat finds the business by its id.
                  return BusinessLoader(
                    key: ValueKey('business-chat-$id'),
                    businessId: id,
                    preview: _preview(state, id),
                    builder: (context, business) => BusinessChatPage(business: business),
                  );
                },
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.owner,
        builder: (context, state) => user == null ? const SplashScreen() : OwnerGate(user: user),
      ),
    ],
  );
}

NoTransitionPage<void> _instant(GoRouterState state, Widget child) =>
    NoTransitionPage<void>(key: state.pageKey, child: child);

/// The id in the address. [guardRoute] lets a client through only with a short number here.
int _businessId(GoRouterState state) => int.parse(state.pathParameters['id']!);

/// The business the page before handed over with `extra`, when it is the one in
/// the address. The router keeps `extra` only until its next refresh, so a page
/// must also work without it.
Business? _preview(GoRouterState state, int id) {
  final extra = state.extra;
  return extra is Business && extra.id == id ? extra : null;
}

/// Where the app must be instead of [location], or null when [location] is allowed.
///
/// The app shows the splash while settings load and the onboarding on the first
/// launch. Then, before sign-in ([user] is null), it shows exactly one page: the
/// splash while the saved session is checked, after it the sign-in form. After
/// sign-in a client sees the client's pages and an owner the cabinet.
String? guardRoute(
  String location, {
  required User? user,
  required SettingsState settings,
  required AuthState auth,
}) {
  final String page;
  if (!settings.loaded) {
    page = AppRoutes.splash;
  } else if (!settings.onboardingDone) {
    page = AppRoutes.onboarding;
  } else if (user == null) {
    page = switch (auth) {
      AuthUnauthenticated() => AppRoutes.login,
      // Keep the sign-in form on screen while a request is in flight.
      AuthLoading() => location == AppRoutes.login ? AppRoutes.login : AppRoutes.splash,
      // Somebody has just signed in: the app of the new session takes over, this page stays as it is.
      AuthAuthenticated() => location,
      AuthInitial() => AppRoutes.splash,
    };
  } else if (user.isOwner) {
    page = AppRoutes.owner;
  } else {
    page = location == AppRoutes.home || _businessPages.hasMatch(location) ? location : AppRoutes.home;
  }
  return page == location ? null : page;
}

/// Notifies its listeners when one of the streams emits: the router listens to
/// the states of blocs through it.
class StreamsListenable extends ChangeNotifier {
  StreamsListenable(Iterable<Stream<Object?>> streams) {
    _subscriptions = [for (final stream in streams) stream.listen((_) => notifyListeners())];
  }

  late final List<StreamSubscription<Object?>> _subscriptions;

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    super.dispose();
  }
}
