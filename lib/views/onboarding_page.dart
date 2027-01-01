import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/app_flow_controller.dart';
import '../widgets/journal.dart';
import 'shell_page.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});
  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _pages = PageController();
  int _page = 0;
  static const _titles = [
    'Make room for what you love.',
    'See your rhythm take shape.',
    'A gentle nudge, on your terms.',
    'Your hobbies. Your data.',
  ];
  static const _copy = [
    'A few moments each day. Log a session and leave a thought to remember.',
    'Every dot is a day. Small sessions become a story of showing up.',
    'Choose a reminder for each hobby. Completed hobbies stay quiet for the day.',
    'No account needed. Your history stays on your device, with backups you control.',
  ];
  Future<void> _finish() async {
    await Get.find<AppFlowController>().markOnboardingDone();
    if (!mounted) return;
    Get.offAll(() => const ShellPage());
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const JournalWordmark(),
      titleSpacing: 24,
      actions: [TextButton(onPressed: _finish, child: const Text('Skip'))],
    ),
    body: Column(
      children: [
        Expanded(
          child: PageView.builder(
            controller: _pages,
            itemCount: 4,
            onPageChanged: (p) => setState(() => _page = p),
            itemBuilder: (context, page) => ListView(
              padding: const EdgeInsets.all(24),
              children: [
                JournalNumeral('0${page + 1}', size: 112),
                const SizedBox(height: 32),
                Text(
                  _titles[page],
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                const SizedBox(height: 24),
                Text(_copy[page], style: Theme.of(context).textTheme.bodyLarge),
                const SizedBox(height: 40),
                ExcludeSemantics(
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: List.generate(
                      21,
                      (i) => Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i == page + 10
                              ? Theme.of(context).colorScheme.secondary
                              : i < page * 4 + 6
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(
                                  context,
                                ).colorScheme.surfaceContainerHighest,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SafeArea(
          minimum: const EdgeInsets.all(24),
          child: Column(
            children: [
              Text('${_page + 1} / 4'),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    if (_page == 3) {
                      _finish();
                    } else {
                      _pages.nextPage(
                        duration: MediaQuery.disableAnimationsOf(context)
                            ? Duration.zero
                            : const Duration(milliseconds: 180),
                        curve: Curves.easeOut,
                      );
                    }
                  },
                  child: Text(_page == 3 ? 'Start your journal' : 'Continue'),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
