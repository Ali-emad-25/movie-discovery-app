import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:movie_discovery_app/core/di/injection.dart';
import 'package:movie_discovery_app/core/utils/auth_dialog_helper.dart';
import 'package:movie_discovery_app/core/widgets/app_custom_app_bar.dart';
import 'package:movie_discovery_app/core/widgets/app_dialog.dart';
import 'package:movie_discovery_app/core/widgets/app_toast.dart';
import 'package:movie_discovery_app/core/widgets/no_internet_widget.dart';
import 'package:movie_discovery_app/features/library/presentation/view_models/library_cubit.dart';
import 'package:movie_discovery_app/features/library/presentation/view_models/library_state.dart';
import 'package:movie_discovery_app/features/movie_details/domain/entities/movie_details.dart';
import 'package:movie_discovery_app/features/movie_details/presentation/helper/movie_details_mapper.dart';
import 'package:movie_discovery_app/features/movie_details/presentation/view_models/movie_details_cubit.dart';
import 'package:movie_discovery_app/features/movie_details/presentation/view_models/movie_details_state.dart';
import 'package:movie_discovery_app/features/movie_details/presentation/widgets/content_tabs.dart';
import 'package:movie_discovery_app/features/movie_details/presentation/widgets/in_app_trailer_player.dart';
import 'package:movie_discovery_app/features/movie_details/presentation/widgets/movie_cast_section.dart';
import 'package:movie_discovery_app/features/movie_details/presentation/widgets/movie_details_action_buttons.dart';
import 'package:movie_discovery_app/features/movie_details/presentation/widgets/movie_details_bento_grid.dart';
import 'package:movie_discovery_app/features/movie_details/presentation/widgets/movie_details_header_block.dart';
import 'package:movie_discovery_app/features/movie_details/presentation/widgets/movie_details_hero.dart';
import 'package:movie_discovery_app/features/movie_details/presentation/widgets/movie_details_shimmer_loading.dart';
import 'package:movie_discovery_app/features/movie_details/presentation/widgets/movie_similar_section.dart';
import 'package:movie_discovery_app/features/movie_details/presentation/widgets/movie_storyline_card.dart';
import 'package:movie_discovery_app/features/movie_details/presentation/widgets/trailers_section.dart';
import 'package:movie_discovery_app/features/profile/presentation/view_models/profile_cubit.dart';

class MovieDetailsScreen extends StatelessWidget {
  final int movieId;
  final String mediaType;

  const MovieDetailsScreen({
    super.key,
    required this.movieId,
    this.mediaType = 'movie',
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider<MovieDetailsCubit>(
      create: (_) =>
          getIt<MovieDetailsCubit>()..fetchMovieDetails(movieId, mediaType),
      child: _MovieDetailsView(movieId: movieId, mediaType: mediaType),
    );
  }
}

class _MovieDetailsView extends StatefulWidget {
  final int movieId;
  final String mediaType;

  const _MovieDetailsView({required this.movieId, required this.mediaType});

  @override
  State<_MovieDetailsView> createState() => _MovieDetailsViewState();
}

class _MovieDetailsViewState extends State<_MovieDetailsView> {
  int _selectedTabIndex = 0;

  // Toggle Favorite

  Future<void> _toggleFavorite(
    BuildContext context,
    MovieDetails movieDetails,
  ) async {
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

    final movie = movieDetails.toMovie(mediaType: widget.mediaType);

    final wasFavorite = cubit.state.isFavorite(movie.id, movie.mediaType);

    // تأكيد قبل الحذف من المفضلة فقط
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
        AppToast.error(
          context,
          message: 'movie_details.removed_from_favorites'.tr(),
        );
      } else {
        AppToast.success(
          context,
          message: 'movie_details.added_to_favorites'.tr(),
        );
      }
    } else {
      AppToast.error(context, message: 'library.favorite_action_error'.tr());
    }
  }

  // Play Trailer
  void _onPlayTrailer(BuildContext context, MovieDetails movie) {
    if (movie.trailerKey != null && movie.trailerKey!.isNotEmpty) {
      InAppTrailerPlayer.show(
        context: context,
        videoKey: movie.trailerKey!,
        title: '${movie.title} - Official Trailer',
      );
    } else {
      AppToast.error(context, message: 'movie_details.no_trailers'.tr());
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bgColor = isDark ? const Color(0xFF0F131D) : const Color(0xFFF8FAFC);

    return BlocBuilder<MovieDetailsCubit, MovieDetailsState>(
      builder: (context, state) {
        if (state is MovieDetailsLoading) {
          return Scaffold(
            backgroundColor: bgColor,
            body: const MovieDetailsShimmerLoading(),
          );
        }

        if (state is MovieDetailsError) {
          return Scaffold(
            backgroundColor: bgColor,
            appBar: AppCustomAppBar(
              title: 'movie_details.title'.tr(),
              icon: Icons.movie,
            ),
            body: NoInternetWidget(
              onRetry: () async {
                await context.read<MovieDetailsCubit>().fetchMovieDetails(
                  widget.movieId,
                  widget.mediaType,
                );
              },
            ),
          );
        }

        if (state is MovieDetailsLoaded) {
          final movie = state.movieDetails;

          return Scaffold(
            backgroundColor: bgColor,
            appBar: AppCustomAppBar(
              title: 'movie_details.title'.tr(),
              icon: Icons.movie,
            ),
            body: ListView(
              padding: EdgeInsets.only(bottom: 32.h),
              children: [
                // 1. Hero Section
                BlocBuilder<LibraryCubit, LibraryState>(
                  builder: (context, libraryState) {
                    final isFavorite = libraryState.isFavorite(
                      movie.id,
                      widget.mediaType,
                    );

                    return MovieDetailsHero(
                      movie: movie,
                      isFavorite: isFavorite,
                      onToggleFavorite: () {
                        _toggleFavorite(context, movie);
                      },
                      onPlayTrailer: () {
                        _onPlayTrailer(context, movie);
                      },
                    );
                  },
                ),

                SizedBox(height: 16.h),

                // 2. Title & Rating
                MovieDetailsHeaderBlock(movie: movie),

                SizedBox(height: 16.h),

                // 3. Action Buttons
                MovieDetailsActionButtons(
                  movie: movie.toMovie(mediaType: widget.mediaType),
                ),

                SizedBox(height: 18.h),

                // 4. Tabs
                ContentTabs(
                  tabKeys: [
                    'movie_details.tabs.overview',
                    'movie_details.tabs.cast',
                    'movie_details.tabs.trailers',
                    'movie_details.tabs.similar',
                  ],
                  selectedIndex: _selectedTabIndex,
                  onTabSelected: (index) {
                    setState(() {
                      _selectedTabIndex = index;
                    });
                  },
                ),

                SizedBox(height: 20.h),

                // 5. Tab Content
                if (_selectedTabIndex == 0) ...[
                  MovieStorylineCard(overview: movie.overview),
                  SizedBox(height: 20.h),
                  MovieCastSection(cast: movie.cast),
                  SizedBox(height: 20.h),
                  TrailersSection(movie: movie),
                  SizedBox(height: 20.h),
                  MovieDetailsBentoGrid(movie: movie),
                ] else if (_selectedTabIndex == 1) ...[
                  MovieCastSection(cast: movie.cast),
                ] else if (_selectedTabIndex == 2) ...[
                  TrailersSection(movie: movie),
                ] else if (_selectedTabIndex == 3) ...[
                  MovieSimilarSection(
                    movies: movie.similarMovies,
                    onMovieTap: (similar) {
                      Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => MovieDetailsScreen(
                            movieId: similar.id,
                            mediaType: similar.mediaType,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ],
            ),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }
}
