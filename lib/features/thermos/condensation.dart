import 'dart:math' as math;

/// Başlangıç konumları gövdeye göre, yarıçap ve kayma tasarım birimindedir.
/// Büyük damlalar su toplayıp akarken küçükleri cama daha uzun tutunur.
class GlassDrop {
  const GlassDrop(
    this.x,
    this.y,
    this.radius,
    this.travel,
    this.period,
    this.phase,
  );

  final double x, y, radius, travel, period, phase;

  static const all = [
    GlassDrop(-.42, .10, 1.9, 10, 13, .25),
    GlassDrop(-.36, .12, 3.9, 86, 10, .58),
    GlassDrop(-.27, .115, 1, 4, 9, .76),
    GlassDrop(-.52, .28, 1.3, 6, 15, .43),
    GlassDrop(-.47, .31, 3.1, 52, 12, .34),
    GlassDrop(-.05, .15, 3.5, 94, 10, .24),
    GlassDrop(-.78, .43, 2.5, 38, 11, .69),
    GlassDrop(-.64, .53, 1.4, 6, 13, .12),
    GlassDrop(-.31, .55, 4, 85, 10, .91),
    GlassDrop(-.22, .56, 1.5, 9, 12, .48),
    GlassDrop(-.43, .65, 1.25, 5, 11, .82),
    GlassDrop(-.14, .68, 2.1, 31, 14, .36),
    GlassDrop(-.58, .72, 3, 48, 9, .52),
    GlassDrop(-.48, .8, 1, 4, 15, .38),
    GlassDrop(.08, .75, 2.8, 40, 11, .85),
    GlassDrop(.1, .86, 1.1, 4, 12, .61),
    GlassDrop(-.72, .91, 1.5, 7, 13, .53),
    GlassDrop(.58, .17, 2.15, 8, 12, .45),
    GlassDrop(.65, .19, 1, 5, 13, .18),
    GlassDrop(.76, .7, 2.1, 7, 9, .81),
  ];

  static double _smooth(double t) {
    final v = t.clamp(0.0, 1.0);
    return v * v * (3 - 2 * v);
  }

  // Kayma boyunca aynı kıvrımı izleyerek damla ile izi bir arada tut.
  double drift(double distance) =>
      1.4 * (math.sin(distance * .085 + x * 12) - math.sin(x * 12));

  ({double distance, double size, double trail}) at(double seconds) {
    final t = (seconds / period + phase) % 1;
    final size = radius * _smooth(t / .46) * _smooth((1 - t) / .14);
    // Yüzey gerilimi hareketi kısa süre yavaşlatır, ardından damla hızlanır.
    final slide = (t - .44) / .52;
    final progress =
        .39 * _smooth(slide / .46) + .61 * _smooth((slide - .42) / .58);
    final distance = travel * progress;
    final trail = travel < 20
        ? 0.0
        : math.min(distance, size * 6) * _smooth((1 - t) / .2);
    return (distance: distance, size: size, trail: trail);
  }
}
