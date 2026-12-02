import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:movie_discovery_app/core/utils/app_colors.dart';
import 'package:movie_discovery_app/features/cast_details/domain/entities/cast_details.dart';
import 'package:movie_discovery_app/features/home/home_tab/domain/entities/movie.dart';
import 'package:movie_discovery_app/features/home/home_tab/presentation/widgets/movie_card.dart';

class CastCreditsGrid extends StatelessWidget {
  final List<CastCredit> credits;
  final String mediaType;
  final ValueChanged<CastCredit> onMovieTap;

  const CastCreditsGrid({
    super.key,
    required this.credits,
    required this.mediaType,
    required this.onMovieTap,
  });

  @override
  Widget build(BuildContext context) {
    if (credits.isEmpty) {
      return _emptyState(context);
    }

    return GridView.builder(
      padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 16.h),
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: credits.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 8.w,
        mainAxisSpacing: 12.h,
        mainAxisExtent: 220.h,
      ),
      itemBuilder: (_, index) {
        final credit = credits[index];

        final movie = Movie(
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

        return Center(
          child: MovieCard(movie: movie, onTap: () => onMovieTap(credit)),
        );
      },
    );
  }

  Widget _emptyState(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final secondaryColor = isDark
        ? AppColors.secondaryTextDarkColor
        : AppColors.secondaryTextLightColor;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(
          height: 280.h,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 76.r,
                  height: 76.r,
                  decoration: BoxDecoration(
                    color: secondaryColor.withValues(alpha: 0.08),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.video_library_outlined,
                    size: 34.sp,
                    color: secondaryColor.withValues(alpha: 0.7),
                  ),
                ),
                SizedBox(height: 16.h),
                Text(
                  'cast_details.no_credits'.tr(),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
