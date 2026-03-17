import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/app_flow_controller.dart';
import 'home_page.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _pageController = PageController();
  int _page = 0;

  static const _items = [
    _OnboardingItem(
      icon: Icons.self_improvement_outlined,
      title: 'Make room for what keeps you feeling alive.',
      subtitle:
          'Turn hobbies into a steady ritual with a tracker that feels calm, fast, and easy to return to every day.',
      accent: Color(0xFF0B6E4F),
      eyebrow: 'Intentional Routine',
      highlights: [
        ('Low effort', 'Log progress in seconds, not minutes.'),
        (
          'Built for repeat use',
          'A simple flow that makes daily return feel natural.',
        ),
      ],
    ),
    _OnboardingItem(
      icon: Icons.grid_view_rounded,
      title: 'See your momentum take shape.',
      subtitle:
          'Heatmaps, streaks, and rhythm snapshots turn invisible effort into something you can actually feel.',
      accent: Color(0xFF0F766E),
      eyebrow: 'Visible Progress',
      highlights: [
        ('Daily pattern', 'Spot what is working at a glance.'),
        ('Small wins count', 'Momentum builds even from short sessions.'),
      ],
    ),
    _OnboardingItem(
      icon: Icons.notifications_active_outlined,
      title: 'Use reminders that respect your attention.',
      subtitle:
          'Enable reminders only for the hobbies you want, choose the time, and get nudged only when that hobby is still undone today.',
      accent: Color(0xFFD97706),
      eyebrow: 'Smart Reminders',
      highlights: [
        ('Per hobby control', 'Each hobby can have its own reminder time.'),
        (
          'No unnecessary pings',
          'Finished hobbies stay quiet for the rest of the day.',
        ),
      ],
    ),
    _OnboardingItem(
      icon: Icons.verified_user_outlined,
      title: 'Private, focused, and fully yours.',
      subtitle:
          'No account, no noise, and no tracking. Just a personal system that stays on your device.',
      accent: Color(0xFF7C3AED),
      eyebrow: 'Private By Default',
      highlights: [
        ('Offline-first', 'Your data stays local on your device.'),
        ('No signup wall', 'Open the app and start immediately.'),
      ],
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await Get.find<AppFlowController>().markOnboardingDone();
    if (!mounted) return;
    Get.offAll(() => const HomePage());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final item = _items[_page];
    final accentGlow = Color.lerp(item.accent, Colors.white, 0.55)!;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              theme.scaffoldBackgroundColor,
              Color.lerp(theme.scaffoldBackgroundColor, item.accent, 0.1)!,
              Color.lerp(
                theme.scaffoldBackgroundColor,
                theme.colorScheme.surface,
                0.55,
              )!,
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: -90,
              right: -40,
              child: _GlowOrb(color: accentGlow, size: 240),
            ),
            Positioned(
              bottom: 200,
              left: -70,
              child: _GlowOrb(
                color: theme.colorScheme.tertiary.withValues(alpha: 0.2),
                size: 180,
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: theme.colorScheme.outlineVariant,
                            ),
                          ),
                          child: Text(
                            'Track My Hobby',
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: _finish,
                          child: const Text('Skip'),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: _items.length,
                      onPageChanged: (index) => setState(() => _page = index),
                      itemBuilder: (context, index) {
                        final item = _items[index];
                        return Padding(
                          padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                          child: Column(
                            children: [
                              const Spacer(),
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 260),
                                curve: Curves.easeOut,
                                padding: const EdgeInsets.all(28),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(36),
                                  gradient: LinearGradient(
                                    colors: [
                                      Colors.white.withValues(alpha: 0.96),
                                      Color.lerp(
                                        Colors.white,
                                        item.accent,
                                        0.1,
                                      )!,
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: item.accent.withValues(
                                        alpha: 0.16,
                                      ),
                                      blurRadius: 32,
                                      offset: const Offset(0, 18),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                        color: item.accent.withValues(
                                          alpha: 0.12,
                                        ),
                                      ),
                                      child: Text(
                                        item.eyebrow,
                                        style: theme.textTheme.labelLarge
                                            ?.copyWith(
                                              color: item.accent,
                                              fontWeight: FontWeight.w800,
                                            ),
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    Container(
                                      width: 96,
                                      height: 96,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(28),
                                        gradient: LinearGradient(
                                          colors: [
                                            item.accent,
                                            Color.lerp(
                                              item.accent,
                                              theme.colorScheme.tertiary,
                                              0.5,
                                            )!,
                                          ],
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                        ),
                                      ),
                                      child: Icon(
                                        item.icon,
                                        size: 46,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 24),
                                    Text(
                                      item.title,
                                      textAlign: TextAlign.center,
                                      style: theme.textTheme.headlineMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: -0.8,
                                          ),
                                    ),
                                    const SizedBox(height: 14),
                                    Text(
                                      item.subtitle,
                                      textAlign: TextAlign.center,
                                      style: theme.textTheme.bodyLarge
                                          ?.copyWith(
                                            color: theme
                                                .colorScheme
                                                .onSurfaceVariant,
                                            height: 1.45,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 28),
                              Row(
                                children: [
                                  Expanded(
                                    child: _ValueCard(
                                      title: item.highlights[0].$1,
                                      subtitle: item.highlights[0].$2,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _ValueCard(
                                      title: item.highlights[1].$1,
                                      subtitle: item.highlights[1].$2,
                                    ),
                                  ),
                                ],
                              ),
                              const Spacer(),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(_items.length, (index) {
                        final selected = index == _page;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOut,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: selected ? 30 : 10,
                          height: 10,
                          decoration: BoxDecoration(
                            gradient: selected
                                ? LinearGradient(
                                    colors: [
                                      item.accent,
                                      theme.colorScheme.primary,
                                    ],
                                  )
                                : null,
                            color: selected
                                ? null
                                : theme.colorScheme.outlineVariant.withValues(
                                    alpha: 0.55,
                                  ),
                            borderRadius: BorderRadius.circular(999),
                          ),
                        );
                      }),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
                    child: SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () {
                          if (_page == _items.length - 1) {
                            _finish();
                          } else {
                            _pageController.nextPage(
                              duration: const Duration(milliseconds: 260),
                              curve: Curves.easeOut,
                            );
                          }
                        },
                        child: Text(
                          _page == _items.length - 1
                              ? 'Start Building Momentum'
                              : 'Continue',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GlowOrb extends StatelessWidget {
  const _GlowOrb({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color, color.withValues(alpha: 0.0)],
          ),
        ),
      ),
    );
  }
}

class _ValueCard extends StatelessWidget {
  const _ValueCard({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white.withValues(alpha: 0.7),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.8),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

class _OnboardingItem {
  const _OnboardingItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.eyebrow,
    required this.highlights,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color accent;
  final String eyebrow;
  final List<(String, String)> highlights;
}
