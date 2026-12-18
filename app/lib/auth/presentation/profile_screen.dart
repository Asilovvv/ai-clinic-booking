import 'package:flutter/material.dart';

import 'package:ai_clinic/auth/domain/user.dart';
import 'package:ai_clinic/settings/presentation/settings_cubit.dart';
import 'package:ai_clinic/settings/presentation/settings_section.dart';
import 'package:ai_clinic/shared/widgets/common.dart';

/// The client's account and the app settings.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.user});

  final User user;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
      children: [
        AccountCard(user: user),
        SectionTitle(context.strings.settings),
        const SettingsSection(),
      ],
    );
  }
}
