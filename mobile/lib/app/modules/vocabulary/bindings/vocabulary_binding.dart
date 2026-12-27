import 'package:get/get.dart';

import '../../../service/auth_service.dart';
import '../../../service/content_service.dart';
import '../../../service/progress_service.dart';
import '../controllers/vocabulary_controller.dart';

class VocabularyBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<VocabularyController>(
      () => VocabularyController(
        Get.find<ContentService>(),
        Get.find<ProgressService>(),
        Get.find<AuthService>(),
      ),
    );
  }
}
