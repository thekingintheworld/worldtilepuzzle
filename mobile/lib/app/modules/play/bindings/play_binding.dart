import 'package:get/get.dart';

import '../../../game/game_factory.dart';
import '../../../service/auth_service.dart';
import '../../../service/content_service.dart';
import '../../../service/progress_service.dart';
import '../../../service/settings_service.dart';
import '../controllers/play_controller.dart';

/// Get.toNamed(Routes.play, arguments: PlayArgs.level(3))
class PlayBinding extends Bindings {
  @override
  void dependencies() {
    final args = Get.arguments;
    Get.lazyPut<PlayController>(
      () => PlayController(
        Get.find<ContentService>(),
        Get.find<ProgressService>(),
        Get.find<AuthService>(),
        args: args is PlayArgs ? args : null,
        settings: Get.find<SettingsService>(),
      ),
    );
  }
}
