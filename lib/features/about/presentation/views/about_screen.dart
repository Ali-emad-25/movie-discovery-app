import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:movie_discovery_app/core/utils/app_colors.dart';
import 'package:movie_discovery_app/core/widgets/app_custom_app_bar.dart';
import 'package:movie_discovery_app/features/auth/presentation/widgets/auth_header.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final backgroundColor = isDark
        ? const Color(0xFF0F131D)
        : const Color(0xFFF8FAFC);

    final textColor = isDark
        ? AppColors.textDarkColor
        : AppColors.textLightColor;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: const AppCustomAppBar(
        title: 'about.title',
        icon: Icons.info_outline_rounded,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 15.h),
              const AuthHeader(),
              SizedBox(height: 30.h),

              _AboutCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SectionTitle(
                      title: 'about.about_movieverse'.tr(),
                      icon: Icons.movie_creation_rounded,
                    ),
                    SizedBox(height: 12.h),
                    Text(
                      'about.description'.tr(),
                      style: TextStyle(
                        fontSize: 13.sp,
                        height: 1.7,
                        color: textColor.withValues(alpha: 0.75),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 18.h),

              _AboutCard(
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _SectionTitle(
                            title: 'about.app_information'.tr(),
                            icon: Icons.info_outline_rounded,
                          ),
                        ),
                        _VersionBadge(),
                      ],
                    ),
                    SizedBox(height: 18.h),
                    _InfoRow(
                      icon: Icons.devices_rounded,
                      title: 'about.platform'.tr(),
                      value: 'Flutter / Dart',
                    ),
                    _InfoRow(
                      icon: Icons.storage_rounded,
                      title: 'about.movie_data'.tr(),
                      value: 'TMDB API',
                    ),
                    _InfoRow(
                      icon: Icons.build_rounded,
                      title: 'about.version'.tr(),
                      value: '1.0.0 (Build 100)',
                    ),
                    _InfoRow(
                      icon: Icons.account_tree_rounded,
                      title: 'about.architecture'.tr(),
                      value: 'BLoC / Clean Architecture',
                    ),
                    _InfoRow(
                      icon: Icons.save_rounded,
                      title: 'about.storage'.tr(),
                      value: 'SQLite',
                      isLast: true,
                    ),
                  ],
                ),
              ),

              SizedBox(height: 26.h),

              _SectionTitle(
                title: 'about.development_team'.tr(),
                icon: Icons.groups_rounded,
              ),
              SizedBox(height: 5.h),
              Padding(
                padding: EdgeInsetsDirectional.only(start: 4.w),
                child: Text(
                  'about.team_subtitle'.tr(),
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: textColor.withValues(alpha: 0.6),
                  ),
                ),
              ),
              SizedBox(height: 14.h),

              const _TeamMemberCard(
                initials: 'AE',
                name: 'Ali Emad Ali Elsayed',
                color: Color(0xFF7C3AED),
              ),
              const _TeamMemberCard(
                initials: 'AA',
                name: 'Ahmed Ashraf Khatab',
                color: Color(0xFF4F46E5),
              ),
              const _TeamMemberCard(
                initials: 'AK',
                name: 'Ahmed Mohamed Elsayed Khamis',
                color: Color(0xFFD97706),
              ),

              SizedBox(height: 26.h),

              _SectionTitle(
                title: 'about.attribution_legal'.tr(),
                icon: Icons.gavel_rounded,
              ),
              SizedBox(height: 14.h),

              const _TmdbAttributionCard(),

              SizedBox(height: 14.h),

              _AboutCard(
                padding: EdgeInsets.symmetric(vertical: 4.h),
                child: Column(
                  children: [
                    _LegalTile(
                      icon: Icons.shield_outlined,
                      title: 'about.privacy_policy'.tr(),
                      onTap: () => _showLegalBottomSheet(
                        context,
                        'about.privacy_policy'.tr(),
                        'about.privacy_message'.tr(),
                      ),
                    ),
                    Divider(
                      height: 1,
                      indent: 16.w,
                      endIndent: 16.w,
                      color: textColor.withValues(alpha: 0.08),
                    ),
                    _LegalTile(
                      icon: Icons.description_outlined,
                      title: 'about.terms'.tr(),
                      onTap: () => _showLegalBottomSheet(
                        context,
                        'about.terms'.tr(),
                        'about.terms_message'.tr(),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 24.h),

              Center(
                child: Text(
                  'about.copyright'.tr(),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: textColor.withValues(alpha: 0.5),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showLegalBottomSheet(
    BuildContext context,
    String title,
    String message,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final textColor = isDark
        ? AppColors.textDarkColor
        : AppColors.textLightColor;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.55),
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.8,
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF171B26) : Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(26.r)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              children: [
                SizedBox(height: 12.h),

                // Bottom sheet handle
                Container(
                  width: 38.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: textColor.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                ),

                SizedBox(height: 22.h),

                // Header
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Row(
                    children: [
                      Container(
                        width: 42.r,
                        height: 42.r,
                        decoration: BoxDecoration(
                          color: AppColors.primaryColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(13.r),
                        ),
                        child: Icon(
                          title == 'Privacy Policy'
                              ? Icons.shield_outlined
                              : Icons.description_outlined,
                          color: AppColors.primaryColor,
                          size: 21.sp,
                        ),
                      ),

                      SizedBox(width: 12.w),

                      Expanded(
                        child: Text(
                          title,
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w700,
                            color: textColor,
                          ),
                        ),
                      ),

                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: Icon(
                          Icons.close_rounded,
                          color: textColor.withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 12.h),

                Divider(height: 1, color: textColor.withValues(alpha: 0.08)),

                // Scrollable content
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 24.h),
                    child: Text(
                      message,
                      textAlign: TextAlign.start,
                      style: TextStyle(
                        fontSize: 13.sp,
                        height: 1.8,
                        color: textColor.withValues(alpha: 0.8),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _AboutCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;

  const _AboutCard({required this.child, this.padding});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: padding ?? EdgeInsets.all(17.r),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF171B26) : Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.04)
              : const Color(0xFFEFF0F5),
        ),
      ),
      child: child,
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final IconData icon;

  const _SectionTitle({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark
        ? AppColors.textDarkColor
        : AppColors.textLightColor;

    return Row(
      children: [
        Icon(icon, color: AppColors.primaryColor, size: 19.sp),
        SizedBox(width: 9.w),
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
        ),
      ],
    );
  }
}

class _VersionBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: AppColors.primaryColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Text(
        'v1.0.0',
        style: TextStyle(
          fontSize: 11.sp,
          color: AppColors.primaryColor,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final bool isLast;

  const _InfoRow({
    required this.icon,
    required this.title,
    required this.value,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark
        ? AppColors.textDarkColor
        : AppColors.textLightColor;

    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 15.h),
      child: Row(
        children: [
          Container(
            width: 34.r,
            height: 34.r,
            decoration: BoxDecoration(
              color: AppColors.primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(icon, color: AppColors.primaryColor, size: 17.sp),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 12.sp,
                color: textColor.withValues(alpha: 0.7),
              ),
            ),
          ),
          SizedBox(width: 8.w),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TeamMemberCard extends StatelessWidget {
  final String initials;
  final String name;
  final Color color;

  const _TeamMemberCard({
    required this.initials,
    required this.name,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark
        ? AppColors.textDarkColor
        : AppColors.textLightColor;

    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF171B26) : Colors.white,
        borderRadius: BorderRadius.circular(17.r),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.04)
              : const Color(0xFFEFF0F5),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48.r,
            height: 48.r,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(14.r),
            ),
            alignment: Alignment.center,
            child: Text(
              initials,
              style: TextStyle(
                color: Colors.white,
                fontSize: 15.sp,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          SizedBox(width: 13.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 5.h),
                Text(
                  'about.team_member'.tr(),
                  style: TextStyle(
                    color: AppColors.primaryColor,
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  'about.team_description'.tr(),
                  style: TextStyle(
                    color: textColor.withValues(alpha: 0.65),
                    fontSize: 11.sp,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TmdbAttributionCard extends StatelessWidget {
  const _TmdbAttributionCard();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark
        ? AppColors.textDarkColor
        : AppColors.textLightColor;

    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: AppColors.primaryColor.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        children: [
          Container(
            width: 48.r,
            height: 48.r,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12.r),
            ),
            alignment: Alignment.center,
            child: Text(
              'TMDB',
              style: TextStyle(
                color: const Color(0xFF01B4E4),
                fontSize: 12.sp,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          SizedBox(width: 13.w),
          Expanded(
            child: Text(
              'about.tmdb_notice'.tr(),
              style: TextStyle(
                color: textColor.withValues(alpha: 0.8),
                fontSize: 11.sp,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LegalTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _LegalTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark
        ? AppColors.textDarkColor
        : AppColors.textLightColor;

    return ListTile(
      onTap: onTap,
      contentPadding: EdgeInsets.symmetric(horizontal: 14.w),
      leading: Icon(icon, color: AppColors.primaryColor, size: 20.sp),
      title: Text(
        title,
        style: TextStyle(
          color: textColor,
          fontSize: 13.sp,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: Icon(
        Icons.chevron_right_rounded,
        color: textColor.withValues(alpha: 0.5),
      ),
    );
  }
}
