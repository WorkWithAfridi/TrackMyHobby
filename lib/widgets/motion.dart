import 'dart:math' as math;

import 'package:flutter/material.dart';

/// True when the person has asked the system to reduce motion.
bool reduceMotion(BuildContext context) =>
    MediaQuery.maybeDisableAnimationsOf(context) ?? false;

/// Fades and lifts its child in once, after a delay based on [index], so lists
/// settle in with a gentle cascade.
class FadeSlideIn extends StatefulWidget {
  const FadeSlideIn({
    super.key,
    required this.child,
    this.index = 0,
    this.offset = 16,
    this.duration = const Duration(milliseconds: 420),
  });

  final Widget child;
  final int index;
  final double offset;
  final Duration duration;

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late final Animation<double> _curve = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller.isAnimating || _controller.isCompleted) return;
    if (reduceMotion(context)) {
      _controller.value = 1;
      return;
    }
    final delay = Duration(milliseconds: 40 * widget.index.clamp(0, 10));
    Future.delayed(delay, () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _curve,
    child: widget.child,
    builder: (context, child) => Opacity(
      opacity: _curve.value,
      child: Transform.translate(
        offset: Offset(0, widget.offset * (1 - _curve.value)),
        child: child,
      ),
    ),
  );
}

/// Animates a number from its previous value to [value]; non-numeric text
/// around the number (like `%`) is kept.
class CountUpText extends StatelessWidget {
  const CountUpText(this.text, {super.key, required this.builder});

  final String text;
  final Widget Function(BuildContext context, String text) builder;

  @override
  Widget build(BuildContext context) {
    final match = RegExp(r'^(\D*)(\d+)(\D*)$').firstMatch(text);
    if (match == null || reduceMotion(context)) return builder(context, text);
    final target = int.parse(match.group(2)!);
    return TweenAnimationBuilder<double>(
      tween: Tween(end: target.toDouble()),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) => builder(
        context,
        '${match.group(1)}${value.round()}${match.group(3)}',
      ),
    );
  }
}

/// A burst of calendar dots radiating from a point, used to celebrate.
class CelebrationBurst {
  const CelebrationBurst._();

  static void show(
    BuildContext context, {
    required Offset origin,
    int particles = 22,
    double spread = 150,
  }) {
    if (reduceMotion(context)) return;
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;
    final scheme = Theme.of(context).colorScheme;
    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => IgnorePointer(
        child: _Burst(
          origin: origin,
          particles: particles,
          spread: spread,
          colors: [
            scheme.primary,
            scheme.secondary,
            scheme.secondary,
            scheme.outline,
          ],
          onDone: () => entry.remove(),
        ),
      ),
    );
    overlay.insert(entry);
  }

  /// Bursts from the centre of the widget that owns [context].
  static void fromWidget(BuildContext context, {double spread = 110}) {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final origin = box.localToGlobal(box.size.center(Offset.zero));
    show(context, origin: origin, particles: 14, spread: spread);
  }
}

class _Burst extends StatefulWidget {
  const _Burst({
    required this.origin,
    required this.particles,
    required this.spread,
    required this.colors,
    required this.onDone,
  });

  final Offset origin;
  final int particles;
  final double spread;
  final List<Color> colors;
  final VoidCallback onDone;

  @override
  State<_Burst> createState() => _BurstState();
}

class _BurstState extends State<_Burst> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..forward().whenComplete(widget.onDone);

  late final List<_Particle> _particles = () {
    final random = math.Random();
    return List.generate(widget.particles, (i) {
      final angle =
          (i / widget.particles) * math.pi * 2 + random.nextDouble() * 0.4;
      return _Particle(
        angle: angle,
        distance: widget.spread * (0.55 + random.nextDouble() * 0.45),
        size: 4 + random.nextDouble() * 6,
        color: widget.colors[i % widget.colors.length],
      );
    });
  }();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (context, _) => CustomPaint(
      size: MediaQuery.sizeOf(context),
      painter: _BurstPainter(
        origin: widget.origin,
        progress: _controller.value,
        particles: _particles,
      ),
    ),
  );
}

class _Particle {
  const _Particle({
    required this.angle,
    required this.distance,
    required this.size,
    required this.color,
  });

  final double angle;
  final double distance;
  final double size;
  final Color color;
}

class _BurstPainter extends CustomPainter {
  _BurstPainter({
    required this.origin,
    required this.progress,
    required this.particles,
  });

  final Offset origin;
  final double progress;
  final List<_Particle> particles;

  @override
  void paint(Canvas canvas, Size size) {
    final travel = Curves.easeOutCubic.transform(progress);
    final fade = progress < 0.6 ? 1.0 : 1 - (progress - 0.6) / 0.4;
    final paint = Paint();
    for (final p in particles) {
      final offset =
          origin +
          Offset(math.cos(p.angle), math.sin(p.angle)) * p.distance * travel +
          Offset(0, 40 * progress * progress); // a little gravity
      paint.color = p.color.withValues(alpha: fade.clamp(0, 1));
      canvas.drawCircle(offset, p.size * (1 - progress * 0.4), paint);
    }
  }

  @override
  bool shouldRepaint(_BurstPainter old) => old.progress != progress;
}

/// Page transition: a short fade with a slight upward drift, in keeping with
/// the calm journal feel.
class JournalPageTransitionsBuilder extends PageTransitionsBuilder {
  const JournalPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final incoming = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    final outgoing = CurvedAnimation(
      parent: secondaryAnimation,
      curve: Curves.easeOutCubic,
    );
    return FadeTransition(
      opacity: incoming,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, 0.04),
          end: Offset.zero,
        ).animate(incoming),
        child: FadeTransition(
          opacity: Tween(begin: 1.0, end: 0.85).animate(outgoing),
          child: child,
        ),
      ),
    );
  }
}
