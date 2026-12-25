import 'dart:math';

import 'package:flutter/animation.dart';
import 'package:get/get.dart';

import '../../../routes/app_pages.dart';

/// M1 Splash: fills the gold loading bar, then opens the next screen.
///
/// Data is bundled in the app for now (no backend), so there is nothing slow
/// to wait for: the bar just runs for [duration]. Later, loading the saved
/// progress from the phone can happen here before going on.
class SplashController extends GetxController
    with GetSingleTickerProviderStateMixin {
  SplashController({
    this.duration = const Duration(milliseconds: 2400),
    this.nextRoute = Routes.home,
  });

  final Duration duration;
  final String nextRoute;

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

  void _goNext() => Get.offAllNamed(nextRoute);

  @override
  void onClose() {
    animation.dispose();
    super.onClose();
  }
}
