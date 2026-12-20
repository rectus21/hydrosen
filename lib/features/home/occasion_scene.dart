import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/occasion.dart';

class OccasionScene extends StatefulWidget {
  const OccasionScene(this.event, {super.key});
  final Occasion event;
  @override
  State<OccasionScene> createState() => _OccasionSceneState();
}

class _OccasionSceneState extends State<OccasionScene>
    with SingleTickerProviderStateMixin {
  late final clock = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
  );
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      clock.stop();
      clock.value = .35;
    } else if (!clock.isAnimating) {
      clock.repeat();
    }
  }

  @override
  void dispose() {
    clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: RepaintBoundary(
      child: CustomPaint(
        painter: _Festival(widget.event, clock),
        size: Size.infinite,
      ),
    ),
  );
}

class _Festival extends CustomPainter {
  _Festival(this.event, this.clock) : super(repaint: clock);
  final Occasion event;
  final Animation<double> clock;
  static const tau = math.pi * 2;
  static const party = [
    Color(0xffff577e),
    Color(0xffffbe2f),
    Color(0xff29c7dc),
    Color(0xff9967ed),
    Color(0xfffb7242),
  ];
  static const white = Colors.white;
  @override
  bool shouldRepaint(_Festival old) => old.event != event || old.clock != clock;

  @override
  void paint(Canvas c, Size size) {
    if (size.isEmpty) return;
    final w = size.width, h = size.height, t = clock.value, phase = t * tau;
    final unit = math.min(w / 390, h / 760).clamp(.44, 1.35);
    final p = Paint();
    void dot(Offset o, double r, Color color) =>
        c.drawCircle(o, r, p..color = color);
    void line(Offset a, Offset b, Color ink, double width) => c.drawLine(
      a,
      b,
      Paint()
        ..color = ink
        ..strokeCap = StrokeCap.round
        ..strokeWidth = width,
    );
    void glow(Offset o, double r, Color color) {
      final rect = Rect.fromCircle(center: o, radius: r);
      c.drawCircle(
        o,
        r,
        Paint()
          ..shader = RadialGradient(colors: [color, color.withAlpha(0)])
              .createShader(rect),
      );
    }

    void oval(Rect r, Color color) => c.drawOval(
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-.36, -.48),
          radius: .81,
          colors: [
            Color.lerp(color, white, .56)!,
            color,
            Color.lerp(color, const Color(0xff42134a), .27)!,
          ],
        ).createShader(r),
    );
    void snow(double r) {
      for (int i = 0; i < 6; i++) {
        line(Offset.zero, Offset(0, -r), white, 1.8);
        for (final s in [-1, 1]) {
          line(Offset(0, -r * .48), Offset(s * r * .24, -r * .76), white, 1.45);
        }
        c.rotate(tau / 6);
      }
    }

    void flower() {
      for (int j = 0; j < 5; j++) {
        oval(const Rect.fromLTWH(-5, -13, 10, 14), const Color(0xffff93ba));
        c.rotate(tau / 5);
      }
      dot(Offset.zero, 3.3, const Color(0xffffcc54));
      dot(const Offset(-1, -1), 1, white);
    }

    c.save();
    c.clipRect(Offset.zero & size);
    final tint = switch (event) {
      Occasion.birthday => const Color(0xfffd91c8),
      Occasion.newYear => const Color(0xff231055),
      Occasion.spring => const Color(0xffff80a7),
      Occasion.autumn => const Color(0xffef7a26),
      Occasion.summer => const Color(0xff39e4ed),
      _ => const Color(0xff95cbff),
    };
    final sky = Offset.zero & size;
    c.drawRect(
      sky,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            tint.withAlpha(event == Occasion.newYear ? 185 : 85),
            tint.withAlpha(0),
          ],
          stops: const [0, .55],
        ).createShader(sky),
    );
    if (event == Occasion.birthday || event == Occasion.newYear) {
      Offset cord(double f) =>
          Offset(w * f, h * .045 + unit * 47 * math.sin(f * math.pi));
      final string = Path()..moveTo(0, cord(0).dy);
      for (int i = 1; i <= 40; i++) {
        final a = cord(i / 40);
        string.lineTo(a.dx, a.dy);
      }
      c.drawPath(
        string,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = unit * 2
          ..color = const Color(0xcc76501e),
      );
      for (int i = 0; i < 13; i++) {
        final o = cord((i + .5) / 13);
        c.save();
        c.translate(o.dx, o.dy);
        c.scale(unit);
        c.rotate(.32 * math.cos(i * .25) + .08 * math.sin(phase * 3 + i));
        if (event == Occasion.birthday) {
          c.drawPath(
            Path()
              ..moveTo(-11, 0)
              ..lineTo(11, 0)
              ..lineTo(0, 24)
              ..close(),
            p..color = party[i % 5],
          );
          line(
            const Offset(-5, 4),
            const Offset(5, 4),
            white.withAlpha(170),
            1.5,
          );
        } else {
          final color = i.isEven
              ? const Color(0xffffcf56)
              : const Color(0xffff8386);
          line(Offset.zero, const Offset(0, 7), const Color(0xff62454d), 4);
          glow(const Offset(0, 11), 21 + 6 * math.sin(phase * 5 + i), color);
          oval(const Rect.fromLTWH(-5, 5, 10, 14), color);
          dot(const Offset(-1, 10), 2.5, white);
        }
        c.restore();
      }
    }
    for (int side = 0; side < 2; side++) {
      final sign = side == 0 ? 1 : -1;
      final edge = side == 0 ? 0.0 : w;
      if (event == Occasion.birthday) {
        for (int i = 0; i < 3; i++) {
          final x =
              edge +
              sign * (i == 1 ? 63 : 20) * unit +
              5 * math.sin(phase * 2 + i);
          final y =
              h * (.235 + i * .078 + side * .043) +
              unit * 9 * math.sin(phase * 3 + side + i);
          c.save();
          c.translate(x, y);
          c.scale(unit);
          c.rotate(sign * .13 * math.sin(phase * 2 + i));
          final color = party[(side * 3 + i) % 5];
          c.drawPath(
            Path()
              ..moveTo(0, 31)
              ..cubicTo(-20, 62, 22, 82, 0, 128),
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.7
              ..color = white.withAlpha(210),
          );
          c.drawPath(
            Path()
              ..moveTo(0, 28)
              ..lineTo(-5, 37)
              ..lineTo(5, 37)
              ..close(),
            p..color = color,
          );
          oval(const Rect.fromLTWH(-25, -33, 50, 65), color);
          c.drawOval(
            const Rect.fromLTWH(-16, -22, 7, 13),
            p..color = white.withAlpha(205),
          );
          dot(const Offset(-12, -5), 2.5, white);
          c.restore();
        }
      }
      if (event == Occasion.newYear) {
        for (int j = 0; j < 2; j++) {
          final q = (t * 4 + side * .32 + j * .5) % 1;
          final o = Offset(
            edge + sign * w * (.14 + .04 * j),
            h * (.23 + j * .21),
          );
          final color = j == 0
              ? const Color(0xffffd567)
              : const Color(0xffff84ad);
          glow(o, unit * 64, color.withAlpha((100 * (1 - q)).round()));
          for (int k = 0; k < 22; k++) {
            final d = Offset.fromDirection(
              k * tau / 22,
              unit * (k.isEven ? 72 : 48),
            );
            final end = o + d * math.sqrt(q) + Offset(0, unit * 24 * q * q);
            line(
              end - d * .16 * (1 - q),
              end,
              color.withAlpha((255 * (1 - q)).round()),
              2.5 * unit,
            );
            dot(end, unit * 2.2 * (1 - q), white);
          }
        }
      }
      if (event == Occasion.spring) {
        c.save();
        c.translate(edge, h * .155);
        c.scale(unit * sign, unit);
        c.rotate(.045 * math.sin(phase * 2 + side));
        c.drawPath(
          Path()
            ..moveTo(0, 0)
            ..quadraticBezierTo(53, 10, 79, 67),
          Paint()
            ..color = const Color(0xff984c58)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4,
        );
        for (int i = 0; i < 8; i++) {
          c.save();
          c.translate(i * 10 + 4, i * i * 1.15 + (i.isEven ? 14 : -4));
          c.scale(i.isEven ? 1.4 : .85);
          flower();
          c.restore();
        }
        c.restore();
      }
    }
    if (event == Occasion.summer) {
      final o = Offset(.82 * w, .19 * h);
      glow(o, 100 * unit, const Color(0xffffef76));
      for (int i = 0; i < 12; i++) {
        final d = Offset.fromDirection(i * tau / 12 + phase);
        line(
          o + d * 32 * unit,
          o + d * 41 * unit,
          const Color(0xffffcf39),
          4 * unit,
        );
      }
      dot(o, 25 * unit, const Color(0xffffcf39));
      dot(o, 21 * unit, const Color(0xffffed80));
    }
    for (int i = 0; i < 48; i++) {
      final u = (i * .618 + t * (i % 3 + 1)) % 1;
      final x =
          (i.isEven ? 0 : w) +
          (i.isEven ? 1 : -1) *
              (w * (.02 + .255 * ((i * .371) % 1)) +
                  unit * 12 * math.sin(phase * 2 + i));
      final y = (event == Occasion.summer ? 1 - u : u) * (h + 60) - 30;
      c.save();
      c.translate(x, y);
      c.scale(unit * (.45 + .55 * ((i * .683) % 1)));
      c.rotate(phase * (i % 3 + 1) + i);
      switch (event) {
        case Occasion.spring:
          oval(const Rect.fromLTWH(-5, -9, 10, 18), const Color(0xffffa1c3));
        case Occasion.summer:
          final r = 5.0 + i % 13;
          c.drawCircle(
            Offset.zero,
            r,
            Paint()..color = const Color(0x3693edff),
          );
          c.drawCircle(
            Offset.zero,
            r,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.5
              ..color = white.withAlpha(175),
          );
          dot(Offset(-r * .45, -r * .4), r * .22, white);
        case Occasion.autumn:
          final leaf = Path()
            ..moveTo(0, -17)
            ..lineTo(4, -7)
            ..lineTo(11, -11)
            ..lineTo(9, -2)
            ..lineTo(16, -3)
            ..lineTo(10, 6)
            ..lineTo(12, 9)
            ..lineTo(1, 11);
          final half = leaf.getBounds();
          c.drawPath(
            leaf
              ..lineTo(-12, 9)
              ..lineTo(-10, 6)
              ..lineTo(-16, -3)
              ..lineTo(-9, -2)
              ..lineTo(-11, -11)
              ..lineTo(-4, -7)
              ..close(),
            Paint()
              ..shader = LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xffffcf38),
                  i.isEven ? const Color(0xffbe3423) : const Color(0xffff7722),
                ],
              ).createShader(half),
          );
          line(
            const Offset(0, -9),
            const Offset(0, 16),
            const Color(0xffb85821),
            1.6,
          );
        case Occasion.birthday:
          c.drawRRect(
            RRect.fromRectAndRadius(
              const Rect.fromLTWH(-3, -7, 6, 14),
              const Radius.circular(2),
            ),
            p..color = party[i % 5],
          );
        case Occasion.winter:
          if (i % 3 == 0) {
            glow(Offset.zero, 22, const Color(0xff77b4eb));
            snow(13);
          } else {
            dot(Offset.zero, 4, white);
          }
        case Occasion.newYear:
          glow(Offset.zero, 9, const Color(0xffffb51c));
          dot(Offset.zero, 2.8, white);
        default:
          break;
      }
      c.restore();
    }
    c.restore();
  }
}
