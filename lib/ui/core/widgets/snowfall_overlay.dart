import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

class SnowfallOverlay extends StatefulWidget {
  const SnowfallOverlay({super.key, this.flakeCount = 36});

  final int flakeCount;

  @override
  State<SnowfallOverlay> createState() => _SnowfallOverlayState();
}

class _SnowfallOverlayState extends State<SnowfallOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_Snowflake> _flakes;

  @override
  void initState() {
    super.initState();
    final rng = math.Random(42);
    _flakes = List.generate(
      widget.flakeCount,
      (_) => _Snowflake(
        x: rng.nextDouble(),
        y: rng.nextDouble(),
        radius: 1.5 + rng.nextDouble() * 2.5,
        speed: 0.12 + rng.nextDouble() * 0.22,
        drift: 0.015 + rng.nextDouble() * 0.025,
        phase: rng.nextDouble() * math.pi * 2,
        opacity: 0.35 + rng.nextDouble() * 0.45,
      ),
    );
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return CustomPaint(
              painter: _SnowfallPainter(
                flakes: _flakes,
                progress: _controller.value,
              ),
              size: Size.infinite,
            );
          },
        ),
      ),
    );
  }
}

class _Snowflake {
  const _Snowflake({
    required this.x,
    required this.y,
    required this.radius,
    required this.speed,
    required this.drift,
    required this.phase,
    required this.opacity,
  });

  final double x;
  final double y;
  final double radius;
  final double speed;
  final double drift;
  final double phase;
  final double opacity;
}

class _SnowfallPainter extends CustomPainter {
  const _SnowfallPainter({required this.flakes, required this.progress});

  static final Paint _paint = Paint()..style = PaintingStyle.fill;

  final List<_Snowflake> flakes;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress * 20.0;
    for (final f in flakes) {
      final dy = ((f.y + t * f.speed) % 1.0) * size.height;
      final dx = ((f.x + math.sin(t * 1.4 + f.phase) * f.drift) % 1.0) * size.width;
      _paint.color = Colors.white.withValues(alpha: f.opacity);
      canvas.drawCircle(Offset(dx, dy), f.radius, _paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SnowfallPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
