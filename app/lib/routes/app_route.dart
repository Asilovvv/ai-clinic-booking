import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import 'package:ai_clinic/app/customer_shell.dart';
import 'package:ai_clinic/app/splash_screen.dart';
import 'package:ai_clinic/auth/domain/user.dart';
import 'package:ai_clinic/auth/presentation/auth_bloc.dart';
import 'package:ai_clinic/auth/presentation/login_screen.dart';
import 'package:ai_clinic/catalog/domain/business.dart';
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

final _businessPages = RegExp(r'^/business/\d+(/chat)?$');

/// The routes of one session. [user] is null until somebody signs in; the app
/// builds a new router when a session starts or ends, so a page of one account
/// never stays on screen for another. [refresh] makes the router ask [guardRoute]
/// again when the settings or the sign-in state change.
GoRouter createAppRoute({
  required User? user,
  required SettingsCubit settings,
  required AuthBloc auth,
  required Listenable refresh,
}) {
  return GoRouter(
    initialLocation: user == null ? AppRoutes.splash : (user.isOwner ? AppRoutes.owner : AppRoutes.home),
    refreshListenable: refresh,
    redirect: (context, state) => guardRoute(state.uri.path, user: user, settings: settings.state, auth: auth.state),
    routes: <RouteBase>[
      GoRoute(path: AppRoutes.splash, builder: (context, state) => const SplashScreen()),
      GoRoute(path: AppRoutes.onboarding, builder: (context, state) => const OnboardingScreen()),
      GoRoute(path: AppRoutes.login, builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => user == null ? const SplashScreen() : CustomerShell(user: user),
        routes: <RouteBase>[
          GoRoute(
            path: 'business/:id',
            builder: (context, state) => BusinessScreen(
              businessId: int.parse(state.pathParameters['id']!),
              // The catalog hands over its summary of the business; an address typed by hand has none.
              preview: _business(state),
            ),
            routes: <RouteBase>[
              GoRoute(
                path: 'chat',
                // The chat is opened from the page of a business, which hands the business over.
                // Without it (an address typed by hand) the page of the business opens instead.
                redirect: (context, state) =>
                    _business(state) == null ? AppRoutes.business(int.parse(state.pathParameters['id']!)) : null,
                builder: (context, state) => BusinessChatPage(business: _business(state)!),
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

Business? _business(GoRouterState state) => state.extra is Business ? state.extra! as Business : null;

/// Where the app must be instead of [location], or null when [location] is allowed.
///
/// Before sign-in ([user] is null) the app shows exactly one page: the splash while
/// settings load or the saved session is checked, the onboarding on the first
/// launch, then the sign-in form. After sign-in a client sees the client's pages
/// and an owner the cabinet.
String? guardRoute(
  String location, {
  required User? user,
  required SettingsState settings,
  required AuthState auth,
}) {
  if (user == null) {
    final String page;
    if (!settings.loaded) {
      page = AppRoutes.splash;
    } else if (!settings.onboardingDone) {
      page = AppRoutes.onboarding;
    } else {
      page = switch (auth) {
        AuthUnauthenticated() => AppRoutes.login,
        // Keep the sign-in form on screen while a request is in flight.
        AuthLoading() => location == AppRoutes.login ? AppRoutes.login : AppRoutes.splash,
        // Somebody has just signed in: the app of the new session takes over, this page stays as it is.
        AuthAuthenticated() => location,
        AuthInitial() => AppRoutes.splash,
      };
    }
    return page == location ? null : page;
  }
  if (user.isOwner) return location == AppRoutes.owner ? null : AppRoutes.owner;
  final clientPage = location == AppRoutes.home || _businessPages.hasMatch(location);
  return clientPage ? null : AppRoutes.home;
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
