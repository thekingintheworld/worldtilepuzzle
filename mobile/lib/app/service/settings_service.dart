import 'package:get/get.dart';

/// Small app settings.
///
/// In memory for now. TODO(Progress task): save them on the phone with
/// StorageService, so How to Play is only shown the first time.
class SettingsService extends GetxService {
  SettingsService({bool onboardingSeen = false}) {
    this.onboardingSeen.value = onboardingSeen;
  }

  /// The player has seen (or skipped) How to Play (M2).
  final onboardingSeen = false.obs;
}
