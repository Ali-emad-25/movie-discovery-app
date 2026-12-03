
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:movie_discovery_app/core/utils/app_colors.dart';
import 'package:movie_discovery_app/features/home/home_screen.dart';

class NoInternetWidget extends StatefulWidget {
  final String? title;
  final String? message;
  final IconData icon;
  final Future<void> Function() onRetry;

  const NoInternetWidget({
    super.key,
    this.title,
    this.message,
    this.icon = Icons.wifi_off_rounded,
    required this.onRetry,
  });

  @override
  State<NoInternetWidget> createState() => _NoInternetWidgetState();
}

class _NoInternetWidgetState extends State<NoInternetWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _floatAnim;
  late final Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )
      ..repeat(reverse: true);

    _floatAnim = Tween<double>(
      begin: -6,
      end: 6,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );

    _pulseAnim = Tween<double>(
      begin: 0.92,
      end: 1.08,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(0, _floatAnim.value),
                  child: Transform.scale(
                    scale: _pulseAnim.value,
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primaryColor.withValues(
                              alpha: 0.18 + (_controller.value * 0.12),
                            ),
                            blurRadius: 30 + (_controller.value * 12),
                            spreadRadius: 5 + (_controller.value * 4),
                          ),
                        ],
                      ),
                      child: child,
                    ),
                  ),
                );
              },
              child: Container(
                width: 88.r,
                height: 88.r,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primaryColor.withValues(alpha: 0.12),
                  border: Border.all(
                    color: AppColors.primaryColor.withValues(alpha: 0.3),
                    width: 1.5,
                  ),
                ),
                child: Icon(
                  widget.icon,
                  size: 40.sp,
                  color: AppColors.primaryColor,
                ),
              ),
            ),

            SizedBox(height: 24.h),

            Text(
              widget.title ?? 'common.no_internet_title'.tr(),
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                  fontSize: 20
              ),
            ),

            SizedBox(height: 10.h),

            Text(
              widget.message ?? 'common.no_internet_message'.tr(),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
                fontSize: 14,
                height: 1.5,
              ),
            ),

            SizedBox(height: 28.h),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: widget.onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: Text('common.retry'.tr()),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.primary,
                  foregroundColor: colors.onPrimary,
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(50.r),
                  ),
                ),
              ),
            ),

            SizedBox(height: 10.h),

            SizedBox(
              width: double.infinity,
              child: TextButton.icon(
                onPressed: () {
                  final homeState = HomeScreen.of(context);

                  if (homeState != null) {
                    homeState.switchToLibrary();
                    return;
                  }

                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const HomeScreen(initialIndex: 2),
                    ),
                  );
                },
                icon: Icon(
                  Icons.video_library_outlined,
                  color: AppColors.primaryColor,
                ),
                label: Text('common.go_to_library'.tr()),
                style: TextButton.styleFrom(
                  foregroundColor: colors.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
