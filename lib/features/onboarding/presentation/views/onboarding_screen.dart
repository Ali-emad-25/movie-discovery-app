import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:movie_discovery_app/core/routes/app_routes.dart';
import 'package:movie_discovery_app/core/utils/app_assets.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();

  int _currentPage = 0;

  static const Color _primaryColor = Color(0xFF7C3AED);
  static const Color _backgroundColor = Color(0xFFF7F9FC);
  static const Color _textColor = Color(0xFF0F131D);
  static const Color _subTextColor = Color(0xFF7A8290);

  final List<Map<String, String>> _pages = [
    {
      'title': 'Your Entertainment Hub',
      'description':
          'Discover a world of movies and TV shows all in one place.',
      'image': AppAssets.onboardingLight1,
    },
    {
      'title': 'All the Details One Place',
      'description':
          'Explore movie details, ratings, genres, and everything you need to know.',
      'image': AppAssets.onboardingLight2,
    },
    {
      'title': 'Your Library Always Available',
      'description':
          'Save your favorites, build your watchlist, and keep track of what you watch.',
      'image': AppAssets.onboardingLight3,
    },
  ];

  Future<void> _finishOnboarding() async {
    if (!mounted) return;

    Navigator.pushReplacementNamed(context, AppRoutes.loginScreenRouteName);
  }

  void _nextPage() {
    if (_currentPage == _pages.length - 1) {
      _finishOnboarding();
      return;
    }

    _pageController.nextPage(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  void _skipOnboarding() {
    _finishOnboarding();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _currentPage != _pages.length - 1
                      ? _skipOnboarding
                      : null,
                  child: Text(
                    _currentPage != _pages.length - 1 ? 'Skip' : '',
                    style: TextStyle(
                      color: _subTextColor,
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _pages.length,
                  onPageChanged: (index) {
                    setState(() {
                      _currentPage = index;
                    });
                  },
                  itemBuilder: (context, index) {
                    final page = _pages[index];

                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Expanded(
                          flex: 10,
                          child: Center(
                            child: Image.asset(
                              page['image']!,
                              fit: BoxFit.contain,
                              width: double.infinity,
                            ),
                          ),
                        ),

                        SizedBox(height: 30.h),

                        Expanded(
                          flex: 3,
                          child: Column(
                            children: [
                              Text(
                                page['title']!,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: _textColor,
                                  fontSize: 25.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              SizedBox(height: 16.h),

                              Text(
                                page['description']!,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: _subTextColor,
                                  fontSize: 15.sp,
                                  height: 1.6,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),

              SmoothPageIndicator(
                controller: _pageController,
                count: _pages.length,
                effect: ExpandingDotsEffect(
                  activeDotColor: _primaryColor,
                  dotColor: _primaryColor.withValues(alpha: 0.2),
                  dotHeight: 8.h,
                  dotWidth: 8.w,
                  expansionFactor: 3,
                  spacing: 6.w,
                ),
              ),

              SizedBox(height: 35.h),

              SizedBox(
                width: double.infinity,
                height: 50.h,
                child: ElevatedButton(
                  onPressed: _nextPage,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(50.r),
                    ),
                  ),
                  child: Text(
                    _currentPage == _pages.length - 1 ? 'Get Started' : 'Next',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              SizedBox(height: 25.h),
            ],
          ),
        ),
      ),
    );
  }
}
