import 'dart:math';

import 'package:flutter/animation.dart';
import 'package:get/get.dart';

import '../../../routes/app_pages.dart';
import '../../../service/auth_service.dart';
import '../../../service/settings_service.dart';

/// M1 Splash: fills the gold loading bar, then opens the next screen.
///
/// Data is bundled in the app for now (no backend), so there is nothing slow
/// to wait for: the bar just runs for [duration]. The saved progress and
/// settings are already loaded in main() before the app starts.
class SplashController extends GetxController
    with GetSingleTickerProviderStateMixin {
  SplashController({
    this.duration = const Duration(milliseconds: 2400),
    this.nextRoute,
  });

  final Duration duration;

  /// Tests set this. Otherwise see [route].
  final String? nextRoute;

  /// GAME_LOGIC.md Part 10: How to Play the first time, then Login for
  /// guests, Home if logged in.
  static String route() {
    if (!Get.find<SettingsService>().onboardingSeen.value) {
      return Routes.onboarding;
    }
    return Get.find<AuthService>().isGuest ? Routes.login : Routes.home;
  }

  /// Text under the bar, one after another as the bar fills.
  static const messages = [
    'Loading words...',
    'Loading levels...',
    'Loading tiles...',
  ];

  /// Goes from 0 to 1. The view listens to it for the bar and the tile intro.
  late final AnimationController animation;

  String get message {
    final i = (animation.value * messages.length).floor();
    return messages[min(i, messages.length - 1)];
  }

  @override
  void onInit() {
    super.onInit();
    animation = AnimationController(vsync: this, duration: duration)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) _goNext();
      })
      ..forward();
  }

  void _goNext() => Get.offAllNamed(nextRoute ?? route());

  @override
  void onClose() {
    animation.dispose();
    super.onClose();
  }
}
