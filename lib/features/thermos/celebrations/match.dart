import 'dart:math';

import 'package:flutter/rendering.dart';

import 'celebration_context.dart';

const matchIds = {'futbol', 'voleybol', 'basketbol'};
const _white = 0xffffffff;
Paint _pen(int color, double width) => Paint()
  ..color = Color(color)
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round
  ..style = PaintingStyle.stroke;
Paint _ink(int color) => Paint()..color = Color(color);

/// Keep the play above the award banner. The shot meets the target at 55%.
void drawMatch(Canvas cv, CelebrationContext c) {
  final basket = c.theme.id == 'basketbol', volley = c.theme.id == 'voleybol';
  final t = c.reduceMotion
      ? 0.55
      : c.looping
      ? c.loop
      : c.t;
  final u = ((t - .12) / .43).clamp(0.0, 1.0);
  final v = ((t - .55) / .37).clamp(0.0, 1.0);
  final recoil = sin(v * 19) * exp(-5 * v);
  final x =
      238 +
      (basket
              ? 166
              : volley
              ? 198
              : 159) *
          u -
      (basket
              ? 0
              : volley
              ? 31
              : 16) *
          v;
  final y = basket
      ? 277 - 42 * u - 168 * u * (1 - u) + 61 * min(1.0, v * 2.1)
      : volley
      ? 269 +
            21 * u -
            248 * u * (1 - u) -
            42 * sin(pi * v * 1.65).abs() * (1 - v)
      : 285 -
            23 * u -
            124 * u * (1 - u) +
            22 * v -
            14 * sin(v * pi * 2).abs() * (1 - v);
  final p = Offset(x, y);
  final r = basket
      ? 18.0
      : volley
      ? 20.0
      : 24.0 - 5 * u;
  cv.saveLayer(
    const Rect.fromLTRB(190, 60, 490, 325),
    _ink(_white)..color = const Color(_white).withValues(alpha: c.alpha),
  );
  final accent = basket
      ? 0xffff7022
      : volley
      ? 0xffffcc32
      : 0xff4ad884;
  cv.drawOval(
    Rect.fromCenter(center: Offset(x, 306), width: 2 * r, height: 7),
    _ink(0x5500203e)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
  );
  if (basket) {
    final board = RRect.fromRectAndRadius(
      const Rect.fromLTRB(365, 197, 446, 232),
      const Radius.circular(7),
    );
    cv.drawRRect(board, _ink(0x99244966));
    cv.drawRRect(board, _pen(_white, 2.5));
    cv.drawRect(const Rect.fromLTRB(386, 202, 422, 228), _pen(0xffffad60, 2));
    cv.drawOval(const Rect.fromLTWH(375, 227, 58, 13), _pen(0xff9e3212, 5));
  } else {
    final l = volley ? 277.0 : 339.0,
        right = volley ? 394.0 : 449.0,
        top = volley ? 246.0 : 228.0;
    final net = Rect.fromLTRB(l, top, right, 302);
    cv.drawRect(net, _ink(0x59082546));
    for (double i = l; i <= right; i += 9) {
      cv.drawPath(
        Path()
          ..moveTo(i, top)
          ..quadraticBezierTo(i + 14 * recoil, 269, i, 302),
        _pen(0xcaffffff, 1),
      );
    }
    for (double j = top; j <= 302; j += 8) {
      cv.drawPath(
        Path()
          ..moveTo(l, j)
          ..quadraticBezierTo(394, j + 13 * recoil, right, j),
        _pen(0xcaffffff, 1),
      );
    }
    for (final color in [0xff244863, _white]) {
      cv.drawPath(
        Path()
          ..moveTo(l, 303)
          ..lineTo(l, top)
          ..lineTo(right, top)
          ..lineTo(right, 303),
        _pen(color, color == _white ? 3 : 5),
      );
    }
    if (volley) {
      cv.drawLine(Offset(l, top + 3), Offset(right, top + 3), _pen(accent, 3));
    }
  }
  if (u > 0 && u < 1) {
    for (int j = -1; j <= 1; j++) {
      final a = p + Offset(0, j * 8.0);
      cv.drawLine(
        a - Offset(52, volley ? 47 * u - 15 : 24 * u - 13),
        a,
        _pen(0xaaffffff, j == 0 ? 4 : 1.5),
      );
    }
  }
  _ball(cv, p, r, u * 6 + v * 2, basket, volley);
  if (basket) {
    for (int i = 0; i <= 6; i++) {
      final ax = 378 + i * 8.7;
      for (final sign in [-1, 1]) {
        final end = 404 + (i - 3) * 5 + recoil * 9;
        cv.drawPath(
          Path()
            ..moveTo(ax, 237)
            ..lineTo((ax + end) / 2 + sign * 5, 254 + 5 * recoil)
            ..lineTo(end, 271 + 11 * recoil),
          _pen(0xdcffffff, 1.5),
        );
      }
    }
    for (final color in [0xffbe3811, accent, 0xffffd49b]) {
      cv.drawArc(
        const Rect.fromLTWH(375, 227, 58, 13),
        0,
        pi,
        false,
        _pen(
          color,
          color == accent
              ? 4
              : color == 0xffbe3811
              ? 6
              : 1,
        ),
      );
    }
  }
  if (v > 0 && !c.looping) {
    for (int i = 0; i < 40; i++) {
      final side = i.isEven ? 1 : -1;
      final a = Offset(
        340 + side * (91 + 24 * sin(i * 31.0 + v * 4)),
        288 - (130 + i % 7 * 36) * v + 145 * v * v - (i % 5) * 6,
      );
      cv.drawLine(
        a,
        a + Offset(5 * sin(i + v * 16), 6 * cos(i + v * 14)),
        _pen([accent, _white, 0xffffd75b][i % 3], 2.6),
      );
    }
  }
  cv.restore();
}

void _ball(
  Canvas cv,
  Offset center,
  double r,
  double rotation,
  bool basket,
  bool volley,
) {
  cv.save();
  cv.translate(center.dx, center.dy);
  cv.scale(r);
  const rect = Rect.fromLTRB(-1, -1, 1, 1);
  cv.drawCircle(Offset.zero, 1.04, _ink(0x550e213e));
  cv.clipPath(Path()..addOval(rect));
  cv.drawColor(Color(basket ? 0xfff58827 : _white), BlendMode.srcOver);
  cv.save();
  cv.rotate(rotation);
  if (basket) {
    final seam = _pen(0xff572510, .07);
    for (int k = 0; k < 2; k++) {
      cv.drawLine(const Offset(0, -1), const Offset(0, 1), seam);
      for (final d in [-1.0, 1.0]) {
        cv.drawPath(
          Path()
            ..moveTo(d, -.8)
            ..quadraticBezierTo(-.08 * d, 0, d, .8),
          seam,
        );
      }
      cv.rotate(pi / 2);
    }
    for (int j = 0; j < 175; j++) {
      cv.drawCircle(
        Offset.fromDirection(j * 2.4, sqrt(j / 175)),
        .018,
        _ink(0x6c803300),
      );
    }
  } else if (volley) {
    for (int i = 0; i < 3; i++) {
      cv.drawPath(
        Path()
          ..moveTo(0, 0)
          ..cubicTo(.18, -.44, .95, -.55, 1.1, 0)
          ..lineTo(.88, -1.1)
          ..quadraticBezierTo(-.05, -.86, 0, 0),
        _ink(0xff1855cb),
      );
      cv.drawPath(
        Path()
          ..moveTo(.06, .02)
          ..quadraticBezierTo(.62, -.56, 1.1, .13)
          ..lineTo(.87, .65)
          ..quadraticBezierTo(.52, -.13, .06, .02),
        _ink(0xffffc210),
      );
      cv.rotate(2 * pi / 3);
    }
  } else {
    for (int i = 0; i < 5; i++) {
      cv.drawLine(
        const Offset(.29, 0),
        const Offset(.86, 0),
        _pen(0xff525265, .034),
      );
      cv.drawPath(
        Path()
          ..moveTo(.69, 0)
          ..lineTo(.89, -.31)
          ..lineTo(1.13, -.22)
          ..lineTo(1.13, .22)
          ..lineTo(.89, .31)
          ..close(),
        _ink(0xff182038),
      );
      cv.rotate(2 * pi / 5);
    }
    cv.drawPath(
      Path()..addPolygon(
        List.generate(5, (i) => Offset.fromDirection(i * 2 * pi / 5, .39)),
        true,
      ),
      _ink(0xff182038),
    );
  }
  cv.restore();
  cv.drawCircle(
    Offset.zero,
    1,
    Paint()
      ..shader = const RadialGradient(
        center: Alignment(-.4, -.52),
        radius: .76,
        colors: [
          Color(0x99ffffff),
          Color(0x00ffffff),
          Color(0x10032346),
          Color(0x91001a45),
          Color(0x55ffffff),
        ],
        stops: [0, .26, .49, .88, 1],
      ).createShader(rect),
  );
  cv.restore();
}
