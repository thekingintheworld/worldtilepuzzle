import 'package:get/get.dart';

import '../../../service/auth_service.dart';
import '../../../service/settings_service.dart';
import '../controllers/settings_controller.dart';

class SettingsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SettingsController>(
      () => SettingsController(
        Get.find<SettingsService>(),
        Get.find<AuthService>(),
      ),
    );
  }
}
