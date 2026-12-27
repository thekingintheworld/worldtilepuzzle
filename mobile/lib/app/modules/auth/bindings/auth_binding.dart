import 'package:get/get.dart';

import '../../../service/auth_service.dart';
import '../../../service/progress_service.dart';
import '../controllers/auth_form_controller.dart';

class LoginBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LoginController>(
      () => LoginController(Get.find<AuthService>()),
    );
  }
}

class RegisterBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<RegisterController>(
      () => RegisterController(
        Get.find<AuthService>(),
        Get.find<ProgressService>(),
      ),
    );
  }
}
