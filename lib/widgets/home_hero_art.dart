import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Deep, saturated colors of the hero card for each task category. White text
/// stays readable on both ends of the gradient.
class HomeHeroPalette {
  const HomeHeroPalette._(this.deep, this.bright, this.glow);

  final Color deep;
  final Color bright;
  final Color glow;

  static HomeHeroPalette of(String? category) =>
      switch (category?.toLowerCase()) {
        'health' => const HomeHeroPalette._(
          Color(0xFF07382F),
          Color(0xFF12735A),
          Color(0xFF8CF0C6),
        ),
        'calm' => const HomeHeroPalette._(
          Color(0xFF082F49),
          Color(0xFF0E6F88),
          Color(0xFF8FE6F5),
        ),
        'body' => const HomeHeroPalette._(
          Color(0xFF4A1609),
          Color(0xFFB4451D),
          Color(0xFFFFC08A),
        ),
        'growth' => const HomeHeroPalette._(
          Color(0xFF16205E),
          Color(0xFF3D57D6),
          Color(0xFFB3C4FF),
        ),
        // Shown once every task of the day is finished.
        'done' => const HomeHeroPalette._(
          Color(0xFF5A1C0A),
          Color(0xFFC24A20),
          Color(0xFFFFD3A6),
        ),
        _ => const HomeHeroPalette._(
          Color(0xFF22124F),
          Color(0xFF6B3FD4),
          Color(0xFFD3BEFF),
        ),
      };
}

/// A slow line drawing that tells the category apart at a glance: ripples for
/// calm, a filling drop for health, a stride for body, a sprout for growth and
/// orbits for mind. Stands still when the system asks for reduced motion.
class HomeHeroArt extends StatefulWidget {
  const HomeHeroArt({super.key, required this.category, required this.color});

  final String? category;
  final Color color;

  @override
  State<HomeHeroArt> createState() => _HomeHeroArtState();
}

class _HomeHeroArtState extends State<HomeHeroArt>
    with SingleTickerProviderStateMixin {
  late final AnimationController _loop = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 9),
    value: 0.3,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _loop.stop();
    } else if (!_loop.isAnimating) {
      _loop.repeat();
    }
  }

  @override
  void dispose() {
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RepaintBoundary(
      child: CustomPaint(
        painter: _HeroArtPainter(
          category: widget.category?.toLowerCase() ?? 'mind',
          color: widget.color,
          loop: _loop,
        ),
        size: Size.infinite,
      ),
    ),
  );
}

class _HeroArtPainter extends CustomPainter {
  _HeroArtPainter({
    required this.category,
    required this.color,
    required this.loop,
  }) : super(repaint: loop);

  final String category;
  final Color color;
  final Animation<double> loop;

  Paint _line(double width, double opacity) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..color = color.withOpacity(opacity.clamp(0.0, 1.0));

  Paint _fill(double opacity) =>
      Paint()..color = color.withOpacity(opacity.clamp(0.0, 1.0));

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RadialGradient(
          colors: [color.withOpacity(0.30), color.withOpacity(0)],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
    final phase = loop.value * math.pi * 2;
    switch (category) {
      case 'calm':
        _ripples(canvas, c, r);
      case 'health':
        _drop(canvas, c, r, phase);
      case 'body':
        _stride(canvas, c, r, phase);
      case 'done':
        _burst(canvas, c, r, phase);
      case 'growth':
        _sprout(canvas, c, r, phase);
      default:
        _orbits(canvas, c, r, phase);
    }
  }

  void _ripples(Canvas canvas, Offset c, double r) {
    for (var i = 0; i < 4; i++) {
      final t = (loop.value + i / 4) % 1;
      canvas.drawCircle(
        c,
        r * (0.14 + 0.78 * t),
        _line(2, 0.8 * math.sin(math.pi * t)),
      );
    }
    canvas.drawCircle(c, r * 0.13, _fill(0.95));
  }

  void _drop(Canvas canvas, Offset c, double r, double phase) {
    final path = Path()
      ..moveTo(c.dx, c.dy - r * 0.72)
      ..cubicTo(
        c.dx + r * 0.16,
        c.dy - r * 0.38,
        c.dx + r * 0.52,
        c.dy - r * 0.08,
        c.dx + r * 0.52,
        c.dy + r * 0.22,
      )
      ..arcToPoint(
        Offset(c.dx - r * 0.52, c.dy + r * 0.22),
        radius: Radius.circular(r * 0.52),
      )
      ..cubicTo(
        c.dx - r * 0.52,
        c.dy - r * 0.08,
        c.dx - r * 0.16,
        c.dy - r * 0.38,
        c.dx,
        c.dy - r * 0.72,
      )
      ..close();
    canvas.save();
    canvas.clipPath(path);
    for (final (offset, opacity) in [(0.0, 0.35), (math.pi, 0.55)]) {
      final level = c.dy + r * (0.12 + (offset == 0 ? -0.06 : 0.04));
      final wave = Path()..moveTo(c.dx - r, c.dy + r);
      for (var x = -1.0; x <= 1.001; x += 0.05) {
        wave.lineTo(
          c.dx + r * x,
          level + r * 0.05 * math.sin(x * 6 + phase * 2 + offset),
        );
      }
      wave
        ..lineTo(c.dx + r, c.dy + r)
        ..close();
      canvas.drawPath(wave, _fill(opacity));
    }
    canvas.restore();
    canvas.drawPath(path, _line(2.4, 0.95));
  }

  void _stride(Canvas canvas, Offset c, double r, double phase) {
    // Rising hills with a runner's dot travelling over them.
    double hill(double x, int i) =>
        c.dy +
        r * (0.12 + 0.2 * i) -
        r * 0.26 * math.sin((x + 1) * math.pi * 0.95 + i * 0.9);
    for (var i = 0; i < 3; i++) {
      final path = Path();
      for (var x = -0.86; x <= 0.861; x += 0.04) {
        final y = hill(x, i);
        x == -0.86
            ? path.moveTo(c.dx + r * x, y)
            : path.lineTo(c.dx + r * x, y);
      }
      canvas.drawPath(path, _line(2.6 - i * 0.5, 0.95 - i * 0.28));
    }
    final x = -0.8 + 1.6 * loop.value;
    final fade = math.sin(math.pi * loop.value).clamp(0.0, 1.0);
    final hop = r * 0.06 * math.sin(phase * 6).abs();
    canvas.drawCircle(
      Offset(c.dx + r * x, hill(x, 0) - r * 0.11 - hop),
      r * 0.09,
      _fill(fade),
    );
  }

  void _sprout(Canvas canvas, Offset c, double r, double phase) {
    final sway = r * 0.05 * math.sin(phase);
    final base = Offset(c.dx, c.dy + r * 0.66);
    final top = Offset(c.dx + sway, c.dy - r * 0.42);
    canvas.drawPath(
      Path()
        ..moveTo(base.dx, base.dy)
        ..quadraticBezierTo(c.dx - sway, c.dy + r * 0.1, top.dx, top.dy),
      _line(2.6, 0.95),
    );
    canvas.drawLine(
      base - Offset(r * 0.4, 0),
      base + Offset(r * 0.4, 0),
      _line(2.4, 0.5),
    );
    void leaf(double y, double side, double length) {
      final start = Offset(c.dx + sway * (0.5 - y), c.dy + r * y);
      final tip = start + Offset(side * length, -length * 0.62 + sway * 0.4);
      final path = Path()
        ..moveTo(start.dx, start.dy)
        ..quadraticBezierTo(
          start.dx + side * length * 0.25,
          start.dy - length * 0.8,
          tip.dx,
          tip.dy,
        )
        ..quadraticBezierTo(
          start.dx + side * length * 0.8,
          start.dy + length * 0.1,
          start.dx,
          start.dy,
        );
      canvas.drawPath(path, _fill(0.4));
      canvas.drawPath(path, _line(2.2, 0.95));
    }

    leaf(0.28, -1, r * 0.46);
    leaf(0.06, 1, r * 0.52);
    leaf(-0.16, -1, r * 0.36);
    canvas.drawCircle(top, r * 0.09, _fill(0.95));
  }

  void _burst(Canvas canvas, Offset c, double r, double phase) {
    Path star(double radius) {
      final path = Path()..moveTo(c.dx, c.dy - radius);
      for (var i = 1; i <= 4; i++) {
        final a = i * math.pi / 2 - math.pi / 2;
        path.quadraticBezierTo(
          c.dx,
          c.dy,
          c.dx + radius * math.cos(a),
          c.dy + radius * math.sin(a),
        );
      }
      return path..close();
    }

    canvas.drawPath(star(r * (0.5 + 0.03 * math.sin(phase * 2))), _fill(0.95));
    for (var i = 0; i < 12; i++) {
      final a = i * math.pi / 6 + math.pi / 12;
      final reach = 0.08 * math.sin(phase * 2 + i);
      final direction = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(
        c + direction * r * 0.56,
        c + direction * r * (0.72 + (i.isEven ? 0.12 : 0) + reach),
        _line(2.4, i.isEven ? 0.9 : 0.5),
      );
    }
  }

  void _orbits(Canvas canvas, Offset c, double r, double phase) {
    for (var i = 0; i < 3; i++) {
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(i * math.pi / 3 + 0.3);
      final rx = r * 0.8;
      final ry = r * 0.3;
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: rx * 2, height: ry * 2),
        _line(2, 0.6),
      );
      final a = phase * (i.isEven ? 1 : -1) + i * 2.1;
      canvas.drawCircle(
        Offset(rx * math.cos(a), ry * math.sin(a)),
        r * 0.065,
        _fill(0.95),
      );
      canvas.restore();
    }
    canvas.drawCircle(c, r * 0.13, _fill(0.95));
  }

  @override
  bool shouldRepaint(covariant _HeroArtPainter old) =>
      category != old.category || color != old.color;
}
