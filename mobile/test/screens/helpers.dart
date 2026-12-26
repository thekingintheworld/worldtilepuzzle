import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:khmer_word_mahjong/app/data/sample/sample_data.dart';
import 'package:khmer_word_mahjong/app/routes/app_pages.dart';
import 'package:khmer_word_mahjong/app/service/auth_service.dart';
import 'package:khmer_word_mahjong/app/service/content_service.dart';
import 'package:khmer_word_mahjong/app/service/progress_service.dart';
import 'package:khmer_word_mahjong/app/service/settings_service.dart';

/// "Today" in the screen tests.
final testNow = DateTime(2026, 12, 26, 10);

/// The same services as the app, with a fixed clock.
/// [guest]: start as a guest instead of the demo player.
void putServices({bool guest = false, bool onboardingSeen = true}) {
  Get.testMode = true;
  Get.put(SettingsService(onboardingSeen: onboardingSeen));
  Get.put(ContentService());
  final auth = Get.put(AuthService(startWith: guest ? null : demoPlayer));
  Get.put(ProgressService(auth, clock: () => testNow));
}

/// Opens the app on [route] in a tall phone-sized window, so long lists
/// are fully built without scrolling.
Future<void> openScreen(WidgetTester tester, String route) async {
  tester.view.physicalSize = const Size(480, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    GetMaterialApp(initialRoute: route, getPages: AppPages.routes),
  );
  await tester.pumpAndSettle();
}

/// The Play screen runs a real 100 ms timer: leave through the pause menu
/// so it is stopped before the test ends.
Future<void> leavePlay(WidgetTester tester) async {
  // Close any first-time special tile tips.
  while (find.text('Got it').evaluate().isNotEmpty) {
    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();
  }
  await tester.tap(find.byTooltip('Pause'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Exit to Home'));
  await tester.pumpAndSettle();
}

/// The text of the snack bar that is showing.
String snackText(WidgetTester tester) {
  final bar = tester.widget<SnackBar>(find.byType(SnackBar));
  return (bar.content as Text).data!;
}
