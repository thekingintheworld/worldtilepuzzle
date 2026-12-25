import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:khmer_word_mahjong/app/data/models/health_status.dart';
import 'package:khmer_word_mahjong/app/data/providers/api_provider.dart';
import 'package:khmer_word_mahjong/app/routes/app_pages.dart';

/// Fake backend so tests don't need NestJS running.
class FakeApiProvider implements ApiProvider {
  FakeApiProvider({this.fail = false});

  final bool fail;

  @override
  Future<HealthStatus> health() async {
    if (fail) throw Exception('backend down');
    return const HealthStatus(status: 'ok', database: 'connected');
  }
}

// Starts on Home (the app itself starts on Splash, see splash_test.dart).
GetMaterialApp buildApp() => GetMaterialApp(
      initialRoute: Routes.home,
      getPages: AppPages.routes,
    );

void main() {
  setUp(() => Get.testMode = true);
  tearDown(Get.reset);

  testWidgets('home shows connected when backend and database are up',
      (tester) async {
    Get.put<ApiProvider>(FakeApiProvider());
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(find.text('Backend connected ✅'), findsOneWidget);
    expect(find.text('Database: connected ✅'), findsOneWidget);
  });

  testWidgets('home shows error and retry when backend is down',
      (tester) async {
    Get.put<ApiProvider>(FakeApiProvider(fail: true));
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(find.text('Backend not reachable ❌'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });
}
