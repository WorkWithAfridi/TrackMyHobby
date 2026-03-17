import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/database_service.dart';

class AppFlowController extends GetxController {
  static const _onboardingDoneKey = 'onboarding_done';
  static const _defaultHobbiesSeededKey = 'default_hobbies_seeded';

  final onboardingDone = false.obs;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    onboardingDone.value = prefs.getBool(_onboardingDoneKey) ?? false;
  }

  Future<void> markOnboardingDone() async {
    onboardingDone.value = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardingDoneKey, true);
  }

  Future<void> ensureDefaultHobbies(DatabaseService databaseService) async {
    final prefs = await SharedPreferences.getInstance();
    final alreadySeeded = prefs.getBool(_defaultHobbiesSeededKey) ?? false;
    if (alreadySeeded) return;

    final existing = await databaseService.getHobbies();
    if (existing.isEmpty) {
      const defaults = <({String name, String description})>[
        (name: 'Reading', description: 'Read at least a few pages every day.'),
        (
          name: 'Workout',
          description: 'Move your body with any short exercise session.',
        ),
        (
          name: 'Meditation',
          description: 'Spend a few minutes being present and mindful.',
        ),
      ];

      for (final hobby in defaults) {
        await databaseService.insertHobby(
          name: hobby.name,
          description: hobby.description,
          reminderEnabled: false,
          reminderHour: null,
          reminderMinute: null,
        );
      }
    }

    await prefs.setBool(_defaultHobbiesSeededKey, true);
  }
}
