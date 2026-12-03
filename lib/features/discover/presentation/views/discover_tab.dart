import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:movie_discovery_app/core/di/injection.dart';
import 'package:movie_discovery_app/core/routes/app_routes.dart';
import 'package:movie_discovery_app/core/routes/route_args/movie_details_args.dart';
import 'package:movie_discovery_app/core/utils/app_colors.dart';
import 'package:movie_discovery_app/core/widgets/no_internet_widget.dart';
import 'package:movie_discovery_app/features/cast_details/presentation/views/cast_details_screen.dart';
import 'package:movie_discovery_app/features/discover/presentation/view_models/discover_cubit.dart';
import 'package:movie_discovery_app/features/discover/presentation/view_models/discover_state.dart';
import 'package:movie_discovery_app/features/home/home_tab/domain/entities/movie.dart';
import 'package:movie_discovery_app/features/home/home_tab/presentation/widgets/filter_tabs.dart';
import 'package:movie_discovery_app/features/home/home_tab/presentation/widgets/movie_card.dart';
import 'package:movie_discovery_app/features/home/home_tab/presentation/widgets/person_card.dart';
import 'package:movie_discovery_app/features/movie_details/presentation/widgets/content_tabs.dart';

class DiscoverTab extends StatelessWidget {
  const DiscoverTab({super.key});

  @override
  Widget build(BuildContext context) {
    try {
      context.read<DiscoverCubit>();
      return const _DiscoverView();
    } catch (_) {
      return BlocProvider(
        create: (_) => getIt<DiscoverCubit>()..fetchDiscoverData(),
        child: const _DiscoverView(),
      );
    }
  }
}

class _DiscoverView extends StatelessWidget {
  const _DiscoverView();

  void _showMovieDetails(BuildContext context, Movie movie) {
    Navigator.pushNamed(
      context,
      AppRoutes.movieDetailsRouteName,
      arguments: MovieDetailsArgs(
        movieId: movie.id,
        mediaType: movie.mediaType,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<DiscoverCubit, DiscoverState>(
          builder: (context, state) {
            if (state is DiscoverError) {
              return NoInternetWidget(
                onRetry: () async {
                  await context.read<DiscoverCubit>().refresh();
                },
              );
            }

            final type = switch (state) {
              DiscoverLoaded(:final type) => type,
              DiscoverLoading(:final type) => type,
              _ => DiscoverType.movies,
            };

            final filter = switch (state) {
              DiscoverLoaded(:final filter) => filter,
              DiscoverLoading(:final filter) => filter,
              _ => DiscoverFilter.all,
            };

            return Scaffold(
              body: SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 10.h),

                    _buildTypeTabs(context, type),

                    SizedBox(height: 10.h),

                    _buildFilters(context, type, filter),

                    SizedBox(height: 15.h),

                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        child: switch (state) {
                          DiscoverLoaded() => RefreshIndicator(
                            color: AppColors.primaryColor,
                            onRefresh: () =>
                                context.read<DiscoverCubit>().refresh(),
                            child: _buildResults(context, state),
                          ),
                          _ => const Center(child: CircularProgressIndicator()),
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // Type Tabs
  Widget _buildTypeTabs(BuildContext context, DiscoverType type) {
    return ContentTabs(
      tabKeys: const [
        'discover.tabs.movies',
        'discover.tabs.tv_shows',
        'discover.tabs.people',
      ],
      selectedIndex: DiscoverType.values.indexOf(type),
      onTabSelected: (index) {
        context.read<DiscoverCubit>().selectType(DiscoverType.values[index]);
      },
    );
  }

  // Filters
  Widget _buildFilters(
    BuildContext context,
    DiscoverType type,
    DiscoverFilter selectedFilter,
  ) {
    final filters = switch (type) {
      DiscoverType.movies || DiscoverType.tvShows => [
        DiscoverFilter.all,
        DiscoverFilter.trending,
        DiscoverFilter.topRated,
        DiscoverFilter.popular,
        DiscoverFilter.nowPlaying,
        DiscoverFilter.upcoming,
      ],
      DiscoverType.people => [
        DiscoverFilter.all,
        DiscoverFilter.trending,
        DiscoverFilter.popular,
      ],
    };

    return FilterTabs(
      tabKeys: filters.map(_filterName).toList(),
      selectedIndex: filters.indexOf(selectedFilter),
      onSelectTab: (index) {
        context.read<DiscoverCubit>().selectFilter(filters[index]);
      },
    );
  }

  // Results
  Widget _buildResults(BuildContext context, DiscoverLoaded state) {
    // People Results
    if (state.type == DiscoverType.people) {
      if (state.people.isEmpty) {
        return ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(
              height: 300.h,
              child: const Center(child: Text('No people found')),
            ),
          ],
        );
      }

      return NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification.metrics.extentAfter < 400) {
            context.read<DiscoverCubit>().loadMore();
          }
          return false;
        },
        child: GridView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.only(bottom: 20.h),
          itemCount: state.people.length + (state.isLoadingMore ? 1 : 0),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 0.75,
          ),
          itemBuilder: (context, index) {
            if (index >= state.people.length) {
              return const Center(child: CircularProgressIndicator());
            }

            final person = state.people[index];

            return PersonCard(
              person: person,
              width: double.infinity,
              imageSize: 100.r,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CastDetailsScreen(personId: person.id),
                  ),
                );
              },
            );
          },
        ),
      );
    }

    // Movies and TV Shows Results
    if (state.movies.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: 300.h,
            child: const Center(child: Text('No results found')),
          ),
        ],
      );
    }

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.metrics.extentAfter < 400) {
          context.read<DiscoverCubit>().loadMore();
        }
        return false;
      },
      child: GridView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.only(bottom: 20.h),
        itemCount: state.movies.length + (state.isLoadingMore ? 1 : 0),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 10,
          mainAxisSpacing: 15,
          childAspectRatio: 0.50,
        ),
        itemBuilder: (context, index) {
          if (index >= state.movies.length) {
            return const Center(child: CircularProgressIndicator());
          }

          final movie = state.movies[index];

          return GestureDetector(
            onTap: () => _showMovieDetails(context, movie),
            child: MovieCard(movie: movie),
          );
        },
      ),
    );
  }

  String _filterName(DiscoverFilter filter) {
    return switch (filter) {
      DiscoverFilter.all => 'home.tabs.all',
      DiscoverFilter.trending => 'home.tabs.trending',
      DiscoverFilter.topRated => 'home.tabs.top_rated',
      DiscoverFilter.popular => 'home.tabs.popular',
      DiscoverFilter.nowPlaying => 'home.tabs.now_playing',
      DiscoverFilter.upcoming => 'home.tabs.upcoming',
    };
  }
}
