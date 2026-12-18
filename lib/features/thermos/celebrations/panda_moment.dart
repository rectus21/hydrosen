import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Normalized time shared by the bottle, bamboo and landing ripple.
abstract final class PandaMoment {
  static bool fireflies = const bool.fromEnvironment('PANDA_FIREFLIES');
  static bool blink(double t) => fireflies
      ? t > .50 && t < .61
      : (t > .33 && t < .414) || (t > .61 && t < .713);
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
          colors:
              (fireflies
                      ? const [
                          Color(0x9960DED5),
                          Color(0xce177583),
                          Color(0xe413364f),
                          Color(0xec071c36),
                        ]
                      : const [
                          Color(0xbfffffcd),
                          Color(0x99F0FF9D),
                          Color(0x606EB74A),
                          Color(0x99155134),
                        ])
                  .map((v) => v.withValues(alpha: v.a * fade))
                  .toList(),
          stops: const [0, .28, .62, 1],
        ),
      ),
    );
  }
}
