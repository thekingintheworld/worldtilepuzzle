import 'package:get/get.dart';

import 'data/providers/api_provider.dart';
import 'service/auth_service.dart';
import 'service/content_service.dart';
import 'service/local_store.dart';
import 'service/progress_service.dart';
import 'service/settings_service.dart';
import 'service/storage_service.dart';

/// Services that live for the whole app. Screen controllers are NOT here:
/// they are created by each module's binding.
class DependencyInjection {
  /// [store]: where progress and settings are saved. The phone's storage by
  /// default.
  static Future<void> init({LocalStore? store}) async {
    final saved = store ?? await PrefsStore.open();
    Get.put<StorageService>(StorageService(), permanent: true);
    Get.put<ApiProvider>(
      ApiProvider(Get.find<StorageService>()),
      permanent: true,
    );
    Get.put<SettingsService>(SettingsService(store: saved), permanent: true);
    Get.put<ContentService>(ContentService(), permanent: true);
    Get.put<AuthService>(AuthService(store: saved), permanent: true);
    Get.put<ProgressService>(
      ProgressService(Get.find<AuthService>(), store: saved),
      permanent: true,
    );
  }
}
