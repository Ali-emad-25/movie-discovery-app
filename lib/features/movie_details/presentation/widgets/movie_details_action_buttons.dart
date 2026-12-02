import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:movie_discovery_app/core/utils/app_colors.dart';
import 'package:movie_discovery_app/core/utils/auth_dialog_helper.dart';
import 'package:movie_discovery_app/core/widgets/app_dialog.dart';
import 'package:movie_discovery_app/core/widgets/app_toast.dart';
import 'package:movie_discovery_app/features/home/home_tab/domain/entities/movie.dart';
import 'package:movie_discovery_app/features/library/presentation/view_models/library_cubit.dart';
import 'package:movie_discovery_app/features/library/presentation/view_models/library_state.dart';
import 'package:movie_discovery_app/features/profile/presentation/view_models/profile_cubit.dart';

class MovieDetailsActionButtons extends StatefulWidget {
  final Movie movie;
  final ValueChanged<bool>? onWatchlistChanged;

  const MovieDetailsActionButtons({
    super.key,
    required this.movie,
    this.onWatchlistChanged,
  });

  @override
  State<MovieDetailsActionButtons> createState() =>
      _MovieDetailsActionButtonsState();
}

class _MovieDetailsActionButtonsState extends State<MovieDetailsActionButtons> {
  bool _isRated = false;

  void _showSuccessToast(String message) {
    AppToast.success(context, message: message);
  }

  void _showRemoveToast(String message) {
    AppToast.show(context, message: message, type: ToastType.error);
  }

  void _showErrorToast(String message) {
    AppToast.error(context, message: message);
  }

  // Toggle Watchlist
  Future<void> _toggleBookmark(BuildContext context) async {
    final result = await AuthDialogHelper.showLoginRequiredDialog(context);

    if (!context.mounted) return;

    if (result != null) {
      if (result == true) {
        await context.read<ProfileCubit>().logout();
      }
      return;
    }

    final cubit = context.read<LibraryCubit>();

    if (!cubit.state.watchlistLoaded) {
      await cubit.loadWatchlist();
    }

    if (!context.mounted) return;

    if (!cubit.state.watchlistLoaded) {
      _showErrorToast('library.favorite_load_error'.tr());
      return;
    }

    final wasInWatchlist = cubit.state.isInWatchlist(
      widget.movie.id,
      widget.movie.mediaType,
    );

    if (wasInWatchlist) {
      final confirmed = await AppDialog.show(
        context: context,
        title: 'library.remove_from_watchlist_title'.tr(),
        message: 'library.remove_from_watchlist_message'.tr(),
        icon: Icons.bookmark_remove_outlined,
        confirmText: 'common.remove'.tr(),
        cancelText: 'common.cancel'.tr(),
        isDestructive: true,
      );

      if (!context.mounted || confirmed != true) return;
    }

    final success = await cubit.toggleWatchlist(widget.movie);

    if (!context.mounted) return;

    if (success) {
      widget.onWatchlistChanged?.call(!wasInWatchlist);

      if (wasInWatchlist) {
        _showRemoveToast('movie_details.removed_from_watchlist'.tr());
      } else {
        _showSuccessToast('movie_details.added_to_watchlist'.tr());
      }
    } else {
      _showErrorToast('library.favorite_action_error'.tr());
    }
  }

  // Toggle History
  Future<void> _toggleWatched(BuildContext context) async {
    final result = await AuthDialogHelper.showLoginRequiredDialog(context);

    if (!context.mounted) return;

    if (result != null) {
      if (result == true) {
        await context.read<ProfileCubit>().logout();
      }
      return;
    }

    final cubit = context.read<LibraryCubit>();

    if (!cubit.state.historyLoaded) {
      await cubit.loadHistory();
    }

    if (!context.mounted) return;

    if (!cubit.state.historyLoaded) {
      _showErrorToast('library.history_load_error'.tr());
      return;
    }

    final wasWatched = cubit.state.isInHistory(
      widget.movie.id,
      widget.movie.mediaType,
    );

    if (wasWatched) {
      final confirmed = await AppDialog.show(
        context: context,
        title: 'library.remove_from_history_title'.tr(),
        message: 'library.remove_from_history_message'.tr(),
        icon: Icons.history_rounded,
        confirmText: 'common.remove'.tr(),
        cancelText: 'common.cancel'.tr(),
        isDestructive: true,
      );

      if (!context.mounted || confirmed != true) return;
    }

    final success = await cubit.toggleHistory(widget.movie);

    if (!context.mounted) return;

    if (success) {
      if (wasWatched) {
        _showRemoveToast('movie_details.removed_from_history'.tr());
      } else {
        _showSuccessToast('movie_details.added_to_history'.tr());
      }
    } else {
      _showErrorToast('library.history_action_error'.tr());
    }
  }

  Future<void> _rateMovie() async {
    final result = await AuthDialogHelper.showLoginRequiredDialog(context);

    if (!mounted) return;

    if (result != null) {
      if (result == true) {
        await context.read<ProfileCubit>().logout();
      }
      return;
    }

    // تأكيد قبل إلغاء التقييم
    if (_isRated) {
      final confirmed = await AppDialog.show(
        context: context,
        title: 'movie_details.remove_rating_title'.tr(),
        message: 'movie_details.remove_rating_message'.tr(),
        icon: Icons.star_outline_rounded,
        confirmText: 'common.remove'.tr(),
        cancelText: 'common.cancel'.tr(),
        isDestructive: true,
      );

      if (!mounted || confirmed != true) return;
    }

    setState(() {
      _isRated = !_isRated;
    });

    if (_isRated) {
      _showSuccessToast('movie_details.rating_added'.tr());
    } else {
      _showRemoveToast('movie_details.rating_removed'.tr());
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final buttonBg = isDark ? const Color(0xFF171B26) : Colors.white;

    final borderColor = isDark
        ? const Color(0xFF2A2F42)
        : const Color(0xFFCBD5E1);

    final textColor = isDark ? Colors.white : AppColors.textLightColor;

    return BlocBuilder<LibraryCubit, LibraryState>(
      builder: (context, state) {
        final isWatchlist = state.isInWatchlist(
          widget.movie.id,
          widget.movie.mediaType,
        );

        final isWatched = state.isInHistory(
          widget.movie.id,
          widget.movie.mediaType,
        );

        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Row(
            children: [
              // Watchlist Button
              Expanded(
                flex: 3,
                child: GestureDetector(
                  onTap: () => _toggleBookmark(context),
                  child: Container(
                    height: 46.h,
                    padding: EdgeInsets.symmetric(horizontal: 10.w),
                    decoration: BoxDecoration(
                      color: AppColors.primaryColor,
                      borderRadius: BorderRadius.circular(9999.r),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryColor.withValues(alpha: 0.35),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          isWatchlist ? Icons.check_rounded : Icons.add_rounded,
                          color: Colors.white,
                          size: 18.sp,
                        ),
                        SizedBox(width: 6.w),
                        Flexible(
                          child: Text(
                            isWatchlist
                                ? 'movie_details.in_watchlist'.tr()
                                : 'movie_details.add_to_watchlist'.tr(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.5.sp,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              SizedBox(width: 8.w),

              // Watched Button
              Expanded(
                flex: 2,
                child: GestureDetector(
                  onTap: () => _toggleWatched(context),
                  child: Container(
                    height: 46.h,
                    padding: EdgeInsets.symmetric(horizontal: 8.w),
                    decoration: BoxDecoration(
                      color: isWatched
                          ? (isDark
                                ? const Color(0xFF1E2230)
                                : const Color(0xFFE2E8F0))
                          : buttonBg,
                      borderRadius: BorderRadius.circular(9999.r),
                      border: Border.all(
                        color: isWatched ? AppColors.primaryColor : borderColor,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.check_rounded,
                          color: isWatched ? AppColors.primaryColor : textColor,
                          size: 17.sp,
                        ),
                        SizedBox(width: 4.w),
                        Flexible(
                          child: Text(
                            'movie_details.watched'.tr(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.5.sp,
                              fontWeight: FontWeight.w600,
                              color: isWatched
                                  ? AppColors.primaryColor
                                  : textColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              SizedBox(width: 8.w),

              // Rate Button
              GestureDetector(
                onTap: _rateMovie,
                child: Container(
                  width: 46.r,
                  height: 46.r,
                  decoration: BoxDecoration(
                    color: buttonBg,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: _isRated ? const Color(0xFFFFC107) : borderColor,
                    ),
                  ),
                  child: Icon(
                    _isRated ? Icons.star_rounded : Icons.star_outline_rounded,
                    color: _isRated ? const Color(0xFFFFC107) : textColor,
                    size: 20.sp,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
