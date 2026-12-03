import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:movie_discovery_app/core/utils/app_colors.dart';
import 'package:movie_discovery_app/features/cast_details/domain/entities/cast_details.dart';
import 'package:movie_discovery_app/features/movie_details/presentation/widgets/content_tabs.dart';

class CastHeader extends StatelessWidget {
  final CastDetails details;
  final int selectedTab;
  final ValueChanged<int> onTabChanged;

  const CastHeader({
    super.key,
    required this.details,
    required this.selectedTab,
    required this.onTabChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final textColor = isDark
        ? AppColors.textDarkColor
        : AppColors.textLightColor;

    return Column(
      children: [
        _profile(isDark, textColor),
        Padding(
          padding: EdgeInsets.only(bottom: 10.h),
          child: ContentTabs(
            tabKeys: const [
              'cast_details.overview',
              'cast_details.movies',
              'cast_details.tv_shows',
            ],
            selectedIndex: selectedTab,
            onTabSelected: onTabChanged,
          ),
        ),
      ],
    );
  }

  Widget _profile(bool isDark, Color textColor) {
    final secondaryColor = isDark
        ? AppColors.secondaryTextDarkColor
        : AppColors.secondaryTextLightColor;

    final ageLabel = details.age == null
        ? ''
        : 'cast_details.years'.tr(args: [details.age.toString()]);

    final department = _departmentLabel(details.department);

    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(16.w, 18.h, 18.w, 13.h),
      child: Row(
        children: [
          SizedBox(
            width: 100.w,
            child: AspectRatio(
              aspectRatio: 1,
              child: Container(
                padding: EdgeInsets.all(2.5.r),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.primaryColor, width: 2.r),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(13.r),
                  child: SizedBox.expand(child: _networkImage(isDark)),
                ),
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  details.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 3.h),
                Text(
                  [
                    if (department.isNotEmpty) department,
                    if (ageLabel.isNotEmpty) ageLabel,
                  ].join('  •  '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: secondaryColor, fontSize: 12.sp),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _networkImage(bool isDark) {
    final placeholderColor = isDark
        ? AppColors.cardSurfaceDarkColor
        : AppColors.cardLightColor;

    final iconColor = isDark
        ? AppColors.secondaryTextDarkColor
        : AppColors.secondaryTextLightColor;

    Widget placeholder(IconData icon) {
      return Container(
        color: placeholderColor,
        alignment: Alignment.center,
        child: Icon(icon, color: iconColor, size: 30.sp),
      );
    }

    if (details.profileUrl.isEmpty) {
      return placeholder(Icons.person_rounded);
    }

    return Image.network(
      details.profileUrl,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) {
        return placeholder(Icons.broken_image_outlined);
      },
    );
  }

  String _departmentLabel(String value) {
    if (value.isEmpty) return '';

    return switch (value) {
      'Acting' => 'cast_details.actor'.tr(),
      'Directing' => 'cast_details.director'.tr(),
      'Writing' => 'cast_details.writer'.tr(),
      'Production' => 'cast_details.producer'.tr(),
      _ => value,
    };
  }
}
