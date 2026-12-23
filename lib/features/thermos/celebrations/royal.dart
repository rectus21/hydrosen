import 'package:flutter/animation.dart' show Curves;

import 'dart:ui';
import 'dart:math';

import 'celebration_context.dart';

CapPose royalPose(CelebrationContext c) {
  final t = c.looping ? c.loop : c.t;
  final a = sin(pi * t);
  return CapPose(
    scale: 1 + a * (c.looping ? .012 : .034),
    rotation: sin(t * 14) * a * .018,
  );
}

void royal(Canvas cv, CelebrationContext c) {
  final t = c.reduceMotion
      ? .52
      : c.looping
      ? c.loop
      : c.t;
  final a = c.alpha;
  final origin = c.capCenter;
  const gold = Color(0xffffd273);
  for (int i = 0; i < 102; i++) {
    final u = (c.rand(i, 2) + t * (c.looping ? 1 : 2)) % 1;
    final ang = c.rand(i, 1) * 2 * pi + u * 1.35;
    final r = 64 + u * 96;
    final p = origin + Offset(cos(ang) * r, sin(ang) * r * .76 + 24 - u * 18);
    if (p.dy < 12 || (p.dx - 340).abs() < 62) continue;
    final ink = Paint()..color = gold.withValues(alpha: sin(u * pi) * a);
    cv.drawCircle(p, .5 + 1.2 * c.rand(i, 3), ink);
    if (i % 6 == 0) {
      cv.drawLine(p - const Offset(0, 4), p + const Offset(0, 4), ink);
      cv.drawLine(p - const Offset(3, 0), p + const Offset(3, 0), ink);
    }
  }
  final k = c.looping
      ? 1.0
      : Curves.easeOutBack.transform(((t - .06) / .31).clamp(0.0, 1.0));
  if (k < .02) return;
  cv.save();
  final crest = c.capImagePt(.5, .035);
  cv.translate(crest.dx, max(31.0, crest.dy - 13) + sin(2 * pi * t) * 1.5);
  cv.rotate(c.pose.rotation);
  cv.scale(k);
  cv.drawCircle(
    Offset.zero,
    41,
    Paint()
      ..shader = Gradient.radial(Offset.zero, 41, [
        gold.withValues(alpha: .5 * a),
        gold.withValues(alpha: 0),
      ]),
  );
  final crown = Path()
    ..moveTo(-21, 10)
    ..lineTo(-26, -6)
    ..lineTo(-11, 1)
    ..lineTo(0, -14)
    ..lineTo(11, 1)
    ..lineTo(26, -6)
    ..lineTo(21, 10)
    ..quadraticBezierTo(0, 6, -21, 10)
    ..close()
    ..moveTo(-21, 14)
    ..quadraticBezierTo(0, 10, 21, 14);
  for (final w in [5.0, 2.2, .9]) {
    cv.drawPath(
      crown,
      Paint()
        ..color = (w < 1 ? const Color(0xfffffbed) : gold).withValues(
          alpha: a * (w > 3 ? .24 : 1),
        )
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = w,
    );
  }
  for (final p in [
    const Offset(-26, -6),
    const Offset(0, -14),
    const Offset(26, -6),
    Offset.zero,
  ]) {
    cv.drawCircle(p, 2.5, Paint()..color = gold.withValues(alpha: a));
  }
  cv.restore();
}

// These heads already contain open jaws. Keep light trails outside the face.
void wildCall(Canvas cv, CelebrationContext c) {
  final wolf = c.theme.id == 'kutupkurdu';
  final t = c.reduceMotion ? .45 : (c.looping ? c.loop : c.t);
  final tint = wolf ? 0x9bfaff : 0xffb844;
  final mouth = c.mouth;
  final width = c.capWidth;
  final strength = c.looping ? .62 : 1.0;
  cv.save();
  cv.clipPath(
    Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(const Rect.fromLTWH(0, -100, 680, 800))
      ..addOval(
        Rect.fromCenter(
          center: c.capCenter,
          width: width * .80,
          height: width * .78,
        ),
      ),
  );
  for (final side in [-1.0, 1.0]) {
    for (var i = 0; i < 4; i++) {
      final phase = (t * (wolf ? 1 : 2) + i / 4) % 1;
      final radius = width * (.34 + phase * .56);
      final a = sin(pi * phase) * strength;
      final start = (side < 0 ? pi : 0.0) - .52;
      final rect = Rect.fromCircle(center: mouth, radius: radius);
      for (final halo in [true, false]) {
        final paint = c.paintOf(tint, a * (halo ? .35 : .88))
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = (halo ? 6 : 2) * (1 - phase * .65);
        if (halo) paint.maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
        cv.drawArc(rect, start, 1.04, false, paint);
      }
    }
    for (int i = 0; i < 38; i++) {
      final u = (t + c.rand(i, 4)) % 1;
      final d = width * (.36 + .46 * c.rand(i, 5));
      final v = wolf ? u : 1 - u;
      final point =
          c.capCenter +
          Offset(side * d + 5 * sin(i + u * 2 * pi), width * (v * 1.55 - .51));
      cv.drawCircle(
        point,
        .7 + 1.3 * c.rand(i, 6),
        c.paintOf(tint, sin(pi * u) * strength),
      );
    }
  }
  cv.restore();
}
