import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppFlowController extends GetxController {
  static const _onboardingDoneKey = 'onboarding_done';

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
}
