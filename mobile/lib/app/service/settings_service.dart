import 'package:get/get.dart';

/// App settings (M15) and what the player has already seen.
///
/// In memory for now. TODO(Progress task): save them on the phone with
/// StorageService, so they stay after the app is closed.
class SettingsService extends GetxService {
  SettingsService({bool onboardingSeen = false}) {
    this.onboardingSeen.value = onboardingSeen;
  }

  /// The player has seen (or skipped) How to Play (M2).
  final onboardingSeen = false.obs;

  /// 'en' or 'km'. TODO: translate the app texts (only stored for now).
  final language = 'en'.obs;

  final music = true.obs;
  final soundEffects = true.obs;
  final vibration = true.obs;

  /// Bigger writing on the tiles.
  final largeKhmerText = false.obs;
  final highContrast = false.obs;

  /// Special tile tips already shown ('gold', 'clock', 'ice', 'fog').
  final seenTips = <String>{}.obs;
}
