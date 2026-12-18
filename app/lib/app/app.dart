import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:ai_clinic/app/phone_frame.dart';
import 'package:ai_clinic/app/session_scope.dart';
import 'package:ai_clinic/auth/domain/user.dart';
import 'package:ai_clinic/auth/presentation/auth_bloc.dart';
import 'package:ai_clinic/di.dart';
import 'package:ai_clinic/routes/app_route.dart';
import 'package:ai_clinic/settings/presentation/settings_cubit.dart';
import 'package:ai_clinic/shared/theme.dart';

/// The root of the app. `setupLocator()` must have run: the two blocs that live
/// as long as the app take their use cases from the service locator.
class SmileApp extends StatefulWidget {
  const SmileApp({super.key});

  @override
  State<SmileApp> createState() => _SmileAppState();
}

class _SmileAppState extends State<SmileApp> {
  late final _settings = SettingsCubit(sl());
  late final _auth = AuthBloc(sl());
  final _asked = AskedPage();

  @override
  void initState() {
    super.initState();
    // The address the app was started with: a link, or the address bar of a
    // browser after a reload. A client's session opens there.
    _asked.note(Uri.tryParse(WidgetsBinding.instance.platformDispatcher.defaultRouteName)?.path ?? AppRoutes.home);
    // The saved server address must be in place before the session is restored.
    _settings.load().whenComplete(() => _auth.add(const AuthStarted()));
  }

  @override
  void dispose() {
    _auth.close();
    _settings.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _settings),
        BlocProvider.value(value: _auth),
      ],
      child: _Root(asked: _asked),
    );
  }
}

class _Root extends StatelessWidget {
  const _Root({required this.asked});

  final AskedPage asked;

  @override
  Widget build(BuildContext context) {
    final user = context.select<AuthBloc, User?>((bloc) {
      final state = bloc.state;
      return state is AuthAuthenticated ? state.user : null;
    });
    // A new router and a new navigator for every session: nothing of the previous account stays on screen.
    final app = _SessionApp(key: ValueKey('app-${user?.id}'), user: user, asked: asked);
    return user == null ? app : SessionScope(key: ValueKey('session-${user.id}'), user: user, child: app);
  }
}

/// The app of one session: before sign-in, or of one signed-in user.
class _SessionApp extends StatefulWidget {
  const _SessionApp({super.key, required this.user, required this.asked});

  final User? user;
  final AskedPage asked;

  @override
  State<_SessionApp> createState() => _SessionAppState();
}

class _SessionAppState extends State<_SessionApp> {
  late final StreamsListenable _changes;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    final settings = context.read<SettingsCubit>();
    final auth = context.read<AuthBloc>();
    _changes = StreamsListenable([settings.stream, auth.stream]);
    _router = createAppRoute(
      user: widget.user,
      settings: settings,
      auth: auth,
      refresh: _changes,
      asked: widget.asked,
    );
  }

  @override
  void dispose() {
    _router.dispose();
    _changes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = context.select((SettingsCubit cubit) => cubit.state.themeMode);
    return MaterialApp.router(
      title: 'Smile AI',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: themeMode,
      builder: (context, child) => PhoneFrame(child: child!),
      routerConfig: _router,
    );
  }
}
