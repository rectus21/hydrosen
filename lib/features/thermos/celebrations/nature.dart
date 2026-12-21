import 'dart:math';

import 'package:flutter/rendering.dart';

import 'celebration_context.dart';

const natureScenes = <String, SignatureCelebration>{
  'sincap': _draw,
  'tilki': _draw,
  'kardanadam': _draw,
  'karpuz': _draw,
  'tavsan': _draw,
  'ayi': _draw,
  'kirpi': _draw,
  'maymun': _draw,
  'geyik': _draw,
  'fil': _draw,
  'ejderha': _draw,
  'maviejderha': _draw,
  'ahtapot': _draw,
  'deve': _draw,
  'zurafa': _draw,
};
const _tau = pi * 2;
const _white = 0xffffffff;
Paint _paint(int color) => Paint()..color = Color(color);
Paint _line(int color, double w) => _paint(color)
  ..strokeWidth = w
  ..style = PaintingStyle.stroke
  ..strokeCap = StrokeCap.round;
Paint _gloss(Rect bounds, int light, int mid, int dark) =>
    Paint()
      ..shader = RadialGradient(
        center: const Alignment(-.34, -.5),
        radius: .82,
        colors: [Color(light), Color(mid), Color(dark)],
      ).createShader(bounds);
void _draw(Canvas cv, CelebrationContext c) {
  if (c.alpha <= 0) return;
  final scene = _Scene(cv, c);
  cv.saveLayer(
    const Rect.fromLTRB(170, 0, 510, 335),
    _paint(_white)..color = const Color(_white).withValues(alpha: c.alpha),
  );
  scene.draw();
  cv.restore();
}

class _Scene {
  _Scene(this.cv, this.c)
    : t = c.reduceMotion
          ? 0.52
          : c.looping
          ? c.loop
          : c.t;
  final Canvas cv;
  final CelebrationContext c;
  final double t;
  double get phase => _tau * t;
  String get id => c.theme.id;
  void draw() {
    switch (id) {
      case 'sincap':
      case 'tilki':
        tail();
        break;
      case 'kardanadam':
        scarf();
        break;
      case 'fil':
      case 'ejderha':
      case 'maviejderha':
        breath();
        break;
      case 'deve':
      case 'zurafa':
        grove();
        break;
      default:
        if (id == 'ayi') honey();
        if (id == 'kirpi') apples();
    }
    if (!{'fil', 'ejderha', 'maviejderha'}.contains(id)) sides();
  }

  void at(Offset p, double angle, double scale, void Function() draw) {
    cv.save();
    cv.translate(p.dx, p.dy);
    cv.rotate(angle);
    cv.scale(scale);
    draw();
    cv.restore();
  }

  void tail() {
    final fox = id == 'tilki';
    final base = c.capImagePt(.64, .91);
    at(base, .13 * sin(phase * 2), .9, () {
      final fur = Path()
        ..moveTo(-12, 3)
        ..cubicTo(28, 52, 95, 30, 96, -27)
        ..cubicTo(
          99,
          -65,
          fox ? 78 : 46,
          fox ? -78 : -94,
          fox ? 100 : 47,
          fox ? -104 : -53,
        )
        ..cubicTo(fox ? 34 : 49, -71, 70, 2, -12, 3);
      cv.drawPath(
        fur,
        _gloss(
          fur.getBounds(),
          0xffffdf85,
          fox ? 0xffff8224 : 0xffde6d27,
          0xff843113,
        ),
      );
      cv.clipPath(fur);
      if (fox) {
        cv.drawPath(
          Path()
            ..moveTo(40, -52)
            ..lineTo(69, -42)
            ..lineTo(67, -50)
            ..lineTo(83, -38)
            ..lineTo(81, -47)
            ..lineTo(104, -29)
            ..lineTo(113, -110)
            ..lineTo(40, -110)
            ..close(),
          _paint(0xffffebc4),
        );
      }
      for (int i = 0; i < 65; i++) {
        final x = 92 * c.rand(i, 1), y = 31 - 118 * c.rand(i, 2);
        cv.drawPath(
          Path()
            ..moveTo(x, y)
            ..quadraticBezierTo(x + 13, y - 2, x + 16, y - 15),
          _line(i.isEven ? 0x66fff2b8 : 0x3380230a, .9),
        );
      }
    });
    c.drawCapOver(cv);
  }

  void scarf() {
    final p = c.capImagePt(.5, .95);
    at(p, c.pose.rotation, 1, () {
      final wave = 13 * sin(phase * 2);
      final strip = Path()
        ..moveTo(38, 4)
        ..cubicTo(73, 45, 74, wave, 104, 24 + wave);
      cv.drawPath(strip, _line(0xff791522, 22));
      cv.drawPath(strip, _line(0xffe33938, 18));
      for (int i = 0; i < 6; i++) {
        final end = Offset(98 + i * 2, 30 + wave);
        cv.drawLine(end, end + Offset(5 + i * .7, 9), _line(0xffac2029, 2));
      }
      final wrap = Path()
        ..moveTo(-53, -9)
        ..quadraticBezierTo(0, 2, 53, -9)
        ..lineTo(51, 10)
        ..quadraticBezierTo(0, 22, -51, 10)
        ..close();
      cv.drawPath(
        wrap,
        _gloss(wrap.getBounds(), 0xffff8272, 0xffdc2838, 0xff95122b),
      );
      for (int i = -49; i < 51; i += 4) {
        final h = -i * i * .002;
        cv.drawLine(
          Offset(i - 1, h),
          Offset(i + 1, h + 13),
          _line(0x66ffb097, 1.4),
        );
      }
      orb(const Offset(45, 6), 13, 0xffe93543, 0xff821026);
    });
  }

  void orb(Offset p, double r, int mid, int dark) {
    final b = Rect.fromCircle(center: p, radius: r);
    cv.drawOval(b, _gloss(b, 0xfffaffef, mid, dark));
    cv.drawCircle(p - Offset(.3 * r, .48 * r), r * .13, _paint(0xcfffffff));
  }

  void breath() {
    final water = id == 'fil', ice = id == 'maviejderha';
    final p = water ? c.capImagePt(.51, .27) : c.capImagePt(.55, .72);
    final length = (water ? 107 : 111) * (.84 + .14 * sin(2 * phase));
    at(p, water ? -.08 : .09 * sin(phase * 2), 1, () {
      if (ice) cv.scale(-1, 1);
      if (!water) {
        for (int i = 0; i < 4; i++) {
          final h = 26.0 - i * 5,
              dx = length * (1 - i * .15),
              s = h * sin(phase * 4 + i);
          final tongue = Path()
            ..moveTo(0, 0)
            ..cubicTo(dx * .35, -6, dx * .43, -2 * h, dx, s)
            ..quadraticBezierTo(dx * .8, s + 6, dx * .65, h * .24)
            ..lineTo(dx * .84, h)
            ..cubicTo(dx * .53, h * .58, dx * .3, 12, 0, 0);
          cv.drawPath(
            tongue,
            _paint(
              (ice
                  ? const [0x881075ff, 0xcc34cdff, 0xffabfbff, _white]
                  : const [0x99ff4a00, 0xffff7e00, 0xffffcf24, 0xfffff4be])[i],
            ),
          );
        }
      }
      for (int i = 0; i < (water ? 38 : 27); i++) {
        final k = (c.rand(i, 4) + (c.looping ? 1 : 3) * t) % 1;
        final spread = c.rand(i, 5) - .5;
        final q = Offset(
          length * k,
          water ? (-188 * k + 216 * k * k + spread * 60 * k) : k * spread * 66,
        );
        final r = (water ? 5 : 3.5) * (.32 + c.rand(i, 2)) * sin(pi * k);
        if (water) {
          orb(q, r, 0xff75dfff, 0xff138dd8);
        } else if (ice) {
          at(q, k * 6, r, () {
            cv.drawPath(
              Path()
                ..moveTo(-2, 0)
                ..lineTo(0, -1)
                ..lineTo(2, 0)
                ..lineTo(0, 1)
                ..close(),
              _paint(0xffd5fcff),
            );
            cv.drawLine(
              const Offset(-2, 0),
              const Offset(2, 0),
              _line(0xff4ebff5, .4),
            );
          });
        } else {
          cv.drawLine(
            q,
            q + Offset(r * 1.8, -r),
            _line(i.isEven ? 0xffffdf63 : 0xffff7728, r),
          );
        }
      }
    });
  }

  void leaf(double length, int color) {
    final path = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(length * .32, -length * .45, length, 0)
      ..quadraticBezierTo(length * .46, length * .38, 0, 0);
    cv.drawPath(path, _gloss(path.getBounds(), 0xffffe897, color, 0xff535616));
    cv.drawLine(Offset.zero, Offset(length * .88, 0), _line(0x99fff9b5, .9));
  }

  void grove() {
    final palm = id == 'deve';
    if (palm) {
      for (int i = 3; i > 0; i--) {
        cv.drawOval(
          Rect.fromCenter(
            center: const Offset(340, 276),
            width: 64 * i + 8 * sin(phase + i),
            height: 10.0 * i,
          ),
          _paint([0, 0xff9cfff4, 0xff28cad1, 0xffffd18a][i]),
        );
      }
    }
    for (final d in [-1.0, 1.0]) {
      at(Offset(340 + d * 93, palm ? 277 : 229), .07 * sin(phase + d), 1, () {
        cv.scale(d, 1);
        final trunk = Path()
          ..moveTo(0, 0)
          ..quadraticBezierTo(29, -55, 8, -97);
        cv.drawPath(trunk, _line(0xff804420, 9));
        cv.drawPath(trunk, _line(0xffc48037, 4));
        cv.translate(8, -97);
        for (final side in [-1.0, 1.0]) {
          cv.save();
          cv.scale(side, 1);
          if (palm) {
            for (int j = 0; j < 3; j++) {
              at(Offset.zero, -.85 + j * .57, 1, () {
                final path = Path()
                  ..moveTo(0, 0)
                  ..quadraticBezierTo(20, -23, 38, 12)
                  ..quadraticBezierTo(20, -4, 0, 0);
                cv.drawPath(
                  path,
                  _gloss(path.getBounds(), 0xffdfec76, 0xff83b737, 0xff296533),
                );
                for (int m = 1; m < 10; m++) {
                  final u = m / 10;
                  final pt = Offset(38 * u, 12 * u * u - 30 * u * (1 - u));
                  cv.drawLine(
                    pt,
                    pt + Offset(4, 8 * sin(u * pi)),
                    _line(0xff53832c, 1.5),
                  );
                }
              });
            }
          } else {
            for (int j = 0; j < 3; j++) {
              final p = Offset(j * 12, -14.0 + j * 6);
              cv.drawLine(const Offset(0, 18), p, _line(0xff804420, 3));
              for (int m = 0; m < 7; m++) {
                at(p, m * .8, 1, () {
                  leaf(12, 0xff88ba32);
                });
              }
            }
          }
          cv.restore();
        }
      });
    }
  }

  void apples() {
    for (int i = -1; i <= 1; i++) {
      final k = ((t - .09 * (i + 1)) / .32).clamp(0.0, 1.0);
      final pos = c.capImagePt(.5 + i * .17, .16 + .06 * i.abs());
      at(
        pos - Offset(0, 48 * (1 - k * k) + 7 * sin(k * pi * 3).abs() * (1 - k)),
        i * .27,
        1,
        () {
          cv.drawLine(
            const Offset(0, -9),
            const Offset(3, -18),
            _line(0xff62311a, 2),
          );
          at(const Offset(2, -14), -.24, 1, () {
            leaf(12, 0xff7bc139);
          });
          for (final d in [-3.5, 3.5]) {
            final box = Rect.fromCenter(
              center: Offset(d, 0),
              width: 18,
              height: 23,
            );
            cv.drawOval(box, _gloss(box, 0xffffac75, 0xfff72826, 0xff991429));
          }
          cv.drawOval(const Rect.fromLTWH(-8, -7, 3, 5), _paint(0xafffffff));
        },
      );
    }
  }

  void honey() {
    at(Offset(340, 254 + 5 * sin(phase)), .08 * sin(phase), 1, () {
      final jar = RRect.fromRectAndRadius(
        const Rect.fromLTRB(-27, -19, 27, 24),
        const Radius.circular(16),
      );
      cv.drawRRect(
        jar,
        _gloss(jar.outerRect, 0xffffdb69, 0xffec930c, 0xff9f3c09),
      );
      cv.drawRRect(jar, _line(0xdffff9d2, 2));
      cv.drawLine(
        const Offset(-19, -18),
        const Offset(19, -18),
        _line(0xff934409, 11),
      );
      for (int i = -2; i <= 2; i++) {
        cv.drawLine(
          Offset(i * 9, -18),
          Offset(i * 9, -10 + 6 * sin(i * 2 + phase)),
          _line(0xffffc32b, 10),
        );
      }
      cv.drawOval(const Rect.fromLTWH(-21, -24, 42, 9), _paint(0xffffed95));
      cv.drawLine(
        const Offset(-21, 2),
        const Offset(-19, 10),
        _line(0xaaffffff, 3),
      );
    });
  }

  void sides() {
    final bubbles = id == 'ahtapot', snow = id == 'kardanadam';
    for (
      int i = 0;
      i <
          (snow
              ? 20
              : bubbles
              ? 14
              : 6);
      i++
    ) {
      final d = i.isEven ? 1.0 : -1.0;
      final stride = snow
          ? .1
          : bubbles
          ? 1 / 7
          : 1 / 3;
      final k = (t + (i ~/ 2) * stride + (i.isEven ? 0 : .14)) % 1;
      final rise = bubbles || id == 'maymun' || id == 'geyik' || id == 'ayi';
      final x = 340 + d * (105 + 13 * sin(k * _tau + i));
      final y = 79 + (rise ? 1 - k : k) * 218;
      at(
        Offset(x, y),
        .56 * sin(phase + i),
        min(1.0, sin(pi * k) * 2) * (.65 + c.rand(i, 1) * .43),
        () {
          switch (id) {
            case 'ahtapot':
              final r = 6 + c.rand(i, 7) * 13;
              final b = Rect.fromCircle(center: Offset.zero, radius: r);
              cv.drawOval(b, _gloss(b, 0x8cffffff, 0x224ccfff, 0xacef94ff));
              cv.drawOval(b, _line(0xbdabffff, 1.5));
              cv.drawArc(b.deflate(3), 3.5, 1, false, _line(_white, 2));
              break;
            case 'karpuz':
              for (final (r, col) in [
                (23.0, 0xff177f49),
                (20.0, 0xffe3ffa4),
                (17.0, 0xfffc3945),
              ]) {
                cv.drawArc(
                  Rect.fromCircle(center: Offset.zero, radius: r),
                  0,
                  pi,
                  true,
                  _paint(col),
                );
              }
              for (int j = -1; j <= 1; j++) {
                cv.drawOval(
                  Rect.fromCenter(
                    center: Offset(j * 8, 10.0 - 4 * j.abs()),
                    width: 2.3,
                    height: 4,
                  ),
                  _paint(0xff471a23),
                );
              }
              orb(const Offset(14, 23), 3, 0xffff6973, 0xffc42536);
              break;
            case 'maymun':
              final banana = Path()
                ..moveTo(-19, -8)
                ..cubicTo(-15, 18, 17, 22, 20, -9)
                ..quadraticBezierTo(0, 9, -19, -8);
              cv.drawPath(
                banana,
                _gloss(banana.getBounds(), 0xfffff8a3, 0xffffd122, 0xffcb6906),
              );
              cv.drawPath(
                Path()
                  ..moveTo(-15, -3)
                  ..quadraticBezierTo(0, 16, 15, -2),
                _line(0xffffed79, 2),
              );
              cv.drawLine(
                const Offset(19, -7),
                const Offset(21, -12),
                _line(0xff966417, 3),
              );
              break;
            case 'tavsan':
              final carrot = Path()
                ..moveTo(-9, -10)
                ..quadraticBezierTo(0, -18, 9, -10)
                ..quadraticBezierTo(10, 2, 0, 21)
                ..quadraticBezierTo(-10, 0, -9, -10);
              cv.drawPath(
                carrot,
                _gloss(carrot.getBounds(), 0xffffd86d, 0xffff8320, 0xffc34408),
              );
              for (final a in [-2.2, -1.5, -.9]) {
                at(const Offset(0, -12), a, 1, () {
                  leaf(14, 0xff8ace26);
                });
              }
              for (int j = 0; j < 3; j++) {
                cv.drawLine(
                  Offset(-7.0 + j * 2, -7.0 + j * 6),
                  Offset(-2.0 + j, -6.0 + j * 6),
                  _line(0x8883340a, 1),
                );
              }
              break;
            case 'geyik':
            case 'ayi':
              final bee = id == 'ayi';
              for (final side in [-1.0, 1.0]) {
                cv.save();
                cv.scale(side * (.62 + .37 * sin(phase * 7 + i)), 1);
                for (final box in [
                  const Rect.fromLTWH(0, -16, 19, 18),
                  const Rect.fromLTWH(1, 0, 13, 12),
                ]) {
                  cv.drawOval(
                    box,
                    _gloss(
                      box,
                      _white,
                      bee
                          ? 0xc2beffff
                          : i.isEven
                          ? 0xfff29439
                          : 0xff60dfff,
                      bee ? 0x99ffffff : 0xff643c86,
                    ),
                  );
                }
                cv.restore();
              }
              cv.drawLine(
                const Offset(0, -7),
                const Offset(0, 7),
                _line(0xff562c24, bee ? 11 : 3),
              );
              if (bee) {
                for (final y in [-2.0, 4.0]) {
                  cv.drawLine(
                    Offset(-4, y),
                    Offset(4, y),
                    _line(0xffffbd27, 3),
                  );
                }
              }
              break;
            case 'kardanadam':
              for (int j = 0; j < 3; j++) {
                cv.drawLine(
                  Offset.fromDirection(j * pi / 3, 6),
                  Offset.fromDirection(j * pi / 3, -6),
                  _line(_white, 1.5),
                );
              }
              break;
            case 'tilki':
            case 'sincap':
            case 'zurafa':
              leaf(19, id == 'zurafa' ? 0xff93cd3b : 0xffec6823);
              break;
            default:
              orb(Offset.zero, 3, 0xffffdc74, 0xfff59413);
          }
        },
      );
    }
  }
}
