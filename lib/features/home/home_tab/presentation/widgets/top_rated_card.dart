import 'dart:io';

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

class TopRatedCard extends StatelessWidget {
  final Movie movie;
  final VoidCallback? onTap;
  final String? localPosterPath;

  const TopRatedCard({
    super.key,
    required this.movie,
    this.onTap,
    this.localPosterPath,
  });

  Future<void> _toggleFavorite(BuildContext context) async {
    final result = await AuthDialogHelper.showLoginRequiredDialog(context);

    if (!context.mounted) return;

    if (result != null) {
      if (result == true) {
        await context.read<ProfileCubit>().logout();
      }
      return;
    }

    final cubit = context.read<LibraryCubit>();

    if (!cubit.state.favoritesLoaded) {
      await cubit.loadFavorites();
    }

    if (!context.mounted) return;

    if (!cubit.state.favoritesLoaded) {
      AppToast.error(context, message: 'library.favorite_load_error'.tr());
      return;
    }

    final wasFavorite = cubit.state.isFavorite(movie.id, movie.mediaType);

    // Confirm before removing from favorites.
    if (wasFavorite) {
      final confirmed = await AppDialog.show(
        context: context,
        title: 'library.remove_from_favorites_title'.tr(),
        message: 'library.remove_from_favorites_message'.tr(),
        icon: Icons.favorite_border_rounded,
        confirmText: 'common.remove'.tr(),
        cancelText: 'common.cancel'.tr(),
        isDestructive: true,
      );

      if (!context.mounted || confirmed != true) return;
    }

    final success = await cubit.toggleFavorite(movie);

    if (!context.mounted) return;

    if (success) {
      if (wasFavorite) {
        AppToast.error(context, message: 'library.removed_from_favorites'.tr());
      } else {
        AppToast.success(context, message: 'library.added_to_favorites'.tr());
      }
    } else {
      AppToast.error(context, message: 'library.favorite_action_error'.tr());
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final cardColor = isDark ? const Color(0xFF171B26) : Colors.white;

    final borderColor = isDark
        ? const Color(0xFF262A35)
        : const Color(0xFFE2E8F0);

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
      limit: 2,
    );

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(12.r),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: borderColor),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Poster
            Container(
              width: 80.w,
              height: 115.h,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14.r),
                color: isDark
                    ? const Color(0xFF1F2432)
                    : const Color(0xFFE2E8F0),
              ),
              clipBehavior: Clip.antiAlias,
              child: _buildPoster(),
            ),

            SizedBox(width: 14.w),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Title
                  Text(
                    movie.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                      color: textColor,
                    ),
                  ),

                  SizedBox(height: 4.h),

                  // Type • Year • Genre
                  Text(
                    [
                      movie.isTvShow ? 'home.tv_show'.tr() : 'home.movie'.tr(),
                      if (movie.releaseYear.isNotEmpty) movie.releaseYear,
                      if (genre.isNotEmpty) genre,
                    ].join(' • '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5.sp,
                      color: secondaryTextColor,
                    ),
                  ),

                  SizedBox(height: 6.h),

                  // Rating
                  Row(
                    children: [
                      Icon(
                        Icons.star_rounded,
                        color: const Color(0xFFFFC107),
                        size: 14.sp,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        movie.ratingFormatted,
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w700,
                          color: textColor,
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 5.h),

                  // Badge + Favorite
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10.w,
                          vertical: 4.h,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF262A35)
                              : const Color(0xFFE2E8F0),
                          borderRadius: BorderRadius.circular(9999.r),
                        ),
                        child: Text(
                          movie.isTvShow
                              ? 'home.tv_show'.tr()
                              : 'home.movie'.tr(),
                          style: TextStyle(
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? const Color(0xFFCCC3D8)
                                : const Color(0xFF475569),
                          ),
                        ),
                      ),

                      // Favorite button
                      BlocBuilder<LibraryCubit, LibraryState>(
                        buildWhen: (previous, current) =>
                            previous.favoriteIds != current.favoriteIds ||
                            previous.favoritesLoaded != current.favoritesLoaded,
                        builder: (context, state) {
                          final isFavorite = state.isFavorite(
                            movie.id,
                            movie.mediaType,
                          );

                          return GestureDetector(
                            onTap: () => _toggleFavorite(context),
                            child: Container(
                              margin: const EdgeInsets.only(
                                right: 5,
                                bottom: 5,
                              ),
                              width: 40.r,
                              height: 40.r,
                              decoration: BoxDecoration(
                                color: isDark
                                    ? const Color(0xFF262A35)
                                    : const Color(0xFFF1F5F9),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                isFavorite
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                size: 20.sp,
                                color: isFavorite
                                    ? const Color(0xFFFF383C)
                                    : secondaryTextColor,
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPoster() {
    // Local image
    if (localPosterPath != null &&
        localPosterPath!.isNotEmpty &&
        File(localPosterPath!).existsSync()) {
      return Image.file(
        File(localPosterPath!),
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _buildNetworkPoster(),
      );
    }

    // Network fallback
    return _buildNetworkPoster();
  }

  Widget _buildNetworkPoster() {
    if (movie.posterPath != null && movie.posterPath!.isNotEmpty) {
      return Image.network(
        movie.posterUrl,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _placeholder(),
      );
    }

    return _placeholder();
  }

  Widget _placeholder() {
    return Center(
      child: Icon(
        Icons.movie_outlined,
        color: AppColors.primaryColor.withValues(alpha: 0.5),
        size: 24.sp,
      ),
    );
  }
}
