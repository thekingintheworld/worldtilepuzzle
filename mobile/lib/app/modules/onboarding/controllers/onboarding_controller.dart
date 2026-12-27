import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../routes/app_pages.dart';
import '../../../service/auth_service.dart';
import '../../../service/settings_service.dart';

/// M2 How to Play: 3 slides, shown the first time the app opens.
class OnboardingController extends GetxController {
  OnboardingController(this._settings, this._auth);

  final SettingsService _settings;
  final AuthService _auth;

  static const slides = 3;

  final pages = PageController();
  final page = 0.obs;

  bool get isLast => page.value == slides - 1;

  void onPageChanged(int i) => page.value = i;

  void next() {
    if (isLast) {
      finish();
      return;
    }
    pages.animateToPage(
      page.value + 1,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  /// Skip and Start Playing both end here.
  void finish() {
    _settings.onboardingSeen.value = true;
    Get.offAllNamed(_auth.isGuest ? Routes.login : Routes.home);
  }

  @override
  void onClose() {
    pages.dispose();
    super.onClose();
  }
}
