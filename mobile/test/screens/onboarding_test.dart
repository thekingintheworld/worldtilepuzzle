import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:khmer_word_mahjong/app/modules/splash/controllers/splash_controller.dart';
import 'package:khmer_word_mahjong/app/routes/app_pages.dart';
import 'package:khmer_word_mahjong/app/service/settings_service.dart';

import 'helpers.dart';

void main() {
  tearDown(Get.reset);

  group('where Splash goes (GAME_LOGIC Part 10)', () {
    test('first time: How to Play', () {
      putServices(guest: true, onboardingSeen: false);
      expect(SplashController.route(), Routes.onboarding);
    });

    test('guest: Login', () {
      putServices(guest: true);
      expect(SplashController.route(), Routes.login);
    });

    test('logged in: Home', () {
      putServices();
      expect(SplashController.route(), Routes.home);
    });
  });

  testWidgets('Next through 3 slides, then Start Playing opens Login', (
    tester,
  ) async {
    putServices(guest: true, onboardingSeen: false);
    await openScreen(tester, Routes.onboarding);

    expect(find.text('Match pieces to make Khmer words'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Only open tiles can be picked'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Learn words, earn stars'), findsOneWidget);
    expect(find.text('Skip'), findsNothing);

    await tester.tap(find.text('Start Playing'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
    expect(Get.find<SettingsService>().onboardingSeen.value, isTrue);
  });

  testWidgets('Skip goes to Home when logged in', (tester) async {
    putServices(onboardingSeen: false);
    await openScreen(tester, Routes.onboarding);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('CONTINUE'), findsOneWidget);
  });
}
