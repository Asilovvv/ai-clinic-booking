import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:ai_clinic/auth/domain/auth_use_case.dart';

/// Whether the server offers demo accounts. The sign-in screen shows its two
/// one-tap buttons only then.
class DemoCubit extends Cubit<bool> {
  DemoCubit(this._useCase) : super(false);

  final AuthUseCase _useCase;

  /// Asks the server. The screen calls it again when the server address
  /// changes: another server may or may not have demo accounts.
  Future<void> check() async {
    final demo = await _useCase.demoAvailable();
    if (!isClosed) emit(demo);
  }
}
