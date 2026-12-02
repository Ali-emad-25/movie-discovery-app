import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:movie_discovery_app/core/routes/app_routes.dart';
import 'package:movie_discovery_app/core/routes/route_args/movie_details_args.dart';
import 'package:movie_discovery_app/core/utils/app_colors.dart';
import 'package:movie_discovery_app/features/cast_details/domain/entities/cast_details.dart';
import 'package:movie_discovery_app/features/home/home_tab/domain/entities/movie.dart';
import 'package:movie_discovery_app/features/home/home_tab/presentation/widgets/movie_card.dart';

class CastOverview extends StatefulWidget {
  final CastDetails details;

  const CastOverview({super.key, required this.details});

  @override
  State<CastOverview> createState() => _CastOverviewState();
}

class _CastOverviewState extends State<CastOverview> {
  bool _showFullBiography = false;
  bool _showAllKnownFor = false;

  CastDetails get details => widget.details;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final textColor = isDark
        ? AppColors.textDarkColor
        : AppColors.textLightColor;

    final secondaryColor = isDark
        ? AppColors.secondaryTextDarkColor
        : AppColors.secondaryTextLightColor;

    final allCredits = [
      ...details.movieCredits.map(
        (credit) => (credit: credit, mediaType: 'movie'),
      ),
      ...details.tvCredits.map((credit) => (credit: credit, mediaType: 'tv')),
    ];

    final uniqueCredits = <String, ({CastCredit credit, String mediaType})>{};

    for (final item in allCredits) {
      final key = '${item.mediaType}_${item.credit.id}';

      final existing = uniqueCredits[key];

      if (existing == null ||
          item.credit.popularity > existing.credit.popularity) {
        uniqueCredits[key] = item;
      }
    }

    final knownFor = uniqueCredits.values.toList()
      ..sort((a, b) => b.credit.popularity.compareTo(a.credit.popularity));

    final ratedCredits = knownFor.where((item) => item.credit.rating > 0);

    final averageRating = ratedCredits.isEmpty
        ? null
        : ratedCredits.fold<double>(
                0,
                (sum, item) => sum + item.credit.rating,
              ) /
              ratedCredits.length;

    final visibleKnownFor = _showAllKnownFor
        ? knownFor
        : knownFor.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel('cast_details.biography'.tr(), secondaryColor),
        SizedBox(height: 8.h),
        Text(
          details.biography.isEmpty
              ? 'cast_details.no_biography'.tr()
              : details.biography,
          maxLines: _showFullBiography ? null : 4,
          overflow: _showFullBiography
              ? TextOverflow.visible
              : TextOverflow.ellipsis,
          style: TextStyle(
            color: secondaryColor,
            fontSize: 15.sp,
            height: 1.45,
          ),
        ),
        if (details.biography.length > 140)
          TextButton(
            onPressed: () {
              setState(() {
                _showFullBiography = !_showFullBiography;
              });
            },
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              _showFullBiography
                  ? 'cast_details.read_less'.tr()
                  : 'cast_details.read_more'.tr(),
              style: TextStyle(color: AppColors.primaryColor, fontSize: 12.sp),
            ),
          ),
        SizedBox(height: 14.h),
        _bornCard(isDark, textColor, secondaryColor),
        SizedBox(height: 8.h),
        Row(
          children: [
            Expanded(
              child: _statCard(
                label: 'cast_details.rating'.tr(),
                value: averageRating?.toStringAsFixed(1) ?? '—',
                subtitle: '',
                isDark: isDark,
                textColor: textColor,
                secondaryColor: secondaryColor,
                showStar: true,
              ),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: _statCard(
                label: 'cast_details.known_for'.tr(),
                value: '${knownFor.length}',
                subtitle: details.department.isEmpty
                    ? 'cast_details.credits'.tr()
                    : details.department,
                isDark: isDark,
                textColor: textColor,
                secondaryColor: secondaryColor,
              ),
            ),
          ],
        ),
        SizedBox(height: 18.h),
        Row(
          children: [
            Expanded(
              child: Text(
                'cast_details.most_known_for'.tr(),
                style: TextStyle(
                  color: textColor,
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w800,
                  letterSpacing: .3,
                ),
              ),
            ),
            if (knownFor.length > 3)
              TextButton(
                onPressed: () {
                  setState(() {
                    _showAllKnownFor = !_showAllKnownFor;
                  });
                },
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  _showAllKnownFor
                      ? 'cast_details.show_less'.tr()
                      : 'cast_details.see_all'.tr(),
                  style: TextStyle(
                    color: AppColors.primaryColor,
                    fontSize: 12.sp,
                  ),
                ),
              ),
          ],
        ),
        SizedBox(height: 8.h),
        if (visibleKnownFor.isEmpty)
          Text(
            'cast_details.no_credits'.tr(),
            style: TextStyle(color: secondaryColor, fontSize: 12.sp),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: visibleKnownFor.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 8.w,
              mainAxisSpacing: 12.h,
              mainAxisExtent: 220.h,
            ),
            itemBuilder: (context, index) {
              final item = visibleKnownFor[index];
              final movie = _toMovie(item.credit, mediaType: item.mediaType);

              return MovieCard(
                movie: movie,
                onTap: () => _openMovieDetails(context, movie),
              );
            },
          ),
      ],
    );
  }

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

  void _openMovieDetails(BuildContext context, Movie movie) {
    Navigator.pushNamed(
      context,
      AppRoutes.movieDetailsRouteName,
      arguments: MovieDetailsArgs(
        movieId: movie.id,
        mediaType: movie.mediaType,
      ),
    );
  }

  Widget _bornCard(bool isDark, Color textColor, Color secondaryColor) {
    final birthDate = _formatDate(details.birthday);

    final ageText = details.age != null
        ? ' (${'cast_details.years_old'.tr(args: [details.age.toString()])})'
        : '';

    final placeOfBirth = details.placeOfBirth;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.cardSurfaceDarkColor
            : AppColors.cardLightColor,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: isDark
              ? AppColors.borderDarkColor
              : AppColors.borderLightColor,
          width: 1.r,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 42.r,
            height: 42.r,
            decoration: BoxDecoration(
              color: AppColors.primaryColor.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.cake_outlined,
              size: 20.sp,
              color: AppColors.primaryColor,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'cast_details.born'.tr(),
                  style: TextStyle(
                    color: secondaryColor,
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w700,
                    letterSpacing: .3,
                  ),
                ),
                SizedBox(height: 3.h),
                Text(
                  '$birthDate$ageText',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 13.5.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (placeOfBirth != null && placeOfBirth.isNotEmpty) ...[
                  SizedBox(height: 2.h),
                  Text(
                    placeOfBirth,
                    style: TextStyle(
                      color: secondaryColor,
                      fontSize: 11.5.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard({
    required String label,
    required String value,
    required String subtitle,
    required bool isDark,
    required Color textColor,
    required Color secondaryColor,
    bool showStar = false,
  }) {
    return Container(
      height: 80.h,
      padding: EdgeInsetsDirectional.fromSTEB(11.w, 9.h, 9.w, 9.h),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.cardSurfaceDarkColor
            : AppColors.cardLightColor,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: isDark
              ? AppColors.borderDarkColor
              : AppColors.borderLightColor,
          width: 1.r,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: secondaryColor,
              fontSize: 11.sp,
              fontWeight: FontWeight.w700,
              letterSpacing: .3,
            ),
          ),
          SizedBox(height: 4.h),
          if (showStar)
            Row(
              children: [
                Icon(Icons.star_rounded, color: Colors.amber, size: 14.sp),
                SizedBox(width: 2.w),
                Expanded(
                  child: Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            )
          else
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: textColor,
                fontSize: 13.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
          if (subtitle.isNotEmpty)
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: secondaryColor, fontSize: 10.sp),
            ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String label, Color color) {
    return Text(
      label,
      style: TextStyle(
        color: color,
        fontSize: 13.sp,
        fontWeight: FontWeight.w800,
        letterSpacing: .4,
      ),
    );
  }

  String _formatDate(String? value) {
    if (value == null || value.isEmpty) {
      return 'cast_details.unknown'.tr();
    }

    final date = DateTime.tryParse(value);

    if (date == null) return value;

    final locale = context.locale.languageCode == 'ar' ? 'ar' : 'en';

    return DateFormat.yMMMMd(locale).format(date);
  }
}
