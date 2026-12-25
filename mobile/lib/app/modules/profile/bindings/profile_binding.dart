import 'package:get/get.dart';

import '../../../service/auth_service.dart';
import '../../../service/content_service.dart';
import '../../../service/progress_service.dart';
import '../controllers/profile_controller.dart';

class ProfileBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProfileController>(
      () => ProfileController(
        Get.find<ContentService>(),
        Get.find<ProgressService>(),
        Get.find<AuthService>(),
      ),
    );
  }
}
