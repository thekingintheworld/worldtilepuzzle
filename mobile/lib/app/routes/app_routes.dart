part of 'app_pages.dart';

/// Route names. Use these in code: Get.toNamed(Routes.home)
/// See GAME_LOGIC.md Part 7 ("Routes") for the full list.
abstract class Routes {
  Routes._();
  static const splash = _Paths.splash;
  static const home = _Paths.home;
  static const levels = _Paths.levels;
  static const vocabulary = _Paths.vocabulary;
  static const profile = _Paths.profile;
  static const daily = _Paths.daily;
  static const onboarding = _Paths.onboarding;
  static const login = _Paths.login;
  static const register = _Paths.register;
  static const play = _Paths.play;
  static const leaderboard = _Paths.leaderboard;
  static const settings = _Paths.settings;
  static const howToPlay = _Paths.howToPlay;
}

abstract class _Paths {
  _Paths._();
  static const splash = '/splash';
  static const home = '/home';
  static const levels = '/levels';
  static const vocabulary = '/vocabulary';
  static const profile = '/profile';
  static const daily = '/daily';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const register = '/register';
  static const play = '/play';
  static const leaderboard = '/leaderboard';
  static const settings = '/settings';
  static const howToPlay = '/how-to-play';
}
