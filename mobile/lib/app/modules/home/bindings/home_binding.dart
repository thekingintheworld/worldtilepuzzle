import 'package:get/get.dart';

import '../../../service/auth_service.dart';
import '../../../service/content_service.dart';
import '../../../service/progress_service.dart';
import '../controllers/home_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeController>(
      () => HomeController(
        Get.find<ContentService>(),
        Get.find<ProgressService>(),
        Get.find<AuthService>(),
      ),
    );
  }
}
