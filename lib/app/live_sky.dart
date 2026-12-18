import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'scene_light.dart';

/// Sahnenin kendi 12 saniyelik döngüsünü paylaşır. Tüm konumlar ekran
/// koordinatlarında; termosu kaydırmak gökyüzünü taşımaz.
abstract final class LiveSky {
  static const gardens = {
    'panda',
    'tavsan',
    'sincap',
    'koala',
    'kaplan',
    'tilki',
    'kirpi',
    'ayi',
    'maymun',
    'rakun',
    'civciv',
    'geyik',
    'koyun',
    'limon',
    'yesilelma',
    'cilek',
    'kamp',
    'avokado',
    'kedi',
    'kopek',
  };
  static const open = {
    'klasik',
    'bulut',
    'penguen',
    'kardanadam',
    'boga',
    'inek',
    'deve',
    'zurafa',
    'fil',
    'aslan',
    'kaktus',
    'korsan',
    'fok',
    'tekboynuz',
  };
  static const dark = {'gece', 'kurt', 'baykus', 'astronot'};
  static bool supports(String id) =>
      gardens.contains(id) || open.contains(id) || dark.contains(id);

  static void paint(Canvas c, Size size, String id, double hour, double phase) {
    if (size.isEmpty || !supports(id)) return;
    final w = size.width, h = size.height;
    final unit = math.min(w / 393, h / 700);
    final night = dark.contains(id) ? 1.0 : SceneLight.night(hour);
    final a = phase * math.pi * 2;
    c.save();
    c.clipRect(Offset.zero & size);
    if (id != 'astronot') {
      for (var i = 0; i < 3; i++) {
        final scale = unit * [.78, 1.17, .93][i];
        final x =
            ((phase + [.19, .70, .44][i]) % 1) * (w + 190 * scale) - 95 * scale;
        final y = h * [.185, .255, .32][i] + unit * 4 * math.sin(a + i);
        c.save();
        c.translate(x, y);
        c.scale(scale);
        final light = Color.lerp(
          const Color(0xFFFFFFFF),
          const Color(0xFFFFD09E),
          SceneLight.dusk(hour),
        )!;
        final tint = Color.lerp(light, const Color(0xFFB6D4FF), night)!;
        final opacity = (.68 - .43 * night) * (i == 2 ? 0.68 : 1);
        final cloud = Path()
          ..moveTo(-82, 9)
          ..quadraticBezierTo(-78, -2, -55, 0)
          ..cubicTo(-49, -13, -41, -15, -30, -11)
          ..cubicTo(-17, -39, 14, -34, 21, -12)
          ..quadraticBezierTo(42, -20, 50, 0)
          ..quadraticBezierTo(74, -2, 82, 9)
          ..quadraticBezierTo(0, 22, -82, 9);
        c.drawPath(
          cloud,
          Paint()
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.8)
            ..shader = ui.Gradient.linear(
              const Offset(0, -28),
              const Offset(0, 16),
              [
                tint.withValues(alpha: opacity),
                tint.withValues(alpha: opacity * .68),
                tint.withValues(alpha: 0),
              ],
              [0, .68, 1],
            ),
        );
        c.restore();
      }
    }
    if (night > 0) _stars(c, size, unit, phase, night, id == 'klasik');
    if (gardens.contains(id)) {
      for (final right in [false, true]) {
        c.save();
        c.translate(right ? w : 0, h * (right ? 0.235 : .175));
        c.scale(right ? -unit : unit, unit);
        _branch(c, a + (right ? 1.9 : 0), night, id == 'panda');
        c.restore();
      }
      for (var i = 0; i < 3; i++) {
        final t = (phase * 2 + i / 3) % 1;
        final x = (52 + 24 * math.sin(t * 8 + i) + 35 * t) * unit;
        c.save();
        c.translate(i.isEven ? x : w - x, h * (.215 + .32 * t));
        c.rotate(.75 + 1.25 * math.sin(t * 10 + i));
        c.scale(.58, .6 * math.cos(t * 12 + i));
        _leaf(c, unit * 35, night, math.sin(math.pi * t) * .92, false);
        c.restore();
      }
    }
    c.restore();
  }

  static void _branch(Canvas c, double a, double night, bool bamboo) {
    c.translate(-9, 0);
    c.rotate(.33 + .13 * math.sin(2 * a) + .04 * math.sin(5 * a));
    final stem = Paint()
      ..color = Color.lerp(
        const Color(0xff66833a),
        const Color(0xff1e4756),
        night,
      )!
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke;
    c.drawPath(
      Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(41, -10, 86, 10),
      stem,
    );
    for (var i = 0; i < 7; i++) {
      final t = (i + 1) / 8;
      c.save();
      c.translate(85 * t, 30 * t * t - 20 * t);
      c.rotate(
        (i.isEven ? 1.02 : -.82) + .30 * t + .23 * math.sin(3 * a - i * .73),
      );
      c.scale(1, .91 + .09 * math.cos(4 * a + i));
      _leaf(c, 35 + 11 * math.sin(i * 1.3), night, .9, bamboo);
      c.restore();
    }
  }

  static void _leaf(
    Canvas c,
    double length,
    double night,
    double opacity,
    bool bamboo,
  ) {
    final width = length * (bamboo ? 0.19 : .32);
    final end = Offset(length, length * .18);
    final leaf = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(length * .48, -width, end.dx, end.dy)
      ..quadraticBezierTo(length * .55, width, 0, 0);
    Color shade(int day, int moon) =>
        Color.lerp(Color(day), Color(moon), night)!.withValues(alpha: opacity);
    c.drawPath(
      leaf,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          end,
          [
            shade(0xff3d742f, 0xff12374b),
            shade(0xff8bbb36, 0xff246465),
            shade(0xffdcea78, 0xff61958a),
          ],
          [0, .63, 1],
        ),
    );
    c.drawPath(
      Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(length * .5, -1, end.dx, end.dy),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = .72
        ..color = shade(0xffdfef86, 0xff629190),
    );
  }

  static void _stars(
    Canvas c,
    Size size,
    double unit,
    double phase,
    double night,
    bool lake,
  ) {
    final w = size.width, h = size.height;
    final paint = Paint();
    if (!lake) {
      for (var i = 0; i < 32; i++) {
        final p = Offset(
          w * ((i * 53) % 97) / 97,
          h * (.08 + .24 * ((i * 31) % 61) / 61),
        );
        final k = .5 + .5 * math.sin(phase * math.pi * 2 * (2 + i % 3) + i);
        c.drawCircle(
          p,
          unit * (.55 + 1.15 * k),
          paint..color = Colors.white.withValues(alpha: night * (.2 + .75 * k)),
        );
      }
    }
    for (final right in [true, false]) {
      final t = (phase - (right ? 0.035 : .55)) / .135;
      if (t <= 0 || t >= 1) continue;
      final k = math.sin(t * math.pi) * night;
      final start = Offset(w * (right ? 0.98 : .05), h * (right ? 0.15 : .17));
      final delta = Offset(w * (right ? -.35 : .32), h * .135);
      final head = start + delta * t, tail = head - delta * math.min(.53, t);
      final color = Color.lerp(
        const Color(0xff9fe7ff),
        const Color(0xfffff3cd),
        t,
      )!;
      final path = Path()
        ..moveTo(tail.dx, tail.dy)
        ..lineTo(head.dx, head.dy - unit * 1.7)
        ..lineTo(head.dx, head.dy + unit * 1.7)
        ..close();
      c.drawPath(
        path,
        Paint()
          ..shader = ui.Gradient.linear(tail, head, [
            color.withValues(alpha: 0),
            Colors.white.withValues(alpha: k),
          ]),
      );
      c.drawCircle(
        head,
        unit * 12,
        Paint()
          ..shader = ui.Gradient.radial(head, unit * 12, [
            color.withValues(alpha: k * .86),
            color.withValues(alpha: 0),
          ]),
      );
      c.drawCircle(
        head,
        unit * 2.3,
        paint..color = Colors.white.withValues(alpha: k),
      );
    }
  }
}
