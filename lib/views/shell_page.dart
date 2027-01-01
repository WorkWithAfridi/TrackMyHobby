import 'package:flutter/material.dart';

import '../widgets/motion.dart';
import 'home_page.dart';
import 'insights_page.dart';
import 'journal_page.dart';

/// Bottom navigation between Today, Insights and Journal. Tabs stay alive
/// (scroll position, search text) and fade in gently when switched.
class ShellPage extends StatefulWidget {
  const ShellPage({super.key});

  @override
  State<ShellPage> createState() => _ShellPageState();
}

class _ShellPageState extends State<ShellPage>
    with SingleTickerProviderStateMixin {
  int _index = 0;
  late final AnimationController _fade = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 280),
    value: 1,
  );
  late final Animation<double> _curve = CurvedAnimation(
    parent: _fade,
    curve: Curves.easeOutCubic,
  );

  /// Bumped on each visit so Insights replays its charts when opened.
  int _insightsVisit = 0;

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  void _select(int index) {
    if (index == _index) return;
    setState(() {
      _index = index;
      if (index == 1) _insightsVisit++;
    });
    if (!reduceMotion(context)) _fade.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: AnimatedBuilder(
      animation: _curve,
      builder: (context, child) => Opacity(
        opacity: _curve.value,
        child: Transform.translate(
          offset: Offset(0, 12 * (1 - _curve.value)),
          child: child,
        ),
      ),
      child: IndexedStack(
        index: _index,
        children: [
          const HomePage(),
          InsightsPage(key: ValueKey(_insightsVisit)),
          const JournalPage(),
        ],
      ),
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: _index,
      onDestinationSelected: _select,
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.radio_button_unchecked),
          selectedIcon: Icon(Icons.check_circle),
          label: 'Today',
        ),
        NavigationDestination(
          icon: Icon(Icons.insights_outlined),
          selectedIcon: Icon(Icons.insights),
          label: 'Insights',
        ),
        NavigationDestination(
          icon: Icon(Icons.auto_stories_outlined),
          selectedIcon: Icon(Icons.auto_stories),
          label: 'Journal',
        ),
      ],
    ),
  );
}
