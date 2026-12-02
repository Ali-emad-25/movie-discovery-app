class AccountSettingsState {
  final bool isChangingPassword;
  final bool isDeletingAccount;
  final bool isDeleted;
  final String? errorMessage;
  final String? successMessage;

  const AccountSettingsState({
    this.isChangingPassword = false,
    this.isDeletingAccount = false,
    this.isDeleted = false,
    this.errorMessage,
    this.successMessage,
  });

  bool get isBusy => isChangingPassword || isDeletingAccount;

  AccountSettingsState copyWith({
    bool? isChangingPassword,
    bool? isDeletingAccount,
    bool? isDeleted,
    String? errorMessage,
    bool clearError = false,
    String? successMessage,
    bool clearSuccess = false,
  }) {
    return AccountSettingsState(
      isChangingPassword: isChangingPassword ?? this.isChangingPassword,
      isDeletingAccount: isDeletingAccount ?? this.isDeletingAccount,
      isDeleted: isDeleted ?? this.isDeleted,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      successMessage: clearSuccess
          ? null
          : successMessage ?? this.successMessage,
    );
  }
}
