import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:movie_discovery_app/core/di/injection.dart';
import 'package:movie_discovery_app/core/routes/app_routes.dart';
import 'package:movie_discovery_app/core/routes/route_args/movie_details_args.dart';
import 'package:movie_discovery_app/core/utils/app_colors.dart';
import 'package:movie_discovery_app/core/widgets/app_custom_app_bar.dart';
import 'package:movie_discovery_app/core/widgets/no_internet_widget.dart';
import 'package:movie_discovery_app/features/cast_details/domain/entities/cast_details.dart';
import 'package:movie_discovery_app/features/cast_details/presentation/view_models/cast_details_cubit.dart';
import 'package:movie_discovery_app/features/cast_details/presentation/view_models/cast_details_state.dart';
import 'package:movie_discovery_app/features/cast_details/presentation/widgets/cast_credits_grid.dart';
import 'package:movie_discovery_app/features/cast_details/presentation/widgets/cast_header.dart';
import 'package:movie_discovery_app/features/cast_details/presentation/widgets/cast_overview.dart';
import 'package:movie_discovery_app/features/home/home_tab/domain/entities/movie.dart';

class CastDetailsScreen extends StatelessWidget {
  final int personId;

  const CastDetailsScreen({super.key, required this.personId});

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';

    return BlocProvider(
      create: (_) => getIt<CastDetailsCubit>(
        param1: personId,
        param2: isArabic ? 'ar-EG' : 'en-US',
      ),
      child: _CastDetailsBody(isArabic: isArabic),
    );
  }
}

class _CastDetailsBody extends StatefulWidget {
  final bool isArabic;

  const _CastDetailsBody({required this.isArabic});

  @override
  State<_CastDetailsBody> createState() => _CastDetailsBodyState();
}

class _CastDetailsBodyState extends State<_CastDetailsBody> {
  int _selectedTab = 0;

  Movie _toMovie(CastCredit credit, {required String mediaType}) {
    return Movie(
      id: credit.id,
      title: credit.title,
      overview: '',
      posterPath: credit.posterPath,
      backdropPath: null,
      voteAverage: credit.rating,
      releaseDate: credit.releaseDate ?? '',
      genreIds: const [],
      mediaType: mediaType,
    );
  }

  void _openMovieDetails(Movie movie) {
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bgColor = isDark ? const Color(0xFF0F131D) : const Color(0xFFF8FAFC);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppCustomAppBar(
        title: 'cast_details.title'.tr(),
        icon: Icons.person,
      ),
      body: BlocBuilder<CastDetailsCubit, CastDetailsState>(
        builder: (context, state) {
          if (state.isLoading && state.details == null) {
            return Center(
              child: CircularProgressIndicator(color: AppColors.primaryColor),
            );
          }

          if (state.errorMessage != null) {
            return NoInternetWidget(
              onRetry: () async {
                await context.read<CastDetailsCubit>().loadDetails();
              },
            );
          }

          final details = state.details;

          if (details == null) {
            return const SizedBox.shrink();
          }

          return Column(
            children: [
              CastHeader(
                details: details,
                selectedTab: _selectedTab,
                onTabChanged: (index) {
                  setState(() => _selectedTab = index);
                },
              ),
              Expanded(
                child: RefreshIndicator(
                  color: AppColors.primaryColor,
                  onRefresh: context.read<CastDetailsCubit>().loadDetails,
                  child: _selectedTab == 0
                      ? SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: EdgeInsets.only(
                            left: 16.w,
                            right: 16.w,
                            bottom: 10.h,
                          ),
                          child: CastOverview(details: details),
                        )
                      : CastCreditsGrid(
                          key: ValueKey(_selectedTab),
                          credits: _selectedTab == 1
                              ? details.movieCredits
                              : details.tvCredits,
                          mediaType: _selectedTab == 1 ? 'movie' : 'tv',
                          onMovieTap: (credit) {
                            _openMovieDetails(
                              _toMovie(
                                credit,
                                mediaType: _selectedTab == 1 ? 'movie' : 'tv',
                              ),
                            );
                          },
                        ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
