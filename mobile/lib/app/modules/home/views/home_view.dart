import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../routes/app_pages.dart';
import '../../../widgets/app_bottom_nav.dart';
import '../controllers/home_controller.dart';

/// Temporary test page until the real Home screen (M4) is built.
/// Keep the bottom navigation and the Daily & Quick Play button in M4.
class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Khmer Word Mahjong')),
      bottomNavigationBar: const AppBottomNav(current: NavTab.home),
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
                  const SizedBox(height: 32),
                  const _DailyButton(),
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
                        horizontal: 32,
                        vertical: 16,
                      ),
                    ),
                    child: const Text('Tap me!'),
                  ),
                  const SizedBox(height: 12),
                  Text('Tapped ${controller.tapCount.value} times'),
                  const SizedBox(height: 32),
                  const _DailyButton(),
                ],
              );
          }
        }),
      ),
    );
  }
}

class _DailyButton extends StatelessWidget {
  const _DailyButton();

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: () => Get.toNamed(Routes.daily),
      icon: const Icon(Icons.bolt),
      label: const Text('Daily & Quick Play'),
    );
  }
}
