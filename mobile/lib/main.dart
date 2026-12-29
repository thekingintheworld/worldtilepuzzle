import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'app/dependency_injection.dart';
import 'app/routes/app_pages.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Loads the saved progress and settings from the phone first.
  await DependencyInjection.init();
  runApp(const KhmerWordMahjongApp());
}

class KhmerWordMahjongApp extends StatelessWidget {
  const KhmerWordMahjongApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Khmer Word Mahjong',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      initialRoute: AppPages.initial,
      getPages: AppPages.routes,
    );
  }
}
