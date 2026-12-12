part of 'app_pages.dart';

/// Route names. Use these in code: Get.toNamed(Routes.home)
abstract class Routes {
  Routes._();
  static const home = _Paths.home;
}

abstract class _Paths {
  _Paths._();
  static const home = '/home';
}
