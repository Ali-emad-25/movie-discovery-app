import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:movie_discovery_app/core/di/injection.dart';
import 'package:movie_discovery_app/core/routes/app_routes.dart';
import 'package:movie_discovery_app/core/routes/route_args/movie_details_args.dart';
import 'package:movie_discovery_app/core/services/notification_service.dart';
import 'package:movie_discovery_app/core/utils/app_theme.dart';
import 'package:movie_discovery_app/core/utils/settings_cubit.dart';
import 'package:movie_discovery_app/features/about/presentation/views/about_screen.dart';
import 'package:movie_discovery_app/features/account_settings/presentation/views/account_settings_screen.dart';
import 'package:movie_discovery_app/features/auth/presentation/view_models/auth_cubit.dart';
import 'package:movie_discovery_app/features/auth/presentation/view_models/auth_state.dart';
import 'package:movie_discovery_app/features/auth/presentation/views/forgot_password_screen.dart';
import 'package:movie_discovery_app/features/auth/presentation/views/login_screen.dart';
import 'package:movie_discovery_app/features/auth/presentation/views/register_screen.dart';
import 'package:movie_discovery_app/features/home/home_screen.dart';
import 'package:movie_discovery_app/features/library/presentation/view_models/library_cubit.dart';
import 'package:movie_discovery_app/features/movie_details/presentation/views/movie_details_screen.dart';
import 'package:movie_discovery_app/features/notifications/presentation/view_models/notifications_cubit.dart';
import 'package:movie_discovery_app/features/notifications/presentation/views/notifications_screen.dart';
import 'package:movie_discovery_app/features/onboarding/presentation/views/onboarding_screen.dart';
import 'package:movie_discovery_app/features/profile/presentation/view_models/profile_cubit.dart';
import 'package:movie_discovery_app/features/profile/presentation/views/profile_tab.dart';
import 'package:movie_discovery_app/features/search/presentation/views/search_screen.dart';
import 'package:movie_discovery_app/features/splash/presentation/views/splash_screen.dart';
import 'package:movie_discovery_app/firebase_options.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: '.env');

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await configureDependencies();

  await getIt<NotificationService>().init(navigatorKey: navigatorKey);

  await EasyLocalization.ensureInitialized();

  final settingsCubit = getIt<SettingsCubit>();
  await settingsCubit.loadSettings();

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      startLocale: Locale(settingsCubit.state.settings.languageCode),
      saveLocale: false,
      child: MyApp(settingsCubit: settingsCubit),
    ),
  );
}

class MyApp extends StatefulWidget {
  final SettingsCubit settingsCubit;

  const MyApp({super.key, required this.settingsCubit});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _localeInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!_localeInitialized) {
      _localeInitialized = true;

      final savedLocale = Locale(
        widget.settingsCubit.state.settings.languageCode,
      );

      if (context.locale != savedLocale) {
        context.setLocale(savedLocale);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(390, 850),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => getIt<AuthCubit>()),

            // لا تحمّل التذكيرات هنا قبل تحديد المستخدم الحالي.
            BlocProvider(create: (_) => getIt<NotificationsCubit>()),

            BlocProvider(create: (_) => getIt<LibraryCubit>()),
            BlocProvider(create: (_) => getIt<ProfileCubit>()),
            BlocProvider.value(value: widget.settingsCubit),
          ],
          child: BlocListener<AuthCubit, AuthState>(
            listener: (context, authState) {
              final libraryCubit = context.read<LibraryCubit>();
              final profileCubit = context.read<ProfileCubit>();
              final notificationsCubit = context.read<NotificationsCubit>();

              if (authState is AuthSuccess) {
                profileCubit.loadProfile();

                libraryCubit.onUserChanged(
                  userId: authState.user.isGuest ? null : authState.user.id,
                );

                notificationsCubit.onUserChanged();
              } else if (authState is AuthLoginSuccess) {
                profileCubit.loadProfile();

                libraryCubit.onUserChanged(
                  userId: authState.user.isGuest ? null : authState.user.id,
                );

                notificationsCubit.onUserChanged();
              } else if (authState is AuthInitial) {
                libraryCubit.onUserChanged(userId: null);

                notificationsCubit.onUserChanged();
              }
            },
            child: BlocConsumer<SettingsCubit, SettingsState>(
              buildWhen: (previous, current) =>
                  previous.settings != current.settings,
              listener: (context, state) {
                final locale = Locale(state.settings.languageCode);

                if (context.locale != locale) {
                  context.setLocale(locale);
                }
              },
              builder: (context, state) {
                return MaterialApp(
                  navigatorKey: navigatorKey,
                  debugShowCheckedModeBanner: false,

                  // Localization
                  localizationsDelegates: context.localizationDelegates,
                  supportedLocales: context.supportedLocales,
                  locale: context.locale,

                  // Theme
                  theme: AppTheme.lightTheme,
                  darkTheme: AppTheme.darkTheme,
                  themeMode: state.settings.isDark
                      ? ThemeMode.dark
                      : ThemeMode.light,

                  // Routes
                  initialRoute: AppRoutes.splashScreenRouteName,
                  routes: {
                    AppRoutes.splashScreenRouteName: (context) =>
                        const SplashScreen(),

                    AppRoutes.onboardingScreenRouteName: (context) =>
                        const OnboardingScreen(),

                    AppRoutes.loginScreenRouteName: (context) =>
                        const LoginScreen(),

                    AppRoutes.registerScreenRouteName: (context) =>
                        const RegisterScreen(),

                    AppRoutes.notificationsRouteName: (context) =>
                        const NotificationsScreen(),

                    AppRoutes.forgotPasswordScreenRouteName: (context) {
                      final email =
                          ModalRoute.of(context)?.settings.arguments as String?;

                      return ForgotPasswordScreen(email: email);
                    },

                    AppRoutes.homeScreenRouteName: (context) =>
                        const HomeScreen(),

                    AppRoutes.profileScreenRouteName: (context) =>
                        const ProfileTab(),

                    AppRoutes.accountSettingsRouteName: (context) =>
                        const AccountSettingsScreen(),

                    AppRoutes.searchRouteName: (context) =>
                        const SearchScreen(),

                    AppRoutes.aboutRouteName: (context) => const AboutScreen(),

                    AppRoutes.movieDetailsRouteName: (context) {
                      final args =
                          ModalRoute.of(context)!.settings.arguments
                              as MovieDetailsArgs;

                      return MovieDetailsScreen(
                        movieId: args.movieId,
                        mediaType: args.mediaType,
                      );
                    },
                  },
                );
              },
            ),
          ),
        );
      },
    );
  }
}
