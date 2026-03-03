import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'controllers/hobby_controller.dart';
import 'controllers/settings_controller.dart';
import 'data/database_service.dart';
import 'views/home_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final databaseService = DatabaseService();
  await databaseService.init();

  final settingsController = SettingsController();
  await settingsController.init();

  Get.put(databaseService, permanent: true);
  Get.put(settingsController, permanent: true);
  Get.put(HobbyController(databaseService), permanent: true);

  runApp(const MyApp());
}

class MyApp extends GetView<SettingsController> {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return GetMaterialApp(
        title: 'Track My Hobby',
        debugShowCheckedModeBanner: false,
        themeMode: controller.themeMode.value,
        theme: controller.buildTheme(Brightness.light),
        darkTheme: controller.buildTheme(Brightness.dark),
        home: const HomePage(),
      );
    });
  }
}
