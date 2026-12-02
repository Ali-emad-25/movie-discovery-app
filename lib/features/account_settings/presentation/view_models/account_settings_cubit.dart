import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie_discovery_app/core/network/api_result.dart';
import 'package:movie_discovery_app/features/account_settings/domain/use_cases/account_settings_use_cases.dart';
import 'package:movie_discovery_app/features/account_settings/presentation/view_models/account_settings_state.dart';

class AccountSettingsCubit extends Cubit<AccountSettingsState> {
  final String userId;
  final ChangeAccountPasswordUseCase changePasswordUseCase;

  AccountSettingsCubit({
    required this.userId,
    required this.changePasswordUseCase,
  }) : super(const AccountSettingsState());

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (state.isBusy) return false;

    emit(
      state.copyWith(
        isChangingPassword: true,
        clearError: true,
        clearSuccess: true,
      ),
    );

    final result = await changePasswordUseCase(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );

    if (isClosed) return false;

    switch (result) {
      case ApiSuccess():
        emit(
          state.copyWith(
            isChangingPassword: false,
            successMessage: 'account_settings.password_changed',
          ),
        );
        return true;

      case ApiError(failure: final failure):
        emit(
          state.copyWith(
            isChangingPassword: false,
            errorMessage: failure.message,
          ),
        );
        return false;
    }
  }
}
