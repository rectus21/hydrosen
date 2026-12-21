import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';

import '../domain/weather.dart';
import 'scene_light.dart';

/// Uses the scene clock. Rain and snow wrap outside the visible area.
abstract final class WeatherSky {
  static double _rand(int i, int seed) {
    final n = math.sin(i * 17.31 + seed * 53.1) * 3751.7;
    return n - n.floor();
  }

  static void paint(
    Canvas c,
    Size size,
    SkyWeather sky,
    double hour,
    double phase, {
    bool sheltered = false,
  }) {
    if (size.isEmpty) return;
    final w = size.width, h = size.height;
    final rect = Offset.zero & size;
    final night = SceneLight.night(hour);
    final angle = phase * 2 * math.pi;
    final snow = sky == SkyWeather.snow;
    final storm = sky == SkyWeather.storm;
    final fog = sky == SkyWeather.fog;
    final wet = sky == SkyWeather.rain || storm;
    c.save();
    c.clipRect(rect);
    if (sky == SkyWeather.clear) {
      final origin = Offset(w * (.74 + .08 * math.sin(angle)), .07 * h);
      final glow = Color.lerp(
        const Color(0xffffe59c),
        const Color(0xffb8eaff),
        night,
      )!;
      c.drawRect(
        rect,
        Paint()
          ..shader = ui.Gradient.radial(origin, w * .87, [
            glow.withValues(alpha: .38),
            glow.withValues(alpha: 0),
          ]),
      );
      if (!sheltered) {
        for (int i = 0; i < 4; i++) {
          final x = origin.dx - w * (.2 + .25 * i);
          final ray = Path()
            ..moveTo(origin.dx - 4, origin.dy)
            ..lineTo(x, .8 * h)
            ..lineTo(x + w * (i.isEven ? .09 : .18), .8 * h)
            ..lineTo(origin.dx + 6, origin.dy)
            ..close();
          c.drawPath(
            ray,
            Paint()
              ..shader = ui.Gradient.linear(origin, Offset(x, .7 * h), [
                glow.withValues(alpha: .18),
                glow.withValues(alpha: 0),
              ]),
          );
        }
      }
      c.restore();
      return;
    }
    final top = storm
        ? 0xaa162843
        : wet
        ? 0x93426582
        : snow
        ? 0x8eb4d8f7
        : fog
        ? 0x827d9caa
        : 0x79547696;
    c.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(0, h),
          [
            Color(top),
            Color(snow ? 0x3db9dffc : 0x30365779),
            const Color(0x10172d43),
          ],
          [0, .55, 1],
        ),
    );
    // A soft bank of mist, with no flashes even in storm mode.
    for (int i = 0; i < (fog ? 8 : 4); i++) {
      final x = w * (.5 + .62 * math.cos(angle + i * 2.4));
      final y =
          h * (.04 + i * (fog ? .115 : .065) + .035 * math.sin(angle + i));
      final tint = Color.lerp(
        const Color(0xffeef8ff),
        const Color(0xff9cbbd6),
        night,
      )!;
      c.save();
      c.translate(x, y);
      c.scale(1, fog ? .28 : .39);
      c.drawCircle(
        Offset.zero,
        w * .85,
        Paint()
          ..shader = ui.Gradient.radial(Offset.zero, w * .85, [
            tint.withValues(
              alpha: fog
                  ? .39
                  : wet
                  ? .16
                  : .30,
            ),
            tint.withValues(alpha: 0),
          ]),
      );
      c.restore();
    }
    if (!sheltered && (snow || wet)) {
      final p = Paint()..strokeCap = StrokeCap.round;
      final count = snow
          ? 82
          : storm
          ? 148
          : 108;
      for (int i = 0; i < count; i++) {
        final z = _rand(i, 1);
        final cycles = snow ? 1 + i % 2 : (storm ? 10 : 7) + i % 5;
        final k = (_rand(i, 2) + phase * cycles) % 1;
        final sway = math.sin(angle * 2 + i + 4 * k);
        final drift = snow ? 22 * sway : (storm ? -.27 : -.11) * h * k;
        final x = (_rand(i, 3) * (w + 60) + drift) % (w + 60) - 30;
        final y = k * (h + 80) - 40;
        final o = Offset(x, y);
        p.color = Color(snow ? 0xffffffff : 0xffd2f4ff)
            .withValues(alpha: .23 + .60 * z);
        if (snow) {
          final r = 1 + z * z * 3.1;
          if (z > .8) {
            c.drawCircle(o, r * 1.9, Paint()..color = const Color(0x34ffffff));
          }
          c.drawCircle(o, r, p);
        } else {
          final len = 7 + z * 18;
          p.strokeWidth = .7 + z * 1.35;
          c.drawLine(o, o + Offset((storm ? -.27 : -.11) * len, len), p);
        }
      }
    }
    c.restore();
  }
}
