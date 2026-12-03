import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:movie_discovery_app/core/routes/app_routes.dart';
import 'package:movie_discovery_app/core/routes/route_args/movie_details_args.dart';
import 'package:movie_discovery_app/core/utils/app_colors.dart';
import 'package:movie_discovery_app/core/widgets/app_dialog.dart';
import 'package:movie_discovery_app/core/widgets/app_toast.dart';
import 'package:movie_discovery_app/features/auth/presentation/view_models/auth_cubit.dart';
import 'package:movie_discovery_app/features/auth/presentation/view_models/auth_state.dart';
import 'package:movie_discovery_app/features/home/home_tab/presentation/widgets/top_rated_card.dart';
import 'package:movie_discovery_app/features/library/domain/entities/library_item.dart';
import 'package:movie_discovery_app/features/library/presentation/helper/movie_library_mapper.dart';
import 'package:movie_discovery_app/features/library/presentation/view_models/library_cubit.dart';
import 'package:movie_discovery_app/features/library/presentation/view_models/library_state.dart';
import 'package:movie_discovery_app/features/library/presentation/widgets/guest_view.dart';
import 'package:movie_discovery_app/features/movie_details/presentation/widgets/content_tabs.dart';
import 'package:movie_discovery_app/features/profile/presentation/view_models/profile_cubit.dart';

class LibraryTab extends StatefulWidget {
  const LibraryTab({super.key});

  @override
  State<LibraryTab> createState() => _LibraryTabState();
}

class _LibraryTabState extends State<LibraryTab> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<LibraryCubit>().loadItems();
    });
  }

  // Confirm before removing an item
  Future<bool> _confirmRemoveItem(LibraryItem item) async {
    final title = switch (item.category) {
      LibraryCategory.watchlist => 'library.remove_from_watchlist_title'.tr(),
      LibraryCategory.history => 'library.remove_from_history_title'.tr(),
      LibraryCategory.favorites => 'library.remove_from_favorites_title'.tr(),
    };

    final message = switch (item.category) {
      LibraryCategory.watchlist => 'library.remove_from_watchlist_message'.tr(),
      LibraryCategory.history => 'library.remove_from_history_message'.tr(),
      LibraryCategory.favorites => 'library.remove_from_favorites_message'.tr(),
    };

    final icon = switch (item.category) {
      LibraryCategory.watchlist => Icons.bookmark_remove_outlined,
      LibraryCategory.history => Icons.history_rounded,
      LibraryCategory.favorites => Icons.favorite_border_rounded,
    };

    final confirmed = await AppDialog.show(
      context: context,
      title: title,
      message: message,
      icon: icon,
      confirmText: 'common.remove'.tr(),
      cancelText: 'common.cancel'.tr(),
      isDestructive: true,
    );

    return mounted && confirmed == true;
  }

  // Remove item and show toast
  void _removeLibraryItem(LibraryItem item) {
    context.read<LibraryCubit>().removeItem(item);

    if (!mounted) return;

    final message = switch (item.category) {
      LibraryCategory.watchlist => 'movie_details.removed_from_watchlist'.tr(),
      LibraryCategory.history => 'movie_details.removed_from_history'.tr(),
      LibraryCategory.favorites => 'library.removed_from_favorites'.tr(),
    };

    AppToast.error(context, message: message);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, authState) {
        final isGuest =
            (authState is AuthSuccess && authState.user.isGuest) ||
            (authState is AuthLoginSuccess && authState.user.isGuest);

        if (isGuest) {
          return GuestView(
            onLogin: () async {
              await context.read<ProfileCubit>().logout();
            },
          );
        }

        return BlocBuilder<LibraryCubit, LibraryState>(
          builder: (context, state) {
            final isDark = Theme.of(context).brightness == Brightness.dark;

            final cubit = context.read<LibraryCubit>();

            return Column(
              children: [
                SizedBox(height: 12.h),

                ContentTabs(
                  tabKeys: const [
                    'library.watchlist',
                    'library.history',
                    'library.favorites',
                  ],
                  selectedIndex: state.selectedCategory.index,
                  onTabSelected: (index) {
                    cubit.changeCategory(LibraryCategory.values[index]);
                  },
                ),

                SizedBox(height: 12.h),

                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Row(
                    children: [
                      _filterButton(
                        context,
                        state,
                        LibraryMediaFilter.all,
                        'library.all'.tr(),
                      ),
                      SizedBox(width: 8.w),
                      _filterButton(
                        context,
                        state,
                        LibraryMediaFilter.movies,
                        'library.movies'.tr(),
                      ),
                      SizedBox(width: 8.w),
                      _filterButton(
                        context,
                        state,
                        LibraryMediaFilter.tvShows,
                        'library.tv_shows'.tr(),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 14.h),

                _buildLibraryHeader(context, state, isDark),

                SizedBox(height: 8.h),

                Expanded(
                  child: _buildContent(context, state, state.items, isDark),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildLibraryHeader(
    BuildContext context,
    LibraryState state,
    bool isDark,
  ) {
    return Visibility(
      visible: state.items.isNotEmpty,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFFFFB020)),
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.cloud_done_rounded,
                    color: Color(0xFFFF9800),
                    size: 12,
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    'library.local_db'.tr(),
                    style: TextStyle(
                      color: const Color(0xFFFF9800),
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            Row(
              children: [
                Icon(
                  Icons.swipe_left_rounded,
                  size: 12.sp,
                  color: Theme.of(context).disabledColor,
                ),
                SizedBox(width: 4.w),
                Text(
                  'notifications.swipe_to_dismiss'.tr(),
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: Theme.of(context).disabledColor,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _filterButton(
    BuildContext context,
    LibraryState state,
    LibraryMediaFilter filter,
    String title,
  ) {
    final isSelected = state.selectedFilter == filter;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          context.read<LibraryCubit>().changeFilter(filter);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primaryColor
                : (isDark ? const Color(0xFF262A35) : const Color(0xFFE2E8F0)),
            borderRadius: BorderRadius.circular(9999.r),
          ),
          alignment: Alignment.center,
          child: Text(
            title,
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected
                  ? Colors.white
                  : (isDark
                        ? const Color(0xFFCCC3D8)
                        : const Color(0xFF64748B)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    LibraryState state,
    List<LibraryItem> items,
    bool isDark,
  ) {
    if (state.status == LibraryStatus.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.status == LibraryStatus.failure) {
      return Center(
        child: Text(
          'library.load_error'.tr(),
          style: TextStyle(color: isDark ? Colors.white : Colors.black),
        ),
      );
    }

    final categoryCount = _getCategoryItemCount(state);

    // Wait until the selected category IDs are loaded.
    if (categoryCount == 0 && !_isCategoryLoaded(state)) {
      return const Center(child: CircularProgressIndicator());
    }

    if (items.isEmpty) {
      return _buildEmptyState(context, state, isDark, categoryCount > 0);
    }

    return ListView.builder(
      padding: EdgeInsets.only(top: 5.h, bottom: 16.h),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final movie = item.toMovie();

        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 5.h),
          child: Dismissible(
            key: ValueKey('${item.category.name}-${item.mediaType}-${item.id}'),
            direction: DismissDirection.horizontal,
            background: _dismissBackground(
              alignment: AlignmentDirectional.centerStart,
              isDark: isDark,
            ),
            secondaryBackground: _dismissBackground(
              alignment: AlignmentDirectional.centerEnd,
              isDark: isDark,
            ),

            // Ask for confirmation before completing the swipe.
            confirmDismiss: (_) => _confirmRemoveItem(item),

            // Remove only after the user confirms.
            onDismissed: (_) {
              _removeLibraryItem(item);
            },

            child: TopRatedCard(
              movie: movie,
              localPosterPath: item.localPosterPath,
              onTap: () {
                Navigator.pushNamed(
                  context,
                  AppRoutes.movieDetailsRouteName,
                  arguments: MovieDetailsArgs(
                    movieId: movie.id,
                    mediaType: movie.mediaType,
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  int _getCategoryItemCount(LibraryState state) {
    switch (state.selectedCategory) {
      case LibraryCategory.watchlist:
        return state.watchlistIds.length;

      case LibraryCategory.history:
        return state.historyIds.length;

      case LibraryCategory.favorites:
        return state.favoriteIds.length;
    }
  }

  bool _isCategoryLoaded(LibraryState state) {
    switch (state.selectedCategory) {
      case LibraryCategory.watchlist:
        return state.watchlistLoaded;

      case LibraryCategory.history:
        return state.historyLoaded;

      case LibraryCategory.favorites:
        return state.favoritesLoaded;
    }
  }

  Widget _buildEmptyState(
    BuildContext context,
    LibraryState state,
    bool isDark,
    bool isFilterEmpty,
  ) {
    final category = state.selectedCategory.name;

    final titleKey = isFilterEmpty
        ? 'library.empty.$category.${state.selectedFilter.name}.title'
        : 'library.empty.$category.title';

    final messageKey = isFilterEmpty
        ? 'library.empty.$category.${state.selectedFilter.name}.message'
        : 'library.empty.$category.message';

    final icon = isFilterEmpty
        ? state.selectedFilter == LibraryMediaFilter.movies
              ? Icons.movie_outlined
              : Icons.live_tv_outlined
        : state.selectedCategory == LibraryCategory.favorites
        ? Icons.favorite_border_rounded
        : state.selectedCategory == LibraryCategory.watchlist
        ? Icons.bookmark_border_rounded
        : Icons.history_rounded;

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 28.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 58.sp,
              color: AppColors.primaryColor.withValues(alpha: 0.6),
            ),
            SizedBox(height: 12.h),
            Text(
              titleKey.tr(),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
                color: isDark
                    ? AppColors.textDarkColor
                    : AppColors.textLightColor,
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              messageKey.tr(),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.sp,
                color: isDark
                    ? AppColors.secondaryTextDarkColor
                    : AppColors.secondaryTextLightColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dismissBackground({
    required AlignmentGeometry alignment,
    required bool isDark,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      decoration: BoxDecoration(
        color: const Color(0xFFDC2626),
        borderRadius: BorderRadius.circular(20.r),
      ),
      alignment: alignment,
      child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
    );
  }
}
