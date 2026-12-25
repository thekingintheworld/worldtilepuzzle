part of 'app_pages.dart';

/// Route names. Use these in code: Get.toNamed(Routes.home)
abstract class Routes {
  Routes._();
  static const splash = _Paths.splash;
  static const home = _Paths.home;
}

abstract class _Paths {
  _Paths._();
  static const splash = '/splash';
  static const home = '/home';
}
