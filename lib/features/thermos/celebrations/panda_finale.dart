import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'celebration_context.dart';
import 'celebrations_g2_kit.dart';

void pandaForest(Canvas canvas, CelebrationContext c, G2 g) {
  final night = c.painter.night;
  for (final side in [-1, 1]) {
    // Each bamboo node unfolds its own pair of leaves.
    if (!night) {
      canvas.save();
      canvas.translate(340 + side * 157, 475);
      canvas.scale(-side.toDouble(), 1);
      canvas.rotate(.08 + .035 * g.wave(.55, side.toDouble()));
      final height =
          363 * Curves.easeOutCubic.transform(c.span(side < 0 ? .02 : .1, .64));
      for (var i = 0; i < 6; i++) {
        final length = (height - i * 61).clamp(0.0, 61.0);
        if (length <= 0) break;
        final node = Offset(0, -61.0 * i);
        final end = node - Offset(0, length);
        g.line(node, end, 14, 0x34754D);
        g.line(node, end, 11, 0x81BA4D);
        g.line(
          node + const Offset(3, 0),
          end + const Offset(3, 0),
          3,
          0xD9EC86,
        );
        g.line(
          node - const Offset(7, 0),
          node + const Offset(7, 0),
          4,
          0x2F6742,
        );
        g.line(
          node - const Offset(6, 2),
          node + const Offset(6, -2),
          2,
          0xDEF292,
        );
        final spread = length / 61;
        for (var j = 0; j < 3; j++) {
          final a = -1.12 + j * .62 + .17 * g.wave(.86, i + j.toDouble());
          final r = (j == 1 ? 29 : 19) * spread;
          g.leaf(
            node + Offset.fromDirection(a, r),
            r,
            a,
            [0x317B43, 0x5CA53D, 0xACC944][j],
            0xD6EF84,
          );
        }
      }
      g.leaf(Offset(0, -height - 12), 16, -1.5, 0x97CD4D, 0x458742);
      canvas.restore();
    }
    final count = c.looping ? 6 : (night ? 26 : 10);
    for (var i = 0; i < count; i++) {
      final seed = i + (side + 1) * 17;
      final p = (c.rand(seed, 4) + (c.looping ? c.loop : c.t * .83)) % 1;
      final a = math.sin(p * math.pi);
      final x =
          340 + side * (89 + 70 * c.rand(seed, 3) + 14 * math.sin(p * 8 + i));
      final point = Offset(x, night ? 454 - 409 * p : 62 + 352 * p);
      if (night) {
        final k = c.looping
            ? (.38 + .2 * math.sin(g2Tau * c.loop + i)) * a
            : (.64 + .36 * g.wave(1.1, i.toDouble())) * a;
        final r = 6 + 12 * c.rand(seed, 8);
        final color = i % 3 == 0 ? 0x82FFDC : 0xFFF689;
        canvas.drawCircle(
          point,
          r,
          Paint()
            ..shader = RadialGradient(
              colors: [g.f(color, .88 * k).color, g.f(color, 0).color],
            ).createShader(Rect.fromCircle(center: point, radius: r)),
        );
        g.circle(point, 1 + r * .08, 0xFFFFE7, k);
      } else {
        g.leaf(
          point,
          6 + 8 * c.rand(seed, 7),
          i + 5 * p,
          i.isEven ? 0x9BCC4E : 0x379662,
          0xD8FA86,
          a,
        );
      }
    }
  }
}

void pandaFriend(Canvas canvas, CelebrationContext c, G2 g) {
  final t = c.t;
  final settle = Curves.easeInOut.transform(c.span(.03, .46));
  final fly = Curves.easeIn.transform(c.span(.73, .98));
  final top = c.chubby ? 79.0 : 59.0;
  final target = c.capPt(340, c.chubby ? 29 : 59);
  final pos = Offset(
    target.dx - 133 * (1 - settle) + 143 * fly,
    top +
        c.pose.dy +
        158 * (1 - settle) +
        80 * fly -
        64 * math.sin(settle * math.pi),
  );
  canvas.save();
  canvas.translate(pos.dx, pos.dy);
  canvas.rotate(.24 * g.wave(.9) + fly * .68);
  final flutter = .68 + .32 * g.wave(t > .46 && t < .73 ? 1.5 : 4);
  for (final side in [-1, 1]) {
    canvas.save();
    canvas.scale(side * flutter, 1);
    g.oval(const Offset(10, -8), 15, 8, g.f(0x194459), -.68);
    g.oval(const Offset(10, -8), 13, 6.5, g.f(0x58E5E4), -.68);
    g.oval(const Offset(9, 4), 10, 7, g.f(0x17567A), .37);
    g.oval(const Offset(9, 4), 8, 5, g.f(0x80BFFD), .37);
    g.circle(const Offset(16, -12), 2.6, 0xE7FFFF);
    g.circle(const Offset(11, 5), 1.8, 0xC0FBFF);
    g.line(const Offset(0, -4), const Offset(5, -12), 1, 0x143641);
    canvas.restore();
  }
  g.oval(Offset.zero, 2.5, 8, g.f(0x142936));
  canvas.restore();
  final hug =
      Curves.easeOut.transform(c.span(.22, .47)) *
      (1 - Curves.easeIn.transform(c.span(.72, .9)));
  for (final side in [-1, 1]) {
    final paw =
        c.mouth + Offset(side * (68 - 20 * hug) * g.u, (77 - 57 * hug) * g.u);
    canvas.save();
    canvas.translate(paw.dx, paw.dy);
    canvas.rotate(side * (-.4 + .09 * g.wave(1.4)));
    canvas.scale(g.u * hug);
    g.oval(Offset.zero, 20, 23, g.f(0x231F29));
    g.oval(const Offset(-2, -2), 17, 19, g.f(0x39333C));
    g.oval(const Offset(0, 5), 10, 8, g.f(0xF69B9B));
    for (final x in [-10.0, 0.0, 10.0]) {
      g.oval(Offset(x, x == 0 ? -12 : -8), 4, 5, g.f(0xFFC0AE));
    }
    canvas.restore();
  }
}
