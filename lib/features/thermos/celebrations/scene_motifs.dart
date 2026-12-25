import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../thermos_theme.dart';
import '../character_reaction.dart';
import '../hydration_mood.dart';

enum Motif {
  paws,
  cat,
  heart,
  butterfly,
  blossom,
  leaf,
  firefly,
  snow,
  aurora,
  fish,
  jelly,
  pearl,
  comet,
  planet,
  moon,
  lantern,
  note,
  ember,
  bolt,
  flag,
  beam,
  bee,
  honey,
  feather,
  clover,
  carrot,
  nut,
  lightning,
  sail,
  crystal,
  bubbles,
}

// The cap and its signature action stay in the centre. These are the two
// supporting scenes, rendered in the margins of the same 440 × 504 canvas.
const sceneMotifs = <String, (Motif, Motif)>{
  'klasik': (Motif.bubbles, Motif.pearl),
  'cilek': (Motif.blossom, Motif.heart),
  'altinkral': (Motif.ember, Motif.beam),
  'korates': (Motif.lightning, Motif.ember),
  'demirboga': (Motif.ember, Motif.bolt),
  'bengal': (Motif.paws, Motif.lightning),
  'kutupkurdu': (Motif.paws, Motif.aurora),
  'kuzeykartali': (Motif.snow, Motif.aurora),
  'kaplan': (Motif.paws, Motif.lightning),
  'tekboynuz': (Motif.butterfly, Motif.aurora),
  'astronot': (Motif.planet, Motif.comet),
  'kamp': (Motif.leaf, Motif.lantern),
  'okyanus': (Motif.fish, Motif.jelly),
  'ahtapot': (Motif.pearl, Motif.jelly),
  'kaktus': (Motif.blossom, Motif.moon),
  'kardanadam': (Motif.snow, Motif.crystal),
  'ayi': (Motif.bee, Motif.honey),
  'ejderha': (Motif.ember, Motif.lightning),
  'robot': (Motif.bolt, Motif.beam),
  'korsan': (Motif.sail, Motif.pearl),
  'gece': (Motif.feather, Motif.comet),
  'sihirbaz': (Motif.crystal, Motif.planet),
  'maviejderha': (Motif.crystal, Motif.aurora),
  'kedi': (Motif.paws, Motif.cat),
  'kopek': (Motif.butterfly, Motif.paws),
  'tavsan': (Motif.carrot, Motif.moon),
  'penguen': (Motif.fish, Motif.aurora),
  'koala': (Motif.leaf, Motif.firefly),
  'baykus': (Motif.feather, Motif.lantern),
  'tilki': (Motif.leaf, Motif.paws),
  'kurt': (Motif.paws, Motif.aurora),
  'civciv': (Motif.feather, Motif.note),
  'deve': (Motif.butterfly, Motif.lantern),
  'zurafa': (Motif.leaf, Motif.comet),
  'yesilelma': (Motif.bee, Motif.firefly),
  'futbol': (Motif.flag, Motif.beam),
  'basketbol': (Motif.bolt, Motif.ember),
  'voleybol': (Motif.feather, Motif.beam),
  'karaejderha': (Motif.lightning, Motif.ember),
  'yarisarabasi': (Motif.flag, Motif.lightning),
  'pofuduk': (Motif.heart, Motif.cat),
  'bulut': (Motif.bubbles, Motif.moon),
  'fil': (Motif.bubbles, Motif.firefly),
  'rakun': (Motif.bubbles, Motif.lantern),
  'kirpi': (Motif.blossom, Motif.firefly),
  'sincap': (Motif.nut, Motif.leaf),
  'aslan': (Motif.paws, Motif.ember),
  'geyik': (Motif.blossom, Motif.aurora),
  'inek': (Motif.clover, Motif.note),
  'koyun': (Motif.clover, Motif.moon),
  'maymun': (Motif.butterfly, Motif.leaf),
  'boga': (Motif.flag, Motif.ember),
  'susamuru': (Motif.fish, Motif.pearl),
  'fok': (Motif.snow, Motif.aurora),
  'balina': (Motif.sail, Motif.jelly),
  'karpuz': (Motif.bubbles, Motif.heart),
  'limon': (Motif.blossom, Motif.bubbles),
  'avokado': (Motif.leaf, Motif.note),
  'dondurma': (Motif.heart, Motif.crystal),
};

Color sceneAccent(ThermosTheme theme, bool night) {
  final pair = sceneMotifs[theme.id];
  final motif = night ? pair?.$2 : pair?.$1;
  return switch (motif) {
    Motif.lantern ||
    Motif.ember ||
    Motif.bee ||
    Motif.honey ||
    Motif.carrot => const Color(0xffffaa43),
    Motif.aurora ||
    Motif.firefly ||
    Motif.jelly ||
    Motif.leaf ||
    Motif.clover => const Color(0xff68efbb),
    Motif.cat ||
    Motif.planet ||
    Motif.comet ||
    Motif.note => const Color(0xffccaaff),
    Motif.heart || Motif.blossom || Motif.butterfly => const Color(0xffff95b1),
    Motif.moon || Motif.paws || Motif.nut => const Color(0xffffcd73),
    _ => Color.lerp(theme.waterSurface, const Color(0xff65dfff), .56)!,
  };
}

Widget sceneLightWash(ThermosTheme theme, double t, bool night) {
  final accent = sceneAccent(theme, night);
  final fade = Curves.easeInOut.transform(
    math.min(t / .18, (1 - t) / .25).clamp(0.0, 1.0),
  );
  return DecoratedBox(
    decoration: BoxDecoration(
      gradient: RadialGradient(
        center: const Alignment(0, -.48),
        radius: .68 + .1 * math.sin(t * math.pi),
        colors: [
          Color.lerp(accent, Colors.white, .73)!.withValues(alpha: .6 * fade),
          accent.withValues(alpha: .33 * fade),
          (night
                  ? const Color(0xff07142c)
                  : Color.lerp(theme.edge, const Color(0xff18344a), .6)!)
              .withValues(alpha: (night ? .77 : .46) * fade),
        ],
        stops: const [0, .35, 1],
      ),
    ),
  );
}

class SceneMotifs {
  SceneMotifs(this.canvas, this.theme, this.t, this.night);
  final Canvas canvas;
  final ThermosTheme theme;
  final double t;
  final bool night;
  late final Color accent = sceneAccent(theme, night);
  static const tau = math.pi * 2;
  static const cream = Color(0xfffff8d3), ink = Color(0xff273555);
  final brush = Paint();
  double opacity = 1;
  Paint paint(Color color, [double alpha = 1]) => brush
    ..style = PaintingStyle.fill
    ..shader = null
    ..color = color.withValues(alpha: (opacity * alpha).clamp(0.0, 1.0));
  void dot(double x, double y, double r, Color color, [double alpha = 1]) =>
      canvas.drawCircle(Offset(x, y), r, paint(color, alpha));
  void line(Offset a, Offset b, double w, Color color, [double alpha = 1]) =>
      canvas.drawLine(
        a,
        b,
        paint(color, alpha)
          ..strokeWidth = w
          ..strokeCap = StrokeCap.round,
      );
  void oval(
    double x,
    double y,
    double w,
    double h,
    Color color, [
    double alpha = 1,
  ]) => canvas.drawOval(
    Rect.fromCenter(center: Offset(x, y), width: w, height: h),
    paint(color, alpha),
  );
  void glow(double radius, Color color) {
    final rect = Rect.fromCircle(center: Offset.zero, radius: radius);
    canvas.drawCircle(
      Offset.zero,
      radius,
      paint(color)
        ..shader = RadialGradient(
          colors: [
            color.withValues(alpha: opacity * .75),
            color.withValues(alpha: 0),
          ],
        ).createShader(rect),
    );
  }

  // Small reactions stay at cap height, independent of the goal overlay.
  void companion({
    required HydrationMood mood,
    required double pivot,
    required double time,
    required SipStyle? style,
  }) {
    final pair = sceneMotifs[theme.id];
    if (pair == null || (style == null && mood == HydrationMood.goal)) return;
    final bob = math.sin(3 * time);
    final y = pivot - 86;
    if (style == null && mood == HydrationMood.thirsty) {
      canvas.save();
      canvas.translate(430, y + bob * 3);
      final drop = Path()
        ..moveTo(0, -17)
        ..cubicTo(3, -9, 12, -2, 12, 5)
        ..cubicTo(12, 21, -12, 21, -12, 5)
        ..cubicTo(-12, -2, -3, -9, 0, -17);
      canvas.drawPath(
        drop,
        paint(cream)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
      canvas.drawPath(drop, paint(const Color(0xff24b4ea)));
      dot(-4, 4, 2.7, cream);
      canvas.restore();
      return;
    }
    final active = style != null;
    final eager = mood == HydrationMood.excited;
    final motif = switch (style) {
      SipStyle.hearts => Motif.heart,
      SipStyle.twirl => pair.$1,
      SipStyle.bounce => pair.$2,
      null =>
        mood == HydrationMood.cheerful
            ? Motif.heart
            : night
            ? pair.$2
            : pair.$1,
    };
    final count = active
        ? 4
        : eager
        ? 2
        : 1;
    for (int i = 0; i < count; i++) {
      final sign = i.isEven ? 1.0 : -1.0;
      final u = active ? (t - i * .064) / .808 : .5;
      if (u <= 0 || u >= 1) continue;
      final pulse = math.sin(u * math.pi);
      final swing = active ? math.sin(u * tau + i) : bob;
      final x =
          340 + sign * (active ? 101 + 14 * swing + 10 * u : 98 + 3 * swing);
      final h = active
          ? pivot - 29 - 92 * u - 24 * (i ~/ 2)
          : y + 4 * swing + sign * 6;
      canvas.save();
      canvas.translate(x, h);
      canvas.rotate(sign * (.18 * swing + .12));
      final sky =
          motif == Motif.planet || motif == Motif.moon || motif == Motif.cat;
      final size = active
          ? (i < 2 ? 1.1 : .82)
          : eager
          ? .98
          : .82;
      canvas.scale(size * pulse * (sky ? .51 : 1));
      if (sky) {
        _sky(motif, sign);
      } else {
        final symbol = switch (motif) {
          Motif.aurora => Motif.crystal,
          Motif.lightning => Motif.bolt,
          Motif.beam => Motif.comet,
          _ => motif,
        };
        _symbol(symbol, swing);
      }
      canvas.restore();
      if (!active && eager) {
        final c = Offset(x + sign * 10, h - 25);
        final r = 6 + 2 * sign * bob;
        line(c - Offset(0, r), c + Offset(0, r), 3, cream);
        line(c - Offset(r * .7, 0), c + Offset(r * .7, 0), 3, cream);
        dot(c.dx, c.dy, 2.4, const Color(0xffffca51));
      }
    }
  }

  void draw() {
    final pair = sceneMotifs[theme.id];
    if (pair == null || t <= 0 || t >= 1) return;
    final motif = night ? pair.$2 : pair.$1;
    final fade = math.min(t / .16, (1 - t) / .2).clamp(0.0, 1.0);
    for (final s in [-1.0, 1.0]) {
      canvas.save();
      canvas.translate(340, 0);
      canvas.scale(s, 1);
      opacity = fade;
      if (motif == Motif.cat || motif == Motif.moon || motif == Motif.planet) {
        canvas.save();
        canvas.translate(126, (s < 0 ? 154 : 254) + 9 * math.sin(t * tau + s));
        canvas.scale(Curves.easeOutBack.transform((t / .36).clamp(0.0, 1.0)));
        _sky(motif, s);
        canvas.restore();
      } else if (motif == Motif.aurora ||
          motif == Motif.beam ||
          motif == Motif.lightning) {
        _ribbons(motif, s);
      } else {
        final count = switch (motif) {
          Motif.firefly || Motif.ember || Motif.snow || Motif.bubbles => 12,
          Motif.jelly || Motif.sail || Motif.lantern || Motif.flag => 2,
          Motif.bee || Motif.butterfly || Motif.carrot => 3,
          _ => 5,
        };
        for (int i = 0; i < count; i++) {
          final phase = (i + .37 * s) / count;
          final p = (phase + t * .86) % 1;
          final fall =
              motif == Motif.snow ||
              motif == Motif.leaf ||
              motif == Motif.feather ||
              motif == Motif.comet;
          final stride = motif == Motif.paws;
          final flick = math.sin(t * tau * 3 + phase * 8);
          final x = 128 + math.sin(phase * 17 + t * tau) * 22;
          final y = stride
              ? 365 - i * 53.0
              : fall
              ? 88 + p * 304
              : 392 - p * 304;
          opacity =
              fade *
              (stride
                  ? ((t - i * .1) * 9).clamp(0.0, 1.0)
                  : math.sin(p * math.pi));
          if (opacity < .02) continue;
          canvas.save();
          canvas.translate(stride ? 126 + (i.isEven ? 10.0 : -10.0) : x, y);
          canvas.rotate(stride ? (i.isEven ? .35 : -.35) : .18 * flick);
          canvas.scale(
            (.85 + .19 * math.cos(phase * 21)) * math.min(1, opacity * 3),
          );
          _symbol(motif, flick);
          canvas.restore();
        }
      }
      canvas.restore();
    }
  }

  void _sky(Motif motif, double side) {
    glow(54, accent);
    if (motif == Motif.cat) {
      const points = [
        Offset(-26, 5),
        Offset(-29, -25),
        Offset(-9, -13),
        Offset(9, -13),
        Offset(29, -25),
        Offset(26, 5),
        Offset(13, 19),
        Offset(-13, 19),
        Offset(-26, 5),
      ];
      final n =
          Curves.easeInOut.transform(
            ((t - (side < 0 ? .03 : .14)) / .42).clamp(0.0, 1.0),
          ) *
          8;
      for (int j = 0; j < n; j++) {
        final p = points[j];
        line(
          p,
          Offset.lerp(p, points[j + 1], math.min(1, n - j))!,
          1.6,
          accent,
        );
        dot(p.dx, p.dy, 2.6 + .6 * math.sin(t * tau * 3 + j), cream);
      }
      if (n == 8) {
        dot(-9, 0, 2, cream);
        dot(9, 0, 2, cream);
        dot(0, 5, 2.4, accent);
      }
    } else if (motif == Motif.planet) {
      canvas.rotate(.5 * side + t * .65);
      dot(0, 0, 19, accent);
      oval(0, 2, 64, 13, ink, .35);
      canvas.drawOval(
        const Rect.fromLTRB(-32, -6, 32, 6),
        paint(cream)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5,
      );
      dot(math.sin(t * tau) * 35, math.cos(t * tau) * 12, 4, cream);
    } else {
      canvas.rotate(.23 * math.sin(t * tau));
      final crescent = Path.combine(
        PathOperation.difference,
        Path()..addOval(const Rect.fromLTRB(-23, -23, 23, 23)),
        Path()..addOval(const Rect.fromLTRB(-34, -31, 9, 12)),
      );
      canvas.drawPath(crescent, paint(cream));
      for (int j = 0; j < 6; j++) {
        final v = Offset.fromDirection(
          j * tau / 6 + t,
          32 + 5 * math.sin(j + t * tau),
        );
        dot(v.dx, v.dy, 2, accent);
      }
    }
  }

  void _ribbons(Motif motif, double side) {
    if (motif == Motif.lightning) {
      final path = Path()..moveTo(152, 98);
      for (int i = 1; i <= 8; i++) {
        path.lineTo(
          133 + (i.isOdd ? -21 : 20) + 9 * math.sin(i + t * tau * 2),
          100 + i * 29,
        );
      }
      final part = path.computeMetrics().first;
      final bolt = part.extractPath(0, part.length * math.min(1, t * 2.5));
      for (final w in [12.0, 3.0]) {
        canvas.drawPath(
          bolt,
          paint(w > 5 ? accent : cream, w > 5 ? .28 : .96)
            ..style = PaintingStyle.stroke
            ..strokeWidth = w
            ..strokeJoin = StrokeJoin.round,
        );
      }
      return;
    }
    for (int j = 0; j < 3; j++) {
      final color = [
        accent,
        const Color(0xff89baff),
        const Color(0xffd69aff),
      ][j];
      final phase = t * tau + j * 1.4 + side;
      final ray = Path();
      if (motif == Motif.aurora) {
        for (var i = 0; i <= 36; i++) {
          final x = 69 + i * 3.5;
          final y = 152 + 35 * j + 34 * math.sin(i * .15 + phase);
          if (i == 0) {
            ray.moveTo(x, y);
          } else {
            ray.lineTo(x, y);
          }
        }
        ray
          ..lineTo(195, 30)
          ..lineTo(69, 30)
          ..close();
      } else {
        final x = 135 + 55 * math.sin(phase);
        ray
          ..moveTo(142, 368)
          ..lineTo(x - 34, 84)
          ..lineTo(x + 34, 84)
          ..close();
        dot(142, 368, 6, cream);
      }
      final shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          color.withValues(alpha: 0),
          color.withValues(alpha: opacity * .54),
        ],
      ).createShader(ray.getBounds());
      canvas.drawPath(ray, paint(color)..shader = shader);
      for (int k = 0; k < 6; k++) {
        dot(135 + 34 * math.sin(phase + k), 130 + k * 38.0, 1.9, cream);
      }
    }
  }

  void _symbol(Motif motif, double flick) {
    const mint = Color(0xff8ce8ba),
        green = Color(0xff31815b),
        pink = Color(0xffff829e),
        gold = Color(0xffffc454);
    switch (motif) {
      case Motif.paws:
        final pad = night ? cream : theme.edge;
        if (night) glow(22, accent);
        oval(0, 5, 18, 14, pad);
        for (int j = 0; j < 4; j++) {
          final v = Offset.fromDirection(-2.72 + j * .76, 12);
          oval(v.dx, v.dy, 6, 8, pad);
        }
      case Motif.heart:
        final heart = Path()
          ..moveTo(0, 12)
          ..cubicTo(-29, -6, -8, -19, 0, -8)
          ..cubicTo(8, -19, 29, -6, 0, 12);
        canvas.drawPath(heart, paint(pink));
        dot(-6, -6, 2, cream);
      case Motif.butterfly:
      case Motif.bee:
        for (final sign in [-1.0, 1.0]) {
          canvas.save();
          canvas.scale(sign, 1);
          final wing = motif == Motif.bee ? cream : pink;
          canvas.rotate(-.4 + .14 * flick);
          oval(8, -4, 16 + 6 * flick, 12, wing);
          if (motif == Motif.butterfly) oval(7, 6, 11 + 4 * flick, 9, accent);
          dot(10, -6, 2, Colors.white);
          canvas.restore();
        }
        oval(0, 1, 7, 16, ink);
        if (motif == Motif.bee) {
          oval(0, 0, 8, 4, gold);
          oval(0, 6, 6, 3, gold);
        }
      case Motif.blossom:
      case Motif.clover:
        final petals = motif == Motif.clover ? 4 : 5;
        canvas.rotate(t * 3);
        for (int j = 0; j < petals; j++) {
          oval(0, -7, 10, 14, petals == 4 ? green : Colors.white);
          oval(0, -5, 7, 8, petals == 4 ? mint : pink);
          canvas.rotate(tau / petals);
        }
        dot(0, 0, 4, gold);
      case Motif.carrot:
        canvas.rotate(.55 * flick);
        oval(0, -14, 6, 14, green);
        oval(-5, -11, 7, 11, mint);
        oval(5, -11, 7, 11, green);
        canvas.drawPath(
          Path()
            ..moveTo(-9, -5)
            ..quadraticBezierTo(0, -12, 9, -5)
            ..quadraticBezierTo(8, 5, 0, 19)
            ..close(),
          paint(const Color(0xffff8535)),
        );
        line(const Offset(-6, -2), const Offset(1, -2), 2, cream);
        line(const Offset(0, 5), const Offset(4, 5), 2, cream);
      case Motif.nut:
        oval(0, 3, 19, 23, const Color(0xffc67536));
        oval(0, -5, 23, 11, const Color(0xff75482d));
        line(const Offset(0, -8), const Offset(3, -14), 3, green);
        oval(-5, 5, 3, 7, cream, .7);
      case Motif.leaf:
      case Motif.feather:
        canvas.rotate(flick * 1.4);
        final leaf = Path()
          ..moveTo(0, -16)
          ..quadraticBezierTo(17, -4, 0, 14)
          ..quadraticBezierTo(-14, 4, 0, -16);
        canvas.drawPath(
          leaf,
          paint(
            motif == Motif.feather
                ? cream
                : theme.id == 'tilki'
                ? const Color(0xffff9445)
                : green,
          ),
        );
        line(
          const Offset(0, -10),
          const Offset(0, 17),
          1.4,
          motif == Motif.feather ? accent : mint,
        );
      case Motif.fish:
        if (flick < 0) canvas.scale(-1, 1);
        canvas.drawPath(
          Path()
            ..moveTo(-8, 0)
            ..lineTo(-19, -7)
            ..lineTo(-17, 7)
            ..close(),
          paint(gold),
        );
        oval(0, 0, 25, 15, const Color(0xfffe9965));
        oval(-2, 0, 5, 15, cream);
        dot(7, -1, 2, ink);
      case Motif.jelly:
        glow(32, mint);
        for (int j = -2; j <= 2; j++) {
          final x = j * 5.0;
          canvas.drawPath(
            Path()
              ..moveTo(x, 1)
              ..cubicTo(
                x + 10 * flick,
                10,
                x - 10 * flick,
                14,
                x + flick * 4,
                25 - j.abs() * 3,
              ),
            paint(mint, .88)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.7,
          );
        }
        canvas.drawPath(
          Path()
            ..moveTo(-16, 3)
            ..cubicTo(-16, -23, 16, -23, 16, 3)
            ..quadraticBezierTo(0, 9, -16, 3),
          paint(const Color(0xff90eeff), .85),
        );
        dot(-6, -7, 3, cream);
      case Motif.sail:
        canvas.drawPath(
          Path()
            ..moveTo(-14, 4)
            ..lineTo(15, 4)
            ..lineTo(8, 12)
            ..lineTo(-8, 12)
            ..close(),
          paint(theme.edge),
        );
        canvas.drawPath(
          Path()
            ..moveTo(-1, -17)
            ..lineTo(-1, 2)
            ..lineTo(13, 2)
            ..close(),
          paint(cream),
        );
        canvas.drawPath(
          Path()
            ..moveTo(-3, -11)
            ..lineTo(-3, 2)
            ..lineTo(-13, 2)
            ..close(),
          paint(pink),
        );
      case Motif.crystal:
      case Motif.snow:
        canvas.rotate(t * tau);
        if (night) glow(20, accent);
        for (int i = 0; i < 6; i++) {
          line(Offset.zero, const Offset(0, 13), 2, cream);
          line(const Offset(0, 7), const Offset(4, 10), 1.5, mint);
          line(const Offset(0, 7), const Offset(-4, 10), 1.5, mint);
          canvas.rotate(tau / 6);
        }
      case Motif.pearl:
      case Motif.bubbles:
        final r = 6 + 3 * flick;
        if (night) glow(16, accent);
        dot(0, 0, r, cream, motif == Motif.pearl ? .88 : .22);
        canvas.drawCircle(
          Offset.zero,
          r,
          paint(Colors.white, .86)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4,
        );
        dot(-r * .34, -r * .46, r * .25, Colors.white);
      case Motif.lantern:
        glow(35, gold);
        oval(0, 0, 25, 29, const Color(0xffff8650));
        oval(0, 0, 15, 28, gold);
        oval(0, 0, 7, 25, cream);
        for (final y in [-14.0, 14.0]) {
          line(Offset(-5, y), Offset(5, y), 4, ink);
        }
        line(const Offset(0, 16), Offset(3 * flick, 25), 2, gold);
      case Motif.firefly:
      case Motif.ember:
      case Motif.honey:
      case Motif.comet:
        final r = motif == Motif.honey ? 7.0 : 2.8;
        if (motif == Motif.comet) {
          for (int j = 1; j < 15; j++) {
            dot(j * 2.0, -j * 3.0, r, accent, 1 - j / 15);
          }
        }
        glow(15 + 6 * flick, accent);
        dot(0, 0, r, cream);
        if (motif == Motif.honey) dot(0, 1, 5, gold);
      case Motif.note:
        glow(18, accent);
        oval(-3, 7, 11, 8, cream);
        line(const Offset(1, 7), const Offset(1, -11), 3, cream);
        line(const Offset(1, -11), const Offset(9, -7), 4, cream);
      case Motif.bolt:
        canvas.drawPath(
          Path()
            ..moveTo(4, -16)
            ..lineTo(-10, 1)
            ..lineTo(0, 1)
            ..lineTo(-4, 16)
            ..lineTo(10, -3)
            ..lineTo(3, -3)
            ..close(),
          paint(gold),
        );
      case Motif.flag:
        line(const Offset(-9, -11), const Offset(-9, 15), 2, ink);
        for (int j = 0; j < 4; j++) {
          for (int k = 0; k < 3; k++) {
            canvas.drawRect(
              Rect.fromLTWH(-9 + j * 5.0, -11 + 5.0 * k + flick * j, 5.2, 5.2),
              paint(
                (j + k).isOdd
                    ? cream
                    : theme.id == 'yarisarabasi'
                    ? ink
                    : theme.edge,
              ),
            );
          }
        }
      case Motif.cat ||
          Motif.moon ||
          Motif.planet ||
          Motif.aurora ||
          Motif.lightning ||
          Motif.beam:
        break;
    }
  }
}
