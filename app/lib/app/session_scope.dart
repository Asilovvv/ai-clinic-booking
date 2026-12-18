import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:ai_clinic/auth/domain/user.dart';
import 'package:ai_clinic/booking/presentation/appointments_bloc.dart';
import 'package:ai_clinic/catalog/presentation/catalog_bloc.dart';
import 'package:ai_clinic/chat/presentation/chat_bloc.dart';
import 'package:ai_clinic/core/clock.dart';
import 'package:ai_clinic/di.dart';
import 'package:ai_clinic/owner/presentation/owner_agenda_cubit.dart';
import 'package:ai_clinic/owner/presentation/owner_cubit.dart';
import 'package:ai_clinic/owner/presentation/owner_stats_cubit.dart';
import 'package:ai_clinic/settings/presentation/settings_cubit.dart';

/// The blocs that live as long as the user is signed in. They sit above the
/// router, so every page, sheet and dialog can reach them. Each bloc gets its
/// use case from the service locator.
class SessionScope extends StatelessWidget {
  const SessionScope({super.key, required this.user, required this.child});

  final User user;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final settings = context.read<SettingsCubit>();
    if (user.isOwner) {
      return MultiBlocProvider(
        providers: [
          BlocProvider(create: (context) => OwnerCubit(sl(), sl())..load()),
          BlocProvider(create: (context) => OwnerAgendaCubit(sl(), today: sl<AppClock>().now())),
          BlocProvider(create: (context) => OwnerStatsCubit(sl())),
        ],
        child: child,
      );
    }
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => CatalogBloc(sl())..add(const CatalogRequested())),
        BlocProvider(
          create: (context) => ChatBloc(sl(), userName: user.name, strings: () => settings.state.strings),
        ),
        BlocProvider(create: (context) => AppointmentsBloc(sl())..add(const AppointmentsRequested())),
      ],
      child: child,
    );
  }
}
