import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/app_flow_controller.dart';
import '../utils/app_assets.dart';
import 'shell_page.dart';
import 'onboarding_page.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 1600), _goNext);
  }

  void _goNext() {
    if (!mounted) return;

    final flow = Get.find<AppFlowController>();
    if (flow.onboardingDone.value) {
      Get.offAll(() => const ShellPage());
    } else {
      Get.offAll(() => const OnboardingPage());
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(AppAssets.brandIcon, width: 72, height: 72),
              const SizedBox(height: 32),
              Text(
                'Track My Hobby',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 16),
              const Text('Private. Offline. Yours.'),
            ],
          ),
        ),
      ),
    ),
  );
}
