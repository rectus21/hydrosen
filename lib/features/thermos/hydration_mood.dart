import 'dart:math' as math;
import 'dart:ui';

enum HydrationMood {
  thirsty,
  curious,
  cheerful,
  excited,
  goal;

  static HydrationMood at(double progress) {
    if (progress >= 1) return goal;
    if (progress >= .75) return excited;
    if (progress >= .5) return cheerful;
    if (progress >= .25) return curious;
    return thirsty;
  }

  // Work in the normal panda sprite's 320-unit reference frame. The blink
  // sprite shares its muzzle and cheeks, but the puffed-cheek sip does not.
  void draw(Canvas canvas, Rect rect, bool blink, double time) {
    if (this == goal) return;
    canvas.save();
    canvas.translate(rect.left, rect.top + rect.width * 18 / 480);
    canvas.scale(rect.width / 300);
    canvas.translate(-10, 0);
    final p = Paint()..strokeCap = StrokeCap.round;
    void dot(double x, double y, double r, int color) =>
        canvas.drawCircle(Offset(x, y), r, p..color = Color(color));
    void line(Path path, double width, int color) {
      canvas.drawPath(
        path,
        p
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..color = Color(color),
      );
      p.style = PaintingStyle.fill;
    }

    void star(double x, double y, double r) {
      final path = Path()
        ..moveTo(x, y - r)
        ..quadraticBezierTo(x + 1, y - 1, x + r * .78, y)
        ..quadraticBezierTo(x + 1, y + 1, x, y + r)
        ..quadraticBezierTo(x - 1, y + 1, x - r * .78, y)
        ..quadraticBezierTo(x - 1, y - 1, x, y - r);
      line(path, 3, 0xfff8ac29);
      canvas.drawPath(path, p..color = const Color(0xfffffac2));
    }

    final wave = math.sin(time * 3);
    if (this != curious) {
      // Soft muzzle and a small, pursed mouth.
      canvas.save();
      canvas.translate(160, 208);
      canvas.scale(1, .48);
      canvas.drawCircle(
        Offset.zero,
        39,
        p
          ..shader = Gradient.radial(
            Offset.zero,
            39,
            [
              const Color(0xfff8eae1),
              const Color(0xfff8eae1),
              const Color(0x00f8eae1),
            ],
            [0, .7, 1],
          ),
      );
      canvas.restore();
      p.shader = null;
    }
    if (this == thirsty) {
      dot(160, 208, 9, 0xff552d21);
      dot(160, 212, 4, 0xffec9983);
      for (final s in [-1, 1]) {
        line(
          Path()
            ..moveTo(160 + s * 34, 101)
            ..quadraticBezierTo(160 + s * 42, 111, 160 + s * 57, 108),
          6,
          0xff654337,
        );
      }
      canvas.translate(304, 112 + wave * 5);
      final drop = Path()
        ..moveTo(0, -29)
        ..cubicTo(4, -18, 21, -3, 21, 9)
        ..cubicTo(21, 37, -21, 37, -21, 9)
        ..cubicTo(-21, -3, -4, -18, 0, -29);
      line(drop, 5, 0xffffffff);
      canvas.drawPath(
        drop,
        p
          ..shader = Gradient.linear(
            const Offset(-6, -20),
            const Offset(10, 28),
            [const Color(0xff9af7ff), const Color(0xff098bd7)],
          ),
      );
      p.shader = null;
      dot(-8, 6, 5, 0xdfffffff);
    } else if (this == curious) {
      line(
        Path()
          ..moveTo(199, 103)
          ..quadraticBezierTo(213, 88, 231, 102),
        6,
        0xff694a41,
      );
      if (!blink) dot(105, 175, 4, 0xffffffff);
    } else {
      final excited = this == HydrationMood.excited;
      canvas.save();
      canvas.translate(160, 201);
      canvas.scale(excited ? 1.2 : 1.0, excited ? 1.35 : 1.0);
      final mouth = Path()
        ..moveTo(-24, 0)
        ..quadraticBezierTo(0, 12, 24, 0)
        ..cubicTo(19, 33, -18, 33, -24, 0);
      canvas.drawPath(mouth, p..color = const Color(0xff58291e));
      canvas.drawPath(
        Path()
          ..moveTo(-14, 17)
          ..quadraticBezierTo(0, 7, 14, 17)
          ..quadraticBezierTo(0, 30, -14, 17),
        p..color = const Color(0xffff8d88),
      );
      canvas.restore();

      for (final s in [-1, 1]) {
        for (int i = 0; i < 3; i++) {
          final x = 160 + s * (81.0 + i * 10);
          canvas.drawLine(
            Offset(x, 224),
            Offset(x + 4, 215),
            p
              ..strokeWidth = 4
              ..color = const Color(0xb5f37d78),
          );
        }
        if (excited) {
          if (!blink) star(160 + s * 55, 158, 9);
          star(160 + s * 166, 146 + s * 17 + wave * 5, 16 + 3 * wave * s);
          star(160 + s * 178, 175 + s * 17, 8);
        }
      }
    }
    canvas.restore();
  }
}
