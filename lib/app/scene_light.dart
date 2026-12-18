import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Yerel saatten hesaplanan ışık. Konum ya da ağ gerekmez.
class SceneLight extends InheritedWidget {
  const SceneLight({required this.hour, required super.child, super.key});
  final double hour;
  static SceneLight? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SceneLight>();

  static double at(DateTime local) => local.hour + local.minute / 60;

  @override
  bool updateShouldNotify(SceneLight oldWidget) => oldWidget.hour != hour;

  static double _fade(double x) {
    final t = x.clamp(0.0, 1.0);
    return t * t * (3 - 2 * t);
  }

  static double night(double h) => 1 - _fade((h - 5) / 2) + _fade((h - 19) / 2);
  static double dawn(double h) => _fade((h - 5) / 2) * (1 - _fade((h - 7) / 3));
  static double dusk(double h) =>
      _fade((h - 16) / 3) * (1 - _fade((h - 19) / 2));
  static bool isNight(BuildContext context) =>
      night(of(context)?.hour ?? 12) >= .55;
}

/// Yalnız arka plana uygulanır. Termos, yazılar ve kapak kendi renklerini korur.
void paintSceneLight(
  Canvas canvas,
  Size size,
  double hour,
  double phase, {
  required bool lake,
}) {
  final night = SceneLight.night(hour),
      dawn = SceneLight.dawn(hour),
      dusk = SceneLight.dusk(hour);
  final w = size.width, h = size.height;
  if (size.isEmpty) return;
  final t = phase * 2 * math.pi;
  final horizon = math.max(h, w * 2.16) * .31;
  final rect = Offset.zero & size;
  final paint = Paint();
  canvas.save();
  canvas.clipRect(rect);
  void tint(double amount, List<Color> colors) {
    if (amount <= 0) return;
    paint.shader = ui.Gradient.linear(
      Offset.zero,
      Offset(0, math.max(h, horizon * 2.6)),
      [
        for (final c in colors)
          c.withValues(alpha: c.a * amount * (lake ? 1 : .61)),
      ],
      const [0, .155, .31, .50, 1],
    );
    canvas.drawRect(rect, paint);
  }

  tint(dawn, const [
    Color(0x886147AD),
    Color(0xA9FFAC99),
    Color(0x85FFD486),
    Color(0x50F6BABC),
    Color(0x34605AC4),
  ]);
  tint(dusk, const [
    Color(0xD329195F),
    Color(0xADBB427F),
    Color(0xB8FF853D),
    Color(0xA189497E),
    Color(0xB120184C),
  ]);
  tint(night, const [
    Color(0xF0030B2D),
    Color(0xE1132254),
    Color(0xB82B3576),
    Color(0xD2072857),
    Color(0xE303102F),
  ]);
  if (!lake) {
    canvas.restore();
    return;
  }
  final span = math.min(w, h * .62);
  void glow(Offset pos, double r, Color c, double opacity) {
    if (opacity <= 0) return;
    paint.shader = ui.Gradient.radial(pos, r, [
      c.withValues(alpha: opacity),
      c.withValues(alpha: 0),
    ]);
    canvas.drawCircle(pos, r, paint);
  }

  final moon = Offset(w * .77, horizon * .45);
  final sun = Offset(w * .69, horizon * .81);
  glow(sun, span * .5, const Color(0xFFFFCA65), .52 * (dawn + dusk));
  glow(sun, span * .21, const Color(0xFFFFF7BF), .78 * (dawn + dusk));
  if (night > 0) {
    final star = Paint();
    for (int i = 0; i < 65; i++) {
      final pos = Offset(
        w * ((i * 71) % 103) / 103,
        horizon * (.035 + .62 * ((i * i * 11 + 7 * i) % 137) / 137),
      );
      final k = .5 + .5 * math.sin(t * (1 + i % 3) + i * 1.34);
      star.color = Colors.white.withValues(alpha: night * (.27 + .65 * k));
      canvas.drawCircle(pos, .4 + (i % 5) * .18, star);
      if (i % 11 == 0) {
        final a = 1.5 + 2 * k;
        canvas.drawLine(pos - Offset(0, a), pos + Offset(0, a), star);
        canvas.drawLine(pos - Offset(a * .7, 0), pos + Offset(a * .7, 0), star);
      }
    }
    final r = span * .042;
    glow(moon, r * 4, const Color(0xFFB3DFFF), night * .39);
    final crescent = Path.combine(
      PathOperation.difference,
      Path()..addOval(Rect.fromCircle(center: moon, radius: r)),
      Path()..addOval(
        Rect.fromCircle(
          center: moon + Offset(-r * .39, -r * .3),
          radius: r * .93,
        ),
      ),
    );
    canvas.drawPath(
      crescent,
      Paint()..color = const Color(0xFFFFF7D5).withValues(alpha: night),
    );
  }
  final reflection = Color.lerp(
    const Color(0xFFFFE7A0),
    const Color(0xFFBAEDFF),
    night,
  )!;
  final x = ui.lerpDouble(sun.dx, moon.dx, night)!;
  final shimmer = Paint()..strokeCap = StrokeCap.round;
  for (var i = 0; i < 36; i++) {
    final u = i / 36;
    final wave = math.sin(t * (i % 3 + 1) + i * 3.7);
    final y = horizon + span * (.025 + u * .55) + wave * 1.5;
    final center = x + span * (.02 + .09 * u) * math.sin(i * 15.2 + t);
    final dx = span * (.008 + .054 * u) * (.9 + wave * .55);
    shimmer
      ..strokeWidth = .8 + u
      ..color = reflection.withValues(
        alpha:
            (.12 + .38 * (dawn + dusk + night)) * (1 - u) * (.75 + wave * .25),
      );
    canvas.drawLine(Offset(center - dx, y), Offset(center + dx, y), shimmer);
  }
  canvas.restore();
}
