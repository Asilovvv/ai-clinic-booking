import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:ai_clinic/catalog/domain/business.dart';
import 'package:ai_clinic/catalog/domain/catalog_use_case.dart';
import 'package:ai_clinic/catalog/presentation/business_cubit.dart';
import 'package:ai_clinic/core/load_status.dart';
import 'package:ai_clinic/di.dart';
import 'package:ai_clinic/settings/presentation/settings_cubit.dart';
import 'package:ai_clinic/shared/widgets/common.dart';

/// Finds the business a page is about, then builds the page.
///
/// With a [preview] (the page before handed the business over) [builder] runs
/// at once and the server is not asked. Without it (an address typed by hand, a
/// reload) the business is loaded by [businessId] first; until then the page
/// shows [BusinessPlaceholder].
class BusinessLoader extends StatelessWidget {
  const BusinessLoader({super.key, required this.businessId, this.preview, required this.builder});

  final int businessId;
  final Business? preview;
  final Widget Function(BuildContext context, Business business) builder;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        final cubit = BusinessCubit(sl<CatalogUseCase>(), businessId, preview: preview);
        if (preview == null) cubit.load();
        return cubit;
      },
      child: BlocBuilder<BusinessCubit, BusinessState>(
        builder: (context, state) {
          final business = state.business;
          return business == null ? BusinessPlaceholder(state: state) : builder(context, business);
        },
      ),
    );
  }
}

/// What a page shows until its business is known: a spinner, or the reason the
/// load failed and a button to try again. Needs a [BusinessCubit] above it.
class BusinessPlaceholder extends StatelessWidget {
  const BusinessPlaceholder({super.key, required this.state});

  final BusinessState state;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return Scaffold(
      appBar: AppBar(),
      body: state.status == LoadStatus.failure
          ? EmptyState(
              icon: Icons.cloud_off_outlined,
              title: strings.loadError,
              text: state.error,
              action: FilledButton.tonal(
                onPressed: () => context.read<BusinessCubit>().load(),
                child: Text(strings.retry),
              ),
            )
          : const Center(child: CircularProgressIndicator()),
    );
  }
}
