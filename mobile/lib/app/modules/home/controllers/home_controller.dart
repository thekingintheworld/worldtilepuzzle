import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/providers/api_provider.dart';

enum BackendStatus { checking, connected, error }

/// Temporary: checks that the backend and database are reachable.
/// Replace with the real game menu later.
class HomeController extends GetxController {
  HomeController(this._api);

  final ApiProvider _api;

  final status = BackendStatus.checking.obs;
  final databaseConnected = false.obs;

  // ---------- Test: color button (practice, can delete later) ----------
  final colors = <Color>[Colors.indigo, Colors.red, Colors.green, Colors.orange];
  final colorIndex = 0.obs;
  final tapCount = 0.obs;

  Color get buttonColor => colors[colorIndex.value];

  void changeColor() {
    colorIndex.value = (colorIndex.value + 1) % colors.length;
    tapCount.value++;
  }

  @override
  void onInit() {
    super.onInit();
    checkHealth();
  }

  Future<void> checkHealth() async {
    status.value = BackendStatus.checking;
    try {
      final health = await _api.health();
      databaseConnected.value = health.databaseConnected;
      status.value = BackendStatus.connected;
    } catch (_) {
      status.value = BackendStatus.error;
    }
  }
}
