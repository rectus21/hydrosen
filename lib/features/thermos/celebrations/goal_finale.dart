import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../thermos_theme.dart';
import 'scene_motifs.dart';

const _gold = Color(0xffffc34f);
const _ivory = Color(0xfffff8d6);

void _spark(Canvas c, Offset at, double r, Color color) {
  c.save();
  c.translate(at.dx, at.dy);
  final path = Path()..moveTo(0, -r);
  for (var i = 0; i < 4; i++) {
    final a = i * math.pi / 2;
    path.quadraticBezierTo(
      .15 * r * (math.cos(a) + math.sin(a)),
      .15 * r * (math.sin(a) - math.cos(a)),
      r * math.cos(a),
      r * math.sin(a),
    );
  }
  c.drawPath(path, Paint()..color = color);
  c.restore();
}

/// ThermosPainter design coordinates. The character masks the middle of the burst.
void drawGoalLight(Canvas c, ThermosTheme theme, bool night, double t) {
  if (t <= 0 || t >= 1) return;
  final accent = sceneAccent(theme, night);
  final light = night ? Color.lerp(accent, Colors.white, .42)! : _ivory;
  final beat = theme.id == 'panda' ? .32 : .20;
  final u = ((t - beat) / (1 - beat)).clamp(0.0, 1.0);
  const origin = Offset(340, 161);
  final p = Paint();
  for (final side in [-1, 1]) {
    Offset point(double v) => Offset(
      340 + side * (54 + 88 * math.sin(v * math.pi * .89)),
      452 - 350 * v,
    );
    final head = (t / beat).clamp(0.0, 1.0);
    final tail = ((t / beat) - .54).clamp(0.0, 1.0);
    if (tail >= head) continue;
    for (int j = 0; j < 30; j++) {
      final v = tail + (head - tail) * j / 30;
      final a = (j + 1) / 30 * (1 - tail);
      c.drawLine(
        point(v),
        point(v + (head - tail) / 30),
        p
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 6 * a
          ..color = light.withValues(alpha: a),
      );
      if (j % 6 == 0) {
        _spark(
          c,
          point(v) + Offset(side * 12.0, 0),
          5 * a,
          _gold.withValues(alpha: a),
        );
      }
    }
    _spark(c, point(head), 13 * (1 - tail), Colors.white);
  }
  if (u == 0) return;
  final power = math.sin(math.pi * math.sqrt(u));
  c.save();
  c.translate(origin.dx, origin.dy);
  final r = 110 + 95 * Curves.easeOut.transform(u);
  final area = Rect.fromCircle(center: Offset.zero, radius: r);
  c.drawCircle(
    Offset.zero,
    r,
    Paint()
      ..shader = RadialGradient(
        colors: [
          light.withValues(alpha: .87 * power),
          accent.withValues(alpha: .38 * power),
          accent.withValues(alpha: 0),
        ],
      ).createShader(area),
  );
  c.rotate(.42 * u);
  final rays = Path();
  for (int i = 0; i < 24; i++) {
    final a = i * math.pi / 12;
    final reach = i.isEven ? r : r * .77;
    rays.moveTo(0, 0);
    for (final delta in [-.054, .054]) {
      rays.lineTo(reach * math.cos(a + delta), reach * math.sin(a + delta));
    }
    rays.close();
    final d = reach * (.65 + .35 * u);
    _spark(
      c,
      Offset(d * math.cos(a), d * math.sin(a)),
      (6 + 4 * math.cos(16 * u + i)) * power,
      (i % 3 == 0 ? _gold : light).withValues(alpha: power),
    );
  }
  c.drawPath(
    rays,
    Paint()
      ..shader = RadialGradient(
        colors: [
          light.withValues(alpha: .78 * power),
          light.withValues(alpha: 0),
        ],
      ).createShader(area),
  );
  for (final delay in [0.0, .22]) {
    final v = ((u - delay) / .6).clamp(0.0, 1.0);
    if (v > 0 && v < 1) {
      c.drawCircle(
        Offset.zero,
        52 + 146 * Curves.easeOut.transform(v),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3 * (1 - v)
          ..color = light.withValues(alpha: .85 * (1 - v)),
      );
    }
  }
  c.restore();
}

class GoalRibbon extends StatelessWidget {
  const GoalRibbon({
    super.key,
    required this.phase,
    required this.night,
    required this.theme,
    required this.text,
  });
  final double phase;
  final bool night;
  final ThermosTheme theme;
  final String text;

  @override
  Widget build(BuildContext context) {
    final accent = theme.id == 'panda'
        ? const Color(0xff209770)
        : sceneAccent(theme, night);
    final ink = Color.lerp(const Color(0xff071c32), accent, .22)!;
    return Semantics(
      liveRegion: true,
      child: SizedBox(
        width: 248,
        height: 94,
        child: CustomPaint(
          painter: _RibbonArt(accent, night, phase),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(26, 41, 26, 9),
            child: Center(
              child: Text(
                text,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                  height: 1.15,
                  color: night ? _ivory : ink,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RibbonArt extends CustomPainter {
  const _RibbonArt(this.accent, this.night, this.t);
  final Color accent;
  final bool night;
  final double t;

  @override
  void paint(Canvas c, Size size) {
    c.save();
    c.translate(size.width / 2, 0);
    final w = size.width / 2 - 17;
    final deep = Color.lerp(const Color(0xff07192d), accent, .36)!;
    final edge = Paint()
      ..color = _gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeJoin = StrokeJoin.round;
    for (final side in [-1.0, 1.0]) {
      c.save();
      c.scale(side, 1);
      final fold = Path()
        ..moveTo(w - 16, 48)
        ..lineTo(w + 16, 43)
        ..lineTo(w + 7, 65)
        ..lineTo(w + 16, 87)
        ..lineTo(w - 22, 83)
        ..close();
      c.drawPath(fold, Paint()..color = deep);
      c.drawPath(fold, edge);
      c.restore();
    }
    final rect = Rect.fromLTRB(-w, 35, w, 89);
    final plate = RRect.fromRectAndRadius(rect, const Radius.circular(14));
    c.drawShadow(Path()..addRRect(plate), Colors.black54, 6, false);
    c.drawRRect(
      plate,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: night
              ? [deep, const Color(0xff0a1d34)]
              : [Colors.white, _ivory],
        ).createShader(rect),
    );
    c.drawRRect(plate, edge);
    c.drawRRect(
      plate.deflate(3),
      Paint()
        ..style = PaintingStyle.stroke
        ..color = accent.withValues(alpha: .35),
    );
    c.save();
    c.clipRRect(plate);
    final x = w * (5 * t - 2.3);
    c.drawLine(
      Offset(x + 15, 34),
      Offset(x - 15, 90),
      Paint()
        ..strokeWidth = 20
        ..color = Colors.white.withValues(alpha: night ? .13 : .65),
    );
    c.restore();
    c.translate(0, 22);
    for (final side in [-1.0, 1.0]) {
      c.save();
      c.scale(side, 1);
      for (int i = 0; i < 3; i++) {
        final y = 11.0 + i * 5;
        final wing = Path()
          ..moveTo(14, y - 7)
          ..lineTo(48 - i * 7.0, y - 12)
          ..quadraticBezierTo(44 - i * 7.0, y - 4, 37 - i * 7.0, y - 3)
          ..lineTo(16, y)
          ..close();
        c.drawPath(wing, Paint()..color = i == 0 ? _ivory : _gold);
        c.drawPath(
          wing,
          Paint()
            ..style = PaintingStyle.stroke
            ..color = const Color(0xffd69432),
        );
      }
      _spark(c, Offset(55, 3 + 4 * math.sin(t * 12)), 6, _ivory);
      c.restore();
    }
    const coin = Rect.fromLTWH(-21, -21, 42, 42);
    c.drawCircle(
      Offset.zero,
      21,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_gold, _ivory, _gold, Color(0xffb26914)],
        ).createShader(coin),
    );
    c.drawCircle(
      Offset.zero,
      17,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [accent, deep],
        ).createShader(coin),
    );
    final drop = Path()
      ..moveTo(0, -13)
      ..cubicTo(3, -9, 10, -2, 10, 3)
      ..arcToPoint(const Offset(-10, 3), radius: const Radius.circular(10))
      ..cubicTo(-10, -2, -3, -9, 0, -13);
    c.drawPath(drop, Paint()..color = _ivory);
    final check = Path()
      ..moveTo(-5, 3)
      ..lineTo(-1, 7)
      ..lineTo(6, 0);
    c.drawPath(
      check,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = deep,
    );
    _spark(c, const Offset(14, -14), 7 + 4 * math.sin(17 * t), Colors.white);
    c.restore();
  }

  @override
  bool shouldRepaint(_RibbonArt old) =>
      old.t != t || old.night != night || old.accent != accent;
}
