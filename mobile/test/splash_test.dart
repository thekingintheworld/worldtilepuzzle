import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:khmer_word_mahjong/app/modules/splash/controllers/splash_controller.dart';
import 'package:khmer_word_mahjong/app/modules/splash/views/splash_view.dart';
import 'package:khmer_word_mahjong/app/routes/app_pages.dart';

const _duration = Duration(seconds: 2);

/// Splash first, then a simple stand-in page so the test does not depend on
/// the real Home screen.
GetMaterialApp buildApp() => GetMaterialApp(
      initialRoute: '/splash',
      getPages: [
        GetPage(
          name: '/splash',
          page: () => const SplashView(),
          binding: _TestSplashBinding(),
        ),
        GetPage(name: '/next', page: () => const Text('Next screen')),
      ],
    );

class _TestSplashBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
      () => SplashController(duration: _duration, nextRoute: '/next'),
    );
  }
}

double barValue(WidgetTester tester) => tester
    .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
    .value!;

void main() {
  setUp(() => Get.testMode = true);
  tearDown(Get.reset);

  test('the app starts on the splash screen', () {
    expect(AppPages.initial, Routes.splash);
  });

  testWidgets('shows the title, the tiles and an empty loading bar',
      (tester) async {
    await tester.pumpWidget(buildApp());

    expect(find.text('Khmer Word Mahjong'), findsOneWidget);
    expect(find.text('ល្បែងផ្គុំពាក្យខ្មែរ'), findsOneWidget);
    expect(find.text('Match Khmer syllables & build your vocabulary'),
        findsOneWidget);
    for (final tile in ['ក', 'សា', 'លា']) {
      expect(find.text(tile), findsOneWidget);
    }
    expect(barValue(tester), 0);
    expect(find.text('Loading words...'), findsOneWidget);

    await tester.pumpAndSettle();
  });

  testWidgets('the bar fills and the message changes', (tester) async {
    await tester.pumpWidget(buildApp());

    await tester.pump(_duration * 0.5);
    expect(barValue(tester), closeTo(0.5, 0.02));
    expect(find.text('Loading levels...'), findsOneWidget);

    await tester.pump(_duration * 0.3);
    expect(find.text('Loading tiles...'), findsOneWidget);

    await tester.pumpAndSettle();
  });

  testWidgets('opens the next screen when the bar is full', (tester) async {
    await tester.pumpWidget(buildApp());

    await tester.pump(_duration * 0.9);
    expect(find.text('Next screen'), findsNothing);

    await tester.pump(_duration * 0.2);
    await tester.pumpAndSettle();
    expect(find.text('Next screen'), findsOneWidget);
    expect(find.text('Khmer Word Mahjong'), findsNothing);
  });

  testWidgets('fits on a small phone without overflow', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(buildApp());
    await tester.pump(_duration * 0.5);
    expect(tester.takeException(), isNull);

    await tester.pumpAndSettle();
  });
}
