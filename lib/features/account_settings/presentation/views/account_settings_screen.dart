import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_auth/firebase_auth.dart' hide User;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:movie_discovery_app/core/di/injection.dart';
import 'package:movie_discovery_app/core/routes/app_routes.dart';
import 'package:movie_discovery_app/core/services/local_image_service.dart';
import 'package:movie_discovery_app/core/utils/app_colors.dart';
import 'package:movie_discovery_app/core/widgets/app_custom_app_bar.dart';
import 'package:movie_discovery_app/core/widgets/app_toast.dart';
import 'package:movie_discovery_app/features/account_settings/presentation/view_models/account_settings_cubit.dart';
import 'package:movie_discovery_app/features/account_settings/presentation/view_models/account_settings_state.dart';
import 'package:movie_discovery_app/features/account_settings/presentation/widgets/account_action_row.dart';
import 'package:movie_discovery_app/features/account_settings/presentation/widgets/account_profile_widgets.dart';
import 'package:movie_discovery_app/features/account_settings/presentation/widgets/change_password_sheet.dart';
import 'package:movie_discovery_app/features/auth/domain/entities/user.dart';
import 'package:movie_discovery_app/features/auth/presentation/view_models/auth_cubit.dart';
import 'package:movie_discovery_app/features/auth/presentation/view_models/forgot_password_cubit.dart';
import 'package:movie_discovery_app/features/profile/presentation/view_models/profile_cubit.dart';
import 'package:movie_discovery_app/features/profile/presentation/view_models/profile_state.dart';

class AccountSettingsScreen extends StatelessWidget {
  const AccountSettingsScreen({super.key});

  User? _getCurrentUser(ProfileState state) {
    return switch (state) {
      ProfileSuccess(user: final user) => user,
      ProfileFailure(user: final user) => user,
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final profileState = context.read<ProfileCubit>().state;
    final user = _getCurrentUser(profileState);

    return BlocProvider(
      create: (_) => getIt<AccountSettingsCubit>(param1: user?.id ?? 'guest'),
      child: const _AccountSettingsView(),
    );
  }
}

class _AccountSettingsView extends StatefulWidget {
  const _AccountSettingsView();

  @override
  State<_AccountSettingsView> createState() => _AccountSettingsViewState();
}

class _AccountSettingsViewState extends State<_AccountSettingsView> {
  final TextEditingController _nameController = TextEditingController();

  bool _isEditingName = false;
  bool _isSavingName = false;
  bool _isSavingPhoto = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _beginNameEdit(String displayName) {
    _nameController.text = displayName;
    setState(() => _isEditingName = true);
  }

  Future<void> _saveDisplayName() async {
    final name = _nameController.text.trim();

    if (name.isEmpty) {
      AppToast.error(context, message: 'account_settings.name_required'.tr());
      return;
    }

    if (name.length < 2) {
      AppToast.error(context, message: 'account_settings.name_too_short'.tr());
      return;
    }

    if (_isSavingName) return;

    final profileCubit = context.read<ProfileCubit>();
    final profileState = profileCubit.state;

    final currentUser = profileState is ProfileSuccess
        ? profileState.user
        : profileState is ProfileFailure
        ? profileState.user
        : null;

    // Same name: do nothing.
    if (name == (currentUser?.displayName ?? '').trim()) {
      setState(() => _isEditingName = false);
      return;
    }

    setState(() => _isSavingName = true);

    try {
      final failure = await profileCubit.updateDisplayName(displayName: name);

      if (!mounted) return;

      if (failure == null) {
        setState(() => _isEditingName = false);

        AppToast.success(
          context,
          message: 'account_settings.profile_updated'.tr(),
        );
      } else {
        AppToast.error(context, message: failure.message.tr());
      }
    } catch (error, stackTrace) {
      debugPrint('Display name update failed: $error\n$stackTrace');

      if (mounted) {
        AppToast.error(context, message: 'errors.unknown_error'.tr());
      }
    } finally {
      if (mounted) {
        setState(() => _isSavingName = false);
      }
    }
  }

  Future<void> _pickProfilePhoto() async {
    if (_isSavingPhoto) return;

    final profileCubit = context.read<ProfileCubit>();
    final profileState = profileCubit.state;

    final user = switch (profileState) {
      ProfileSuccess(user: final user) => user,
      ProfileFailure(user: final user) => user,
      _ => null,
    };

    if (user == null || user.isGuest) return;

    String? newPhotoPath;

    try {
      final pickedPhoto = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1200,
        maxHeight: 1200,
      );

      if (pickedPhoto == null || !mounted) return;

      setState(() => _isSavingPhoto = true);

      newPhotoPath = await LocalImageService.savePickedProfileImage(
        sourcePath: pickedPhoto.path,
        userId: user.id,
      );

      if (newPhotoPath == null) {
        if (mounted) {
          AppToast.error(context, message: 'errors.unknown_error'.tr());
        }
        return;
      }

      if (!mounted) {
        await LocalImageService.deleteImage(newPhotoPath);
        return;
      }

      // Keep the previous image until the new image is saved successfully.
      final oldPhotoPath = user.localPhotoPath;

      final saved = await profileCubit.updateProfilePhoto(
        localPhotoPath: newPhotoPath,
      );

      if (!saved) {
        await LocalImageService.deleteImage(newPhotoPath);
        newPhotoPath = null;
        return;
      }

      // The new path is now saved in SQLite and ProfileCubit state.
      newPhotoPath = null;

      if (!mounted) return;

      // Delete the old image only after the new image is successfully saved.
      if (oldPhotoPath != null &&
          oldPhotoPath.isNotEmpty &&
          oldPhotoPath != user.localPhotoPath) {
        await LocalImageService.deleteImage(oldPhotoPath);
      }

      if (mounted) {
        AppToast.success(
          context,
          message: 'account_settings.profile_updated'.tr(),
        );
      }
    } catch (error, stackTrace) {
      debugPrint('Profile photo update failed: $error\n$stackTrace');

      if (newPhotoPath != null) {
        await LocalImageService.deleteImage(newPhotoPath);
      }

      if (mounted) {
        AppToast.error(context, message: 'errors.unknown_error'.tr());
      }
    } finally {
      if (mounted) {
        setState(() => _isSavingPhoto = false);
      }
    }
  }

  Future<void> _openChangePassword() async {
    final firebaseUser = FirebaseAuth.instance.currentUser;

    final hasPasswordProvider =
        firebaseUser?.providerData.any(
          (info) => info.providerId == 'password',
        ) ??
        false;

    if (!hasPasswordProvider) {
      Navigator.pushNamed(
        context,
        AppRoutes.forgotPasswordScreenRouteName,
        arguments: firebaseUser?.email,
      );
      return;
    }

    final cubit = context.read<AccountSettingsCubit>();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => MultiBlocProvider(
        providers: [
          BlocProvider.value(value: cubit),
          BlocProvider(create: (_) => getIt<ForgotPasswordCubit>()),
        ],
        child: const ChangePasswordSheet(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final surface = isDark
        ? AppColors.cardSurfaceDarkColor
        : AppColors.cardLightColor;

    final border = isDark
        ? AppColors.borderDarkColor
        : AppColors.borderLightColor;

    return BlocConsumer<AccountSettingsCubit, AccountSettingsState>(
      listenWhen: (previous, current) =>
          previous.errorMessage != current.errorMessage ||
          previous.successMessage != current.successMessage ||
          previous.isDeleted != current.isDeleted,
      listener: (context, state) {
        if (state.errorMessage != null) {
          AppToast.error(context, message: state.errorMessage!.tr());
        }

        if (state.successMessage != null) {
          AppToast.success(context, message: state.successMessage!.tr());
        }

        if (state.isDeleted) {
          context.read<AuthCubit>().restoreSession();

          Navigator.of(context).pushNamedAndRemoveUntil(
            AppRoutes.loginScreenRouteName,
            (_) => false,
          );
        }
      },
      builder: (context, settingsState) {
        return BlocBuilder<ProfileCubit, ProfileState>(
          builder: (context, profileState) {
            final user = switch (profileState) {
              ProfileSuccess(user: final user) => user,
              ProfileFailure(user: final user) => user,
              _ => null,
            };

            final displayName = user?.displayName?.trim().isNotEmpty == true
                ? user!.displayName!.trim()
                : 'profile.user'.tr();

            return Scaffold(
              backgroundColor: isDark
                  ? AppColors.bgDarkColor
                  : AppColors.bgLightColor,
              appBar: AppCustomAppBar(
                title: 'account_settings.title'.tr(),
                icon: Icons.manage_accounts_outlined,
              ),
              body: SafeArea(
                top: false,
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.fromLTRB(14.w, 24.h, 14.w, 18.h),
                        decoration: BoxDecoration(
                          color: surface,
                          borderRadius: BorderRadius.circular(25.r),
                          border: Border.all(color: border),
                        ),
                        child: Column(
                          children: [
                            AccountProfileAvatar(
                              name: displayName,
                              photoUrl: user?.photoUrl,
                              localPhotoPath: user?.localPhotoPath,
                              onEdit: _isSavingPhoto ? null : _pickProfilePhoto,
                            ),
                            SizedBox(height: 24.h),
                            AccountNameField(
                              value: displayName,
                              isEditing: _isEditingName,
                              controller: _nameController,
                            ),
                            SizedBox(height: 17.h),
                            Row(
                              children: [
                                Expanded(
                                  child: SizedBox(
                                    height: 48.h,
                                    child: FilledButton(
                                      onPressed:
                                          settingsState.isBusy ||
                                              _isSavingName ||
                                              _isSavingPhoto
                                          ? null
                                          : _isEditingName
                                          ? _saveDisplayName
                                          : () => _beginNameEdit(displayName),
                                      style: FilledButton.styleFrom(
                                        backgroundColor: AppColors.primaryColor,
                                        foregroundColor: Colors.white,
                                        shape: const StadiumBorder(),
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 8.w,
                                        ),
                                      ),
                                      child: _isSavingName
                                          ? SizedBox(
                                              width: 18.r,
                                              height: 18.r,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color:
                                                    theme.colorScheme.onPrimary,
                                              ),
                                            )
                                          : Text(
                                              (_isEditingName
                                                      ? 'account_settings.save_profile'
                                                      : 'account_settings.edit_profile')
                                                  .tr(),
                                              style: TextStyle(fontSize: 14.sp),
                                            ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 14.h),
                      Padding(
                        padding: EdgeInsetsDirectional.only(
                          start: 2.w,
                          bottom: 7.h,
                        ),
                        child: Text(
                          'account_settings.account_section'.tr(),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: isDark
                                ? AppColors.secondaryTextDarkColor
                                : AppColors.secondaryTextLightColor,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: surface,
                          borderRadius: BorderRadius.circular(23.r),
                          border: Border.all(color: border),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: AccountActionRow(
                          title: 'account_settings.change_password'.tr(),
                          icon: Icons.lock_reset_rounded,
                          isDark: isDark,
                          onTap: settingsState.isBusy
                              ? null
                              : _openChangePassword,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
