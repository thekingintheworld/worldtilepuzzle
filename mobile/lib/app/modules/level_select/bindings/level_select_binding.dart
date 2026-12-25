import 'package:get/get.dart';

import '../../../service/content_service.dart';
import '../../../service/progress_service.dart';
import '../controllers/level_select_controller.dart';

class LevelSelectBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LevelSelectController>(
      () => LevelSelectController(
        Get.find<ContentService>(),
        Get.find<ProgressService>(),
      ),
    );
  }
}
