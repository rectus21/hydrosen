import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/accessory.dart';

class AccessoryArt extends CustomPainter {
  const AccessoryArt(this.item);
  final Accessory item;
  @override
  void paint(Canvas c, Size size) {
    c.save();
    c.translate(size.width / 2, size.height / 2);
    c.scale(math.min(size.width / 100, size.height / 60));
    void jewel(Path p, int light, int dark, int rim) {
      final bounds = p.getBounds();
      c.drawShadow(p, const Color(0x88072c43), 3, false);
      c.drawPath(
        p,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(light), Color(dark)],
          ).createShader(bounds),
      );
      c.drawPath(
        p,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeJoin = StrokeJoin.round
          ..color = Color(rim),
      );
    }

    void glint(double x, double y, double r) {
      c.drawOval(
        Rect.fromCenter(center: Offset(x, y), width: r * 2, height: r),
        Paint()..color = const Color(0xdfffffff),
      );
    }

    void pair(void Function() draw) {
      c.save();
      draw();
      c.scale(-1, 1);
      draw();
      c.restore();
    }

    void pin() {
      jewel(
        Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: 10)),
        0xfffff3a0,
        0xffe9871a,
        0xffac561b,
      );
      glint(-2, -4, 4);
    }

    switch (item) {
      case Accessory.bow:
        pair(() {
          jewel(
            Path()
              ..moveTo(0, -6)
              ..cubicTo(40, -35, 44, -24, 44, 0)
              ..cubicTo(44, 30, 30, 26, 0, 7)
              ..close(),
            0xffff9881,
            0xffd91849,
            0xffa52244,
          );
          c.drawPath(
            Path()
              ..moveTo(8, 0)
              ..quadraticBezierTo(40, -13, 30, 3)
              ..lineTo(9, 5)
              ..close(),
            Paint()..color = const Color(0x88a91547),
          );
          glint(33, -16, 5);
        });
        pin();
      case Accessory.star:
        pair(() {
          jewel(
            Path()
              ..moveTo(0, -9)
              ..lineTo(44, -15)
              ..lineTo(36, 1)
              ..lineTo(44, 17)
              ..lineTo(0, 11)
              ..close(),
            0xff65c7ff,
            0xff374fc2,
            0xff284394,
          );
        });
        final star = Path();
        for (int i = 0; i < 10; i++) {
          final angle = math.pi * i / 5;
          final r = i.isEven ? 28.0 : 15.0;
          final x = r * math.sin(angle), y = -r * math.cos(angle);
          if (i == 0) {
            star.moveTo(x, y);
          } else {
            star.lineTo(x, y);
          }
        }
        jewel(star..close(), 0xfffffda2, 0xffff9d0a, 0xffbf6512);
        glint(-8, -7, 6);
      case Accessory.leaf:
        pair(() {
          jewel(
            Path()
              ..moveTo(0, 10)
              ..quadraticBezierTo(-1, -22, 43, -23)
              ..quadraticBezierTo(42, 23, 0, 10)
              ..close(),
            0xffc4ff68,
            0xff00966e,
            0xff00715b,
          );
          c.drawLine(
            const Offset(5, 8),
            const Offset(33, -14),
            Paint()
              ..strokeCap = StrokeCap.round
              ..strokeWidth = 3
              ..color = const Color(0xaaffffbf),
          );
        });
        c.translate(0, 10);
        pin();
      case Accessory.heart:
        pair(() {
          jewel(
            Path()
              ..moveTo(10, -10)
              ..quadraticBezierTo(26, -8, 47, -20)
              ..quadraticBezierTo(47, -5, 36, -2)
              ..lineTo(42, -2)
              ..quadraticBezierTo(39, 10, 26, 10)
              ..lineTo(30, 13)
              ..quadraticBezierTo(22, 20, 8, 14)
              ..close(),
            0xffffffff,
            0xffa2e2ff,
            0xff5581ac,
          );
        });
        jewel(
          Path()
            ..moveTo(0, -12)
            ..cubicTo(18, -37, 48, -6, 0, 26)
            ..cubicTo(-48, -6, -18, -37, 0, -12)
            ..close(),
          0xffff8bb4,
          0xffd60249,
          0xffac174a,
        );
        glint(-11, -10, 5);
      case Accessory.gem:
        jewel(
          Path()
            ..moveTo(-36, -6)
            ..lineTo(-22, -23)
            ..lineTo(22, -23)
            ..lineTo(36, -6)
            ..lineTo(0, 27)
            ..close(),
          0xffafffff,
          0xff352bc7,
          0xff394baf,
        );
        c.drawPath(
          Path()
            ..moveTo(-35, -6)
            ..lineTo(35, -6)
            ..moveTo(-21, -22)
            ..lineTo(-13, -6)
            ..lineTo(0, -22)
            ..lineTo(13, -6)
            ..lineTo(21, -22)
            ..moveTo(-13, -6)
            ..lineTo(0, 25)
            ..lineTo(13, -6),
          Paint()
            ..color = const Color(0xbaffffff)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
        glint(-21, -13, 5);
    }
    c.restore();
  }

  @override
  bool shouldRepaint(AccessoryArt oldDelegate) => item != oldDelegate.item;
}
