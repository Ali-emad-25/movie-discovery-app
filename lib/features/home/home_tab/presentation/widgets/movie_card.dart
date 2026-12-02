import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:movie_discovery_app/core/utils/app_colors.dart';
import 'package:movie_discovery_app/core/utils/auth_dialog_helper.dart';
import 'package:movie_discovery_app/core/utils/genre_helper.dart';
import 'package:movie_discovery_app/core/widgets/app_dialog.dart';
import 'package:movie_discovery_app/core/widgets/app_toast.dart';
import 'package:movie_discovery_app/features/home/home_tab/domain/entities/movie.dart';
import 'package:movie_discovery_app/features/library/presentation/view_models/library_cubit.dart';
import 'package:movie_discovery_app/features/library/presentation/view_models/library_state.dart';
import 'package:movie_discovery_app/features/profile/presentation/view_models/profile_cubit.dart';

class MovieCard extends StatelessWidget {
  final Movie movie;
  final VoidCallback? onTap;

  const MovieCard({super.key, required this.movie, this.onTap});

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
      AppToast.error(context, message: 'library.favorite_load_error'.tr());
      return;
    }

    final wasInWatchlist = cubit.state.isInWatchlist(movie.id, movie.mediaType);

    // Ask for confirmation before removing.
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

    final success = await cubit.toggleWatchlist(movie);

    if (!context.mounted) return;

    if (success) {
      if (wasInWatchlist) {
        AppToast.error(context, message: 'home.removed_from_watchlist'.tr());
      } else {
        AppToast.success(context, message: 'home.added_to_watchlist'.tr());
      }
    } else {
      AppToast.error(context, message: 'library.favorite_action_error'.tr());
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final textColor = isDark
        ? AppColors.textDarkColor
        : AppColors.textLightColor;

    final secondaryTextColor = isDark
        ? AppColors.secondaryTextDarkColor
        : AppColors.secondaryTextLightColor;

    final lang = context.locale.languageCode;

    final genre = GenreHelper.getGenreNames(
      movie.genreIds,
      languageCode: lang,
      limit: 1,
    );

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 128.w,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 168.h,
              width: 128.w,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14.r),
                color: isDark
                    ? const Color(0xFF171B26)
                    : const Color(0xFFE2E8F0),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.08),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (movie.posterPath != null && movie.posterPath!.isNotEmpty)
                    Image.network(
                      movie.posterUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => _placeholder(),
                    )
                  else
                    _placeholder(),

                  // Rating Badge
                  Positioned(
                    top: 8.h,
                    left: 8.w,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 6.w,
                        vertical: 3.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.75),
                        borderRadius: BorderRadius.circular(9999.r),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.star_rounded,
                            color: const Color(0xFFFFC107),
                            size: 13.sp,
                          ),
                          SizedBox(width: 3.w),
                          Text(
                            movie.ratingFormatted,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10.5.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Bookmark Button
                  Positioned(
                    bottom: 8.h,
                    right: 8.w,
                    child: BlocBuilder<LibraryCubit, LibraryState>(
                      buildWhen: (previous, current) =>
                          previous.watchlistIds != current.watchlistIds ||
                          previous.watchlistLoaded != current.watchlistLoaded,
                      builder: (context, state) {
                        final isBookmarked = state.isInWatchlist(
                          movie.id,
                          movie.mediaType,
                        );

                        return GestureDetector(
                          onTap: () => _toggleBookmark(context),
                          child: Container(
                            width: 35.r,
                            height: 35.r,
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.7),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.2),
                              ),
                            ),
                            child: Icon(
                              isBookmarked
                                  ? Icons.bookmark_rounded
                                  : Icons.bookmark_border_rounded,
                              size: 18.sp,
                              color: isBookmarked
                                  ? AppColors.primaryColor
                                  : Colors.white,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 8.h),

            // Title
            Text(
              movie.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: textColor,
                fontSize: 13.5.sp,
                fontWeight: FontWeight.w700,
              ),
            ),

            SizedBox(height: 2.h),

            // Type • Genre • Year
            Text(
              [
                movie.isTvShow ? 'home.tv_show'.tr() : 'home.movie'.tr(),
                if (genre.isNotEmpty) genre,
                if (movie.releaseYear.isNotEmpty) movie.releaseYear,
              ].join(' • '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: secondaryTextColor,
                fontSize: 11.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      color: const Color(0xFF1E2330),
      child: Center(
        child: Icon(
          Icons.movie_outlined,
          color: AppColors.primaryColor.withValues(alpha: 0.6),
          size: 32.sp,
        ),
      ),
    );
  }
}
