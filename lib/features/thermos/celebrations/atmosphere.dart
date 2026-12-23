import 'dart:math';
import 'dart:ui';

import 'celebration_context.dart';
import 'fx_sprites.dart';

double _unit(double x) => x.clamp(0.0, 1.0);

void _light(Canvas cv, Offset p, double r, int rgb, double strength) {
  if (strength < .005 || r < .1) return;
  final color = Color(0xff000000 | rgb);
  cv.drawCircle(
    p,
    r,
    Paint()
      ..shader = Gradient.radial(
        p,
        r,
        [
          color.withValues(alpha: _unit(strength)),
          color.withValues(alpha: .32 * _unit(strength)),
          color.withValues(alpha: 0),
        ],
        const [0, .42, 1],
      ),
  );
}

// Rotate and expand the turbulent density field as each parcel rises.
void _mist(
  Canvas cv,
  Offset p,
  double r,
  double spin,
  int rgb,
  double opacity, {
  double aspect = 1,
}) {
  if (opacity < .01) return;
  final tex = FxSprites.get('plume_mist');
  if (tex == null) {
    _light(cv, p, r, rgb, opacity);
    return;
  }
  cv.save();
  cv.translate(p.dx, p.dy);
  cv.scale(aspect, 1);
  cv.rotate(spin);
  cv.drawImageRect(
    tex,
    Rect.fromLTWH(0, 0, tex.width.toDouble(), tex.height.toDouble()),
    Rect.fromCircle(center: Offset.zero, radius: r),
    Paint()
      ..filterQuality = FilterQuality.low
      ..colorFilter = ColorFilter.mode(
        Color(0xff000000 | rgb).withValues(alpha: _unit(opacity)),
        BlendMode.srcIn,
      ),
  );
  cv.restore();
}

void bullBreath(Canvas cv, CelebrationContext c) {
  if (c.alpha <= 0) return;
  final t = c.reduceMotion
      ? .24
      : c.looping
      ? c.loop
      : c.t;
  final scale = c.chubby ? 1.0 : .85;
  for (final dir in [-1.0, 1.0]) {
    final start = c.theme.id == 'demirboga' && c.hasIllustratedCap
        ? c.capImagePt(.502 + dir * .068, .458)
        : c.hasIllustratedCap
        ? c.capImagePt(.5 + dir * .078, .611)
        : c.capPt(340 + dir * (c.chubby ? 18 : 11), c.chubby ? 160 : 143);
    for (int n = 0; n < 2; n++) {
      final age = t - n * .5;
      final pressure = sin(pi * _unit((age - .035) / .20));
      if (pressure > .01) {
        for (int j = 0; j < 9; j++) {
          final k = j / 9;
          _mist(
            cv,
            start + Offset(dir * k * 40, 21 * k) * scale,
            (4 + 9 * k) * scale,
            dir * (k * 2 + t * 14),
            0xfffaff,
            c.alpha * pressure * (1 - .65 * k),
          );
        }
      }
      // Short pressure pulse, followed by slower buoyant condensate.
      for (int i = 0; i < 28; i++) {
        final u = (age - .035 - i * .007) / .32;
        if (u <= 0 || u >= 1) continue;
        final seed = c.rand(i, dir < 0 ? 12 : 13);
        final travel = 1 - pow(1 - u, 2.2);
        final x = (104 + seed * 36) * travel;
        final y = 64 * travel - 99 * u * u + u * 14 * sin(i * .52 + u * 5);
        final p = start + Offset(dir * x, y) * scale;
        final r = (5 + 44 * u) * (1 + .22 * sin(i * 2)) * scale;
        final a = c.alpha * pow(1 - u, 1.35) * (.38 + .41 * sin(pi * i / 28));
        _mist(
          cv,
          p + Offset(0, r * .2),
          r,
          seed * 6 + dir * u * 3,
          0x697486,
          a * .54,
        );
        _mist(cv, p, r, seed * 6 + dir * u * 3, 0xfffaff, a, aspect: 1.28);
      }
      // Impact lifts a low sheet of soil. The heavier grit lands first.
      final gl = c.glass;
      final foot = Offset(dir < 0 ? gl.left : gl.right, gl.bottom - 9);
      for (int i = 0; i < 16; i++) {
        final u = (age - .11 - .075 * c.rand(i, 8)) / .31;
        if (u <= 0 || u >= 1) continue;
        final e = 1 - (1 - u) * (1 - u);
        final p =
            foot +
            Offset(
              dir * (15 + 79 * c.rand(i, 3)) * e,
              -(8 + 38 * c.rand(i, 6)) * u,
            );
        final a = c.alpha * min(1.0, u * 9) * (1 - u);
        _mist(
          cv,
          p,
          10 + u * 37,
          dir * (i + u * 2),
          i.isEven ? 0xba7941 : 0xffdfaa,
          a * .85,
          aspect: 1.55,
        );
        if (u < .72) {
          final v = u / .72;
          final q =
              foot +
              Offset(
                dir * (35 + c.rand(i, 5) * 74) * v,
                -(13 + 40 * c.rand(i, 2)) * 4 * v * (1 - v),
              );
          cv.drawLine(
            q,
            q + Offset(dir * 1.6, 2 * v - 1),
            c.solid(i.isEven ? 0x925029 : 0xffdda1, a)..strokeWidth = 1.7,
          );
        }
      }
    }
  }
}

void dragonBreath(Canvas cv, CelebrationContext c) {
  if (c.alpha <= 0) return;
  final ice = c.theme.id == 'maviejderha',
      black = c.theme.id == 'karaejderha' || c.theme.id == 'korates';
  final t = c.reduceMotion
      ? .38
      : c.looping
      ? c.loop
      : c.t;
  final time = t * (c.looping ? 3.2 : CelebrationContext.duration);
  if (black) _eruption(cv, c, time);
  final start = c.theme.id == 'korates'
      ? c.mouth
      : c.hasIllustratedCap
      ? c.capImagePt(
          .505,
          black
              ? .768
              : ice
              ? .75
              : .83,
        )
      : c.mouth;
  final dir = ice ? -1.0 : 1.0;
  final hue = ice ? 0x4fcfff : 0xff670d;
  final hot = ice ? 0xbfffff : 0xffe775;
  final age = c.looping ? (t - .13) / .55 : (t - .09) / .77;
  if (age <= 0 || age >= 1) return;
  final power = _unit(age * 6) * _unit((1 - age) * 4);
  final strength = power * c.alpha;
  final length =
      (black ? 187 : 162) *
      (c.looping ? .84 : 1) *
      power *
      (1 + .034 * sin(time * 16));
  _light(cv, start, 49, hue, .64 * strength);
  if (length < 2) return;
  cv.save();
  cv.translate(start.dx, start.dy);
  cv.scale(dir, 1);
  cv.rotate(.48 + .17 * sin(time * 4) + c.pose.rotation * dir);
  _light(cv, Offset(length * .55, 0), length * .51, hue, .38 * strength);
  final tex = FxSprites.get('plume_fire');
  if (tex != null) {
    // 8 × 4 seamless frames. Swap hot red for blue in the frost variant.
    final frame = (time * 32).floor() % 32;
    final w = tex.width / 8, h = tex.height / 4;
    final brush = Paint()
      ..filterQuality = FilterQuality.low
      ..color = Color.fromRGBO(255, 255, 255, strength);
    if (ice) {
      brush.colorFilter = const ColorFilter.matrix([
        0,
        0,
        1,
        0,
        0,
        .24,
        .76,
        0,
        0,
        0,
        1,
        0,
        0,
        0,
        0,
        0,
        0,
        0,
        1,
        0,
      ]);
    }
    cv.drawImageRect(
      tex,
      Rect.fromLTWH(frame % 8 * w, frame ~/ 8 * h, w, h),
      Rect.fromLTWH(-3, -length * .32, length, length * .64),
      brush,
    );
  }
  _light(cv, Offset.zero, 12, hot, strength);
  for (int i = 0; i < 31; i++) {
    final u = (c.rand(i, 1) + time * (1.3 + c.rand(i, 2))) % 1;
    final p = Offset(
      u * length * (.76 + c.rand(i, 5) * .37),
      length * (u * (c.rand(i, 3) - .5) * .51 - .2 * u * u),
    );
    final a = strength * sin(pi * u);
    final r = .55 + 1.25 * c.rand(i, 4);
    _light(cv, p, r * 3, hue, a * .74);
    cv.drawLine(
      p,
      p + Offset(r * 2.5, -u * 3),
      c.solid(hot, a)
        ..strokeWidth = r
        ..strokeCap = StrokeCap.round,
    );
  }
  cv.restore();
}

void _eruption(Canvas cv, CelebrationContext c, double seconds) {
  // Anchor to the crater in the scene, even when the background is cropped.
  final vent = c.sceneUv(.138, .374) ?? const Offset(189, 281);
  final t = c.looping ? seconds / 3.2 : seconds / 2.6;
  final a = c.alpha * (c.looping ? .72 : 1);
  final pulse = .5 + .5 * sin(seconds * 8);
  _light(cv, vent, 58 + 12 * pulse, 0xff4800, .8 * a);
  for (int i = 0; i < 11; i++) {
    final u = (seconds * .54 + i / 11) % 1;
    final p = vent + Offset(u * (20 + 16 * sin(5 * u + i)), -135 * u);
    _mist(
      cv,
      p,
      17 + 43 * u,
      i + u * 2,
      i.isEven ? 0x352a2b : 0x68514b,
      sin(u * pi) * a * .8,
    );
  }
  for (int i = 0; i < 48; i++) {
    final u = c.looping
        ? (t * 2 + c.rand(i, 1)) % 1
        : (t - .06 - .44 * c.rand(i, 1)) / .48;
    if (u <= 0 || u >= 1) continue;
    final height = (c.looping ? 68 : 137) * (.27 + .73 * c.rand(i, 2));
    final dx = (c.rand(i, 3) - .45) * 132;
    Offset path(double k) =>
        vent + Offset(dx * k, -4 * height * k * (1 - k) + k * k * 17);
    final p = path(u);
    final r = .7 + 3.4 * pow(c.rand(i, 5), 3);
    final opacity = a * _unit((1 - u) * 5) * _unit(u * 12);
    _light(cv, p, r * 3.6, 0xff4c04, opacity * .88);
    final tail = path(max(0, u - .04));
    cv.drawLine(
      tail,
      p,
      Paint()
        ..strokeWidth = r * 1.4
        ..strokeCap = StrokeCap.round
        ..shader = Gradient.linear(tail, p, [
          const Color(0x00ff3300),
          Color.lerp(
            const Color(0xffffee78),
            const Color(0xffee3806),
            u,
          )!.withValues(alpha: opacity),
        ]),
    );
    cv.drawCircle(p, r * .6, c.solid(0xffeb96, opacity));
  }
  _light(cv, vent, 20, 0xffd24d, a);
}
