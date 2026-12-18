import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Normalized time shared by the bottle, bamboo and landing ripple.
abstract final class PandaMoment {
  static const duration = Duration(milliseconds: 3600);
  static const landing = .32;

  static double lift(double t) {
    final phase = ((t - .09) / (landing - .09)).clamp(0.0, 1.0);
    final rebound = ((t - landing) / .13).clamp(0.0, 1.0);
    return 16 * 4 * phase * (1 - phase) + 7 * 4 * rebound * (1 - rebound);
  }

  static double ripple(double t, double x) {
    if (t <= landing || t >= 1) return 0;
    final age = (t - landing) * duration.inMilliseconds / 1000;
    return 13 *
        math.exp(-3 * age) *
        math.sin(age * 17) *
        math.cos(math.pi * x) *
        (1 - t) /
        (1 - landing);
  }

  static Widget light(double t) {
    final fade = Curves.easeInOut.transform(
      math.min(t / .17, (1 - t) / .24).clamp(0.0, 1.0),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(0, -.52),
          radius: .69 + .12 * math.sin(t * math.pi),
          colors: [
            const Color(0xfffff3b7).withValues(alpha: .92 * fade),
            const Color(0xffffcb63).withValues(alpha: .83 * fade),
            const Color(0xff08574f).withValues(alpha: .84 * fade),
            const Color(0xff001e23).withValues(alpha: .94 * fade),
          ],
          stops: const [0, .28, .62, 1],
        ),
      ),
    );
  }
}
