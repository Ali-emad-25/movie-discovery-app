import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:movie_discovery_app/core/utils/app_colors.dart';

enum ToastType { success, error }

class AppToast {
  static Future<bool?> show(
    BuildContext context, {
    required String message,
    ToastType type = ToastType.success,
    Duration duration = const Duration(seconds: 3),
  }) {
    final isSuccess = type == ToastType.success;

    return Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.TOP,
      timeInSecForIosWeb: duration.inSeconds,
      backgroundColor: isSuccess
          ? AppColors.primaryColor
          : AppColors.errorLightColor,
      textColor: Colors.white,
      fontSize: 14,
    );
  }

  static Future<bool?> success(
    BuildContext context, {
    required String message,
  }) {
    return show(context, message: message);
  }

  static Future<bool?> error(BuildContext context, {required String message}) {
    return show(context, message: message, type: ToastType.error);
  }
}
