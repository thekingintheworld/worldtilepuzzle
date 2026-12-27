import 'package:get/get.dart';

import '../../../service/auth_service.dart';
import '../../../service/settings_service.dart';
import '../controllers/onboarding_controller.dart';

class OnboardingBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<OnboardingController>(
      () => OnboardingController(
        Get.find<SettingsService>(),
        Get.find<AuthService>(),
      ),
    );
  }
}
