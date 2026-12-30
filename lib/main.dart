import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'controllers/app_flow_controller.dart';
import 'controllers/hobby_controller.dart';
import 'controllers/settings_controller.dart';
import 'data/database_service.dart';
import 'services/notification_service.dart';
import 'services/widget_service.dart';
import 'views/splash_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final databaseService = DatabaseService();
  await databaseService.init();
  final notificationService = NotificationService();
  await notificationService.init();

  final settingsController = SettingsController();
  await settingsController.init();
  final appFlowController = AppFlowController();
  await appFlowController.init();
  await appFlowController.ensureDefaultHobbies(databaseService);

  final widgetService = WidgetService();

  Get.put(databaseService, permanent: true);
  Get.put(widgetService, permanent: true);
  Get.put(notificationService, permanent: true);
  Get.put(settingsController, permanent: true);
  Get.put(appFlowController, permanent: true);
  Get.put(
    HobbyController(databaseService, notificationService, widgetService),
    permanent: true,
  );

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
        home: const SplashPage(),
      );
    });
  }
}
