import 'package:get/get.dart';

import '../../../data/models/player.dart';
import '../../../routes/app_pages.dart';
import '../../../service/auth_service.dart';
import '../../../service/settings_service.dart';

/// M15 Settings.
class SettingsController extends GetxController {
  SettingsController(this.settings, this._auth);

  final SettingsService settings;
  final AuthService _auth;

  static const version = '1.0';

  bool get isGuest => _auth.isGuest;

  Player? get player => _auth.user.value;

  void setLanguage(String code) => settings.language.value = code;

  void logOut() {
    _auth.logOut();
    Get.offAllNamed(Routes.login);
  }

  void logIn() => Get.toNamed(Routes.login);

  void openHowToPlay() => Get.toNamed(Routes.howToPlay);
}
