import 'package:get/get.dart';

import '../modules/daily/bindings/daily_binding.dart';
import '../modules/daily/views/daily_view.dart';
import '../modules/home/bindings/home_binding.dart';
import '../modules/home/views/home_view.dart';
import '../modules/level_select/bindings/level_select_binding.dart';
import '../modules/level_select/views/level_select_view.dart';
import '../modules/profile/bindings/profile_binding.dart';
import '../modules/profile/views/profile_view.dart';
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
  ];
}
