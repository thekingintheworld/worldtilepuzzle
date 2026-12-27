import 'package:get/get.dart';

import '../modules/auth/bindings/auth_binding.dart';
import '../modules/auth/views/login_view.dart';
import '../modules/auth/views/register_view.dart';
import '../modules/daily/bindings/daily_binding.dart';
import '../modules/daily/views/daily_view.dart';
import '../modules/home/bindings/home_binding.dart';
import '../modules/home/views/home_view.dart';
import '../modules/how_to_play/views/how_to_play_view.dart';
import '../modules/leaderboard/bindings/leaderboard_binding.dart';
import '../modules/leaderboard/views/leaderboard_view.dart';
import '../modules/level_select/bindings/level_select_binding.dart';
import '../modules/level_select/views/level_select_view.dart';
import '../modules/onboarding/bindings/onboarding_binding.dart';
import '../modules/onboarding/views/onboarding_view.dart';
import '../modules/play/bindings/play_binding.dart';
import '../modules/play/views/play_view.dart';
import '../modules/profile/bindings/profile_binding.dart';
import '../modules/profile/views/profile_view.dart';
import '../modules/settings/bindings/settings_binding.dart';
import '../modules/settings/views/settings_view.dart';
import '../modules/splash/bindings/splash_binding.dart';
import '../modules/splash/views/splash_view.dart';
import '../modules/vocabulary/bindings/vocabulary_binding.dart';
import '../modules/vocabulary/views/vocabulary_view.dart';

part 'app_routes.dart';

/// Connects each route to its page and binding.
class AppPages {
  AppPages._();

  static const initial = Routes.splash;

  /// Tabs of the bottom navigation switch without a slide animation.
  static const _tab = Transition.fadeIn;
  static const _tabDuration = Duration(milliseconds: 150);

  static final routes = [
    GetPage(
      name: _Paths.splash,
      page: () => const SplashView(),
      binding: SplashBinding(),
    ),
    GetPage(
      name: _Paths.home,
      page: () => const HomeView(),
      binding: HomeBinding(),
      transition: _tab,
      transitionDuration: _tabDuration,
    ),
    GetPage(
      name: _Paths.levels,
      page: () => const LevelSelectView(),
      binding: LevelSelectBinding(),
      transition: _tab,
      transitionDuration: _tabDuration,
    ),
    GetPage(
      name: _Paths.vocabulary,
      page: () => const VocabularyView(),
      binding: VocabularyBinding(),
      transition: _tab,
      transitionDuration: _tabDuration,
    ),
    GetPage(
      name: _Paths.profile,
      page: () => const ProfileView(),
      binding: ProfileBinding(),
      transition: _tab,
      transitionDuration: _tabDuration,
    ),
    GetPage(
      name: _Paths.daily,
      page: () => const DailyView(),
      binding: DailyBinding(),
    ),
    GetPage(
      name: _Paths.onboarding,
      page: () => const OnboardingView(),
      binding: OnboardingBinding(),
    ),
    GetPage(
      name: _Paths.login,
      page: () => const LoginView(),
      binding: LoginBinding(),
    ),
    GetPage(
      name: _Paths.register,
      page: () => const RegisterView(),
      binding: RegisterBinding(),
    ),
    GetPage(
      name: _Paths.play,
      page: () => const PlayView(),
      binding: PlayBinding(),
    ),
    GetPage(
      name: _Paths.leaderboard,
      page: () => const LeaderboardView(),
      binding: LeaderboardBinding(),
    ),
    GetPage(
      name: _Paths.settings,
      page: () => const SettingsView(),
      binding: SettingsBinding(),
    ),
    GetPage(name: _Paths.howToPlay, page: () => const HowToPlayView()),
  ];
}
