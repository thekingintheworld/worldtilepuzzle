import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/home_controller.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Khmer Word Mahjong')),
      body: Center(
        child: Obx(() {
          switch (controller.status.value) {
            case BackendStatus.checking:
              return const Text('Checking backend...');
            case BackendStatus.error:
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Backend not reachable ❌'),
                  const Text('Is NestJS running on port 3000?'),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: controller.checkHealth,
                    child: const Text('Retry'),
                  ),
                ],
              );
            case BackendStatus.connected:
              final dbOk = controller.databaseConnected.value;
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Backend connected ✅'),
                  Text('Database: ${dbOk ? 'connected ✅' : 'disconnected ❌'}'),
                  const SizedBox(height: 32),

                  // ---------- Test: color button ----------
                  ElevatedButton(
                    onPressed: controller.changeColor,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: controller.buttonColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 32, vertical: 16),
                    ),
                    child: const Text('Tap me!'),
                  ),
                  const SizedBox(height: 12),
                  Text('Tapped ${controller.tapCount.value} times'),
                ],
              );
          }
        }),
      ),
    );
  }
}
