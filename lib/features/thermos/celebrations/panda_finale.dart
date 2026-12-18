import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'celebration_context.dart';
import 'celebrations_g2_kit.dart';
import 'panda_moment.dart';

/// Painted behind the bottle so even the brightest rays leave the face clear.
void pandaRays(Canvas canvas, double t, bool chubby) {
  final p = ((t - PandaMoment.landing) / .68).clamp(0.0, 1.0);
  if (p <= 0 || p >= 1) return;
  final fade = math.sin(math.pi * math.sqrt(p));
  canvas.save();
  canvas.translate(340, chubby ? 176 : 151);
  canvas.rotate(.32 * p);
  final brush = Paint()
    ..shader = RadialGradient(
      colors: [
        const Color(0xfffffff5).withValues(alpha: fade),
        const Color(0xffffdf69).withValues(alpha: .68 * fade),
        const Color(0x00ffb53b),
      ],
      stops: const [0, .48, 1],
    ).createShader(const Rect.fromLTRB(-206, -206, 206, 206));
  for (var i = 0; i < 24; i++) {
    final w = i.isEven ? 15.0 : 5.0;
    canvas.drawPath(
      Path()
        ..moveTo(0, 0)
        ..lineTo(206, -w)
        ..lineTo(206, w)
        ..close(),
      brush,
    );
    canvas.rotate(math.pi / 12);
  }
  for (final lag in [0.0, .14]) {
    final phase = ((p - lag) / .64).clamp(0.0, 1.0);
    final strength = math.sin(phase * math.pi);
    final radius = 59 + 121 * Curves.easeOut.transform(phase);
    for (final width in [10.0, 2.0]) {
      canvas.drawCircle(
        Offset.zero,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..color = const Color(0xffffef99)
              .withValues(alpha: strength * (width == 2 ? .95 : .19)),
      );
    }
  }
  canvas.restore();
}

void pandaFinale(Canvas canvas, CelebrationContext c, G2 g) {
  // Stagger two bursts on either side, away from the eyes.
  for (final side in [-1, 1]) {
    final start = side < 0 ? .32 : .41;
    final center = Offset(340 + side * 115, side < 0 ? 139 : 110);
    for (var i = 0; i < 15; i++) {
      final p = c.span(start, start + .38 + .12 * c.rand(i, 32));
      if (p == 0 || p == 1) continue;
      final angle = i * g2Tau / 15 + side * .23;
      final length = 32 + 31 * c.rand(i, 65);
      Offset at(double time) =>
          center +
          Offset.fromDirection(
            angle,
            length * (1 - math.pow(1 - time, 3)).toDouble(),
          ) +
          Offset(0, 78 * time * time);
      final opacity = math.sin(p * math.pi);
      final color = [0xffdf69, 0xfffaf0, 0x6affdf, 0xff9d80][i % 4];
      final point = at(p);
      canvas.drawLine(
        at(math.max(0, p - .14)),
        point,
        g.s(color, 1.8, opacity * .82),
      );
      g.circle(point, 2.3, color, opacity);
      if (i % 3 == 0) g.sparkle(point, 7, color, opacity);
    }
  }
  final pop = Curves.easeOutBack.transform(c.span(.31, .47));
  if (pop <= 0) return;
  canvas.save();
  canvas.translate(340 + c.pose.dx, (c.chubby ? 91 : 77) + c.pose.dy);
  canvas.rotate(c.pose.rotation - .07);
  canvas.scale(g.u * pop);
  final crown = Path()
    ..moveTo(-25, 0)
    ..lineTo(-32, -27)
    ..lineTo(-13, -15)
    ..lineTo(0, -35)
    ..lineTo(13, -15)
    ..lineTo(32, -27)
    ..lineTo(25, 0)
    ..quadraticBezierTo(0, 5, -25, 0)
    ..close();
  canvas.drawPath(crown, g.s(0x954009, 3));
  canvas.drawPath(
    crown,
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          0xfffffc,
          0xffec89,
          0xffad17,
          0xfff4b7,
          0xe88709,
        ].map((v) => g.f(v).color).toList(),
      ).createShader(const Rect.fromLTRB(-32, -35, 32, 3)),
  );
  for (final x in [-32.0, 0.0, 32.0]) {
    final tip = Offset(x, x == 0 ? -35 : -27);
    g.circle(tip, 4.5, 0xc67b16);
    g.circle(tip, 3.4, 0xffe876);
    g.circle(tip - const Offset(1, 1), 1.6, 0xffffff);
  }
  canvas.drawPath(
    Path()
      ..moveTo(-25, -6)
      ..quadraticBezierTo(0, -2, 25, -6),
    g.s(0xb66504, 2),
  );
  final gem = Path()
    ..moveTo(0, -20)
    ..lineTo(7, -12)
    ..lineTo(0, -4)
    ..lineTo(-7, -12)
    ..close();
  canvas.drawPath(gem, g.s(0xfffee1, 3));
  canvas.drawPath(gem, g.f(0x009a86));
  g.circle(const Offset(-1, -15), 2, 0x99ffdc);
  g.sparkle(const Offset(20, -6), 6 + 3 * g.wave(2), 0xffffff);
  canvas.restore();
}
