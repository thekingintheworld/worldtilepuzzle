import 'package:get/get.dart';

import '../../../service/auth_service.dart';
import '../../../service/progress_service.dart';
import '../controllers/leaderboard_controller.dart';

class LeaderboardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LeaderboardController>(
      () => LeaderboardController(
        Get.find<ProgressService>(),
        Get.find<AuthService>(),
      ),
    );
  }
}
