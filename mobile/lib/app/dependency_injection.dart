import 'package:get/get.dart';

import 'data/providers/api_provider.dart';
import 'service/storage_service.dart';

/// Services that live for the whole app. Screen controllers are NOT here:
/// they are created by each module's binding.
class DependencyInjection {
  static void init() {
    Get.put<StorageService>(StorageService(), permanent: true);
    Get.put<ApiProvider>(ApiProvider(Get.find<StorageService>()), permanent: true);
  }
}
