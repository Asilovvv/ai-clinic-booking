import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:ai_clinic/core/api_exception.dart';
import 'package:ai_clinic/core/load_status.dart';
import 'package:ai_clinic/owner/domain/owner_stats.dart';
import 'package:ai_clinic/owner/domain/owner_use_case.dart';

class OwnerStatsState extends Equatable {
  const OwnerStatsState({this.status = LoadStatus.initial, this.stats = const OwnerStats(), this.error});

  final LoadStatus status;
  final OwnerStats stats;
  final String? error;

  @override
  List<Object?> get props => [status, stats, error];
}

/// The numbers of the owner's dashboard.
class OwnerStatsCubit extends Cubit<OwnerStatsState> {
  OwnerStatsCubit(this._useCase) : super(const OwnerStatsState());

  final OwnerUseCase _useCase;

  Future<void> load() async {
    emit(OwnerStatsState(status: LoadStatus.loading, stats: state.stats));
    try {
      final stats = await _useCase.stats();
      if (!isClosed) emit(OwnerStatsState(status: LoadStatus.success, stats: stats));
    } on ApiException catch (e) {
      if (!isClosed) emit(OwnerStatsState(status: LoadStatus.failure, stats: state.stats, error: e.message));
    }
  }
}
