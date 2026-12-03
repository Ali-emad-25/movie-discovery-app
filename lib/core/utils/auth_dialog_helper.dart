import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie_discovery_app/core/widgets/app_dialog.dart';
import 'package:movie_discovery_app/features/auth/presentation/view_models/auth_cubit.dart';
import 'package:movie_discovery_app/features/auth/presentation/view_models/auth_state.dart';

class AuthDialogHelper {
  static Future<bool?> showLoginRequiredDialog(BuildContext context) async {
    final authState = context.read<AuthCubit>().state;

    final isGuest = switch (authState) {
      AuthSuccess(:final user) => user.isGuest,
      AuthLoginSuccess(:final user) => user.isGuest,
      _ => false,
    };

    if (!isGuest) return null;

    final result = await AppDialog.show(
      context: context,
      title: 'profile.login_required'.tr(),
      message: 'profile.login_required_message'.tr(),
      icon: Icons.lock_outline_rounded,
      confirmText: 'common.login'.tr(),
      cancelText: 'common.cancel'.tr(),
    );

    return result == true;
  }
}
