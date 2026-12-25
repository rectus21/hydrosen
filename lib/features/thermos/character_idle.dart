import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/animation.dart';
import 'package:flutter/rendering.dart';

import 'celebrations/celebration_context.dart';
import 'celebrations/fx_sprites.dart';

enum IdleAction {
  yawn,
  groom,
  listen,
  bounce,
  bubbles,
  embers,
  twinkle,
  doze,
  flutter,
  peek,
}

/// Uses the bottle's existing frame clock. No repeating timer or extra ticker.
class IdleSequence {
  final _random = math.Random();
  double _start = 3.2;
  int _turn = 0;

  void reset(double now, {bool afterDrag = false}) {
    // Allow the water and the cap to settle after a swipe.
    _start = now + (afterDrag ? 7.0 : 3.2);
    _turn = 0;
  }

  IdleMoment? sample(String id, double now) {
    if (now < _start) return null;
    final action = _turn % 3 == 1 ? IdleAction.peek : IdleMoment.signature(id);
    final t = (now - _start) / IdleMoment.duration(action);
    if (t >= 1) {
      _turn++;
      _start = now + 9 + _random.nextDouble() * 7;
      return null;
    }
    return IdleMoment(action, t, _turn.isEven ? 1 : -1);
  }
}

class IdleMoment {
  const IdleMoment(this.action, this.t, this.side);
  final IdleAction action;
  final double t, side;

  static double duration(IdleAction action) => switch (action) {
    IdleAction.groom || IdleAction.doze || IdleAction.yawn => 3.2,
    IdleAction.bounce => 1.9,
    _ => 2.45,
  };

  static IdleAction signature(String id) => switch (id) {
    'bengal' => IdleAction.groom,
    'korates' => IdleAction.embers,
    'kutupkurdu' => IdleAction.listen,
    'kuzeykartali' => IdleAction.peek,
    'demirboga' => IdleAction.doze,
    'panda' => IdleAction.yawn,
    'kedi' || 'pofuduk' => IdleAction.groom,
    'kopek' || 'tavsan' || 'tilki' => IdleAction.listen,
    'futbol' ||
    'basketbol' ||
    'voleybol' ||
    'maymun' ||
    'sincap' ||
    'civciv' ||
    'penguen' ||
    'yarisarabasi' => IdleAction.bounce,
    'ahtapot' ||
    'fok' ||
    'balina' ||
    'okyanus' ||
    'susamuru' ||
    'fil' ||
    'klasik' ||
    'maviejderha' => IdleAction.bubbles,
    'ejderha' || 'karaejderha' || 'kamp' => IdleAction.embers,
    'baykus' ||
    'gece' ||
    'koyun' ||
    'ayi' ||
    'koala' ||
    'aslan' ||
    'bulut' ||
    'inek' ||
    'deve' => IdleAction.doze,
    'karpuz' ||
    'cilek' ||
    'yesilelma' ||
    'avokado' ||
    'kaktus' ||
    'limon' ||
    'zurafa' ||
    'geyik' ||
    'kirpi' => IdleAction.flutter,
    _ => IdleAction.twinkle,
  };

  double _pulse(double a, double b) {
    final u = ((t - a) / (b - a)).clamp(0.0, 1.0);
    return .5 - .5 * math.cos(2 * math.pi * u);
  }

  double get _ease => _pulse(0, 1);
  bool get closed => switch (action) {
    IdleAction.yawn => t > .22 && t < .76,
    IdleAction.groom => t > .18 && t < .82,
    IdleAction.doze => t > .17 && t < .79,
    IdleAction.listen => t > .50 && t < .58,
    _ => false,
  };
  bool get smile => action == IdleAction.bounce && t > .21 && t < .77;

  CapPose pose(double lean) {
    final s = side * _ease;
    final (turn, lift, scale) = switch (action) {
      IdleAction.yawn => (-.075 * s, -2.0 * _ease, .047 * _ease),
      IdleAction.groom => (-.105 * s, 2.0 * _ease, -.025 * _ease),
      IdleAction.listen => (
        side * (.135 * _pulse(.02, .65) - .085 * _pulse(.50, .98)),
        0.0,
        0.0,
      ),
      IdleAction.bounce => (
        .1 * s * math.sin(t * 4 * math.pi),
        -5.0 * (_pulse(.14, .52) + .65 * _pulse(.55, .91)),
        .04 * _ease * math.sin(4 * math.pi * t),
      ),
      IdleAction.doze => (.12 * s, 2.0 * _ease, -.04 * _ease),
      IdleAction.peek => (
        side * (.12 * _pulse(0, .6) - .09 * _pulse(.42, 1)),
        0.0,
        .03 * _ease,
      ),
      IdleAction.embers => (-.085 * s, -1.5 * _ease, .04 * _pulse(.04, .6)),
      _ => (.085 * s * math.sin(t * math.pi * 2), -2.0 * _ease, .023 * _ease),
    };
    return CapPose(rotation: turn + lean * .37, dy: lift, scale: 1 + scale);
  }

  /// Draw the face normally, even on web renderers that drop textured meshes.
  /// Each ear moves along its hinge, so the join stays fixed during a flick.
  void drawListening(
    Canvas canvas,
    String id,
    ui.Image image,
    Rect src,
    Rect dst,
  ) {
    final left =
        _pulse(.06, .38) - .42 * _pulse(.36, .55) + .55 * _pulse(.58, .81);
    final right =
        _pulse(.23, .56) - .36 * _pulse(.54, .72) + .61 * _pulse(.72, .97);
    final ink = Paint()..filterQuality = FilterQuality.medium;
    final dog = id == 'kopek';
    final rabbit = id == 'tavsan';
    final center = dst.center.dx;
    final apex = dst.top + dst.height * (rabbit ? .29 : .12);
    final edge = dst.top + dst.height * (rabbit ? .53 : .40);
    final inset = dst.width * .235;
    final face = dog
        ? (Path()..addRect(
            Rect.fromLTRB(
              dst.left + inset,
              dst.top,
              dst.right - inset,
              dst.bottom,
            ),
          ))
        : (Path()
            ..moveTo(dst.left, edge)
            ..lineTo(center, apex)
            ..lineTo(dst.right, edge)
            ..lineTo(dst.right, dst.bottom)
            ..lineTo(dst.left, dst.bottom)
            ..close());
    canvas.save();
    canvas.clipPath(face, doAntiAlias: false);
    canvas.drawImageRect(image, src, dst, ink);
    canvas.restore();

    for (final dir in [-1.0, 1.0]) {
      final flick = dir == side ? right : left;
      canvas.save();
      if (dog) {
        final x = dir < 0 ? dst.left + inset : dst.right - inset;
        canvas.translate(x, 0);
        canvas.skew(0, -dir * flick * .31);
        canvas.translate(-x, 0);
        canvas.clipRect(
          Rect.fromLTRB(
            dir < 0 ? dst.left : x,
            dst.top,
            dir < 0 ? x : dst.right,
            dst.bottom,
          ),
          doAntiAlias: false,
        );
      } else {
        final angle = dir * math.atan2(edge - apex, dst.width / 2);
        canvas.translate(center, apex);
        canvas.rotate(angle);
        canvas.skew(-dir * flick * (rabbit ? .23 : .16), 0);
        canvas.rotate(-angle);
        canvas.translate(-center, -apex);
        final x = dir < 0 ? dst.left : dst.right;
        canvas.clipPath(
          Path()
            ..moveTo(center, apex)
            ..lineTo(x, edge)
            ..lineTo(x, dst.top)
            ..lineTo(center, dst.top)
            ..close(),
          doAntiAlias: false,
        );
      }
      canvas.drawImageRect(image, src, dst, ink);
      canvas.restore();
    }
  }

  void paint(Canvas canvas, Rect rect, String id) {
    canvas.save();
    canvas.translate(rect.center.dx, rect.top);
    canvas.scale(rect.width * side / 256, rect.height / 256);
    switch (action) {
      case IdleAction.yawn:
        final open = _pulse(.12, .87);
        if (open > 0) {
          canvas.save();
          canvas.translate(0, 189);
          canvas.scale(1, open);
          const mouth = Rect.fromLTRB(-21, -10, 21, 22);
          canvas.drawOval(
            mouth,
            Paint()
              ..shader = const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xff271316), Color(0xff8d3733)],
              ).createShader(mouth),
          );
          canvas.clipPath(Path()..addOval(mouth));
          canvas.drawOval(
            const Rect.fromLTWH(-18, 9, 36, 21),
            Paint()..color = const Color(0xffff9293),
          );
          canvas.restore();
        }
        _particles(canvas, IdleAction.doze);
      case IdleAction.groom:
        final paw = FxSprites.get('${id}_paw');
        if (paw == null) break;
        final raise = Curves.easeInOut.transform((_ease * 2.1).clamp(0.0, 1.0));
        final lick = _pulse(.29, .44) + _pulse(.48, .63);
        canvas.save();
        canvas.translate(
          -77 + 47 * raise,
          269 - 50 * raise - 7 * _pulse(.67, .82),
        );
        canvas.rotate(.48 + .22 * _pulse(.66, .82));
        canvas.scale(raise);
        canvas.clipRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-30, -31, 60, 79),
            const Radius.circular(26),
          ),
        );
        canvas.drawImageRect(
          paw,
          Rect.fromLTWH(0, 0, paw.width.toDouble(), paw.height.toDouble()),
          const Rect.fromLTWH(-31, -31, 62, 98),
          Paint()..filterQuality = FilterQuality.medium,
        );
        canvas.restore();
        if (lick > 0) {
          canvas.drawLine(
            const Offset(0, 203),
            Offset(-15 * lick, 203 + 13 * lick),
            Paint()
              ..color = const Color(0xfff2818b)
              ..strokeWidth = 9 * math.sqrt(lick)
              ..strokeCap = StrokeCap.round,
          );
        }
      case IdleAction.listen:
      case IdleAction.bounce:
      case IdleAction.peek:
        break;
      default:
        _particles(canvas, action);
    }
    canvas.restore();
  }

  void _particles(Canvas canvas, IdleAction kind) {
    for (int i = 0; i < 3; i++) {
      final k = ((t - i * .17) / .65).clamp(0.0, 1.0);
      if (k <= 0 || k >= 1) continue;
      final size = math.sin(math.pi * k) * (1 - i * .15);
      final leaf = kind == IdleAction.flutter;
      final sleep = kind == IdleAction.doze;
      final fire = kind == IdleAction.embers;
      final x = 135 + 18 * math.sin(k * 5 + i * 2.6) + (fire ? 20 * k : 0);
      final y = leaf ? 60 + 161 * k : (sleep ? 119 : 185) - 116 * k;
      canvas.save();
      canvas.translate(x, y);
      canvas.scale(size);
      final pen = Paint()..color = const Color(0xfff8ffff);
      if (sleep) {
        canvas.scale(side, 1);
        canvas.rotate(-.16);
        final z = Path()
          ..moveTo(-8, -9)
          ..lineTo(8, -9)
          ..lineTo(-8, 9)
          ..lineTo(8, 9);
        pen
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round;
        canvas.drawPath(
          z,
          pen
            ..color = const Color(0x99506987)
            ..strokeWidth = 7,
        );
        canvas.drawPath(
          z,
          pen
            ..color = const Color(0xfff9ffff)
            ..strokeWidth = 4,
        );
      } else if (leaf) {
        canvas.rotate(k * 5 + i);
        canvas.drawOval(
          const Rect.fromLTWH(-14, -6, 28, 12),
          pen..color = const Color(0xff8cbd3f),
        );
        canvas.drawLine(
          const Offset(-13, 0),
          const Offset(11, 0),
          pen
            ..color = const Color(0xffe8ffa8)
            ..strokeWidth = 1.6,
        );
      } else if (kind == IdleAction.bubbles) {
        canvas.drawCircle(
          Offset.zero,
          10,
          pen..color = const Color(0x885adbff),
        );
        canvas.drawCircle(
          Offset.zero,
          10,
          pen
            ..color = const Color(0xffdcffff)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.7,
        );
        canvas.drawCircle(
          const Offset(-3, -4),
          2,
          pen..style = PaintingStyle.fill,
        );
      } else {
        canvas.rotate(k * 1.5);
        canvas.drawCircle(
          Offset.zero,
          18,
          pen
            ..shader = RadialGradient(
              colors: [
                Color(fire ? 0xeeff6b20 : 0xd5ffdf84),
                const Color(0x00ffca51),
              ],
            ).createShader(const Rect.fromLTWH(-18, -18, 36, 36)),
        );
        final star = Path()
          ..moveTo(0, -13)
          ..quadraticBezierTo(1, -1, 10, 0)
          ..quadraticBezierTo(1, 1, 0, 13)
          ..quadraticBezierTo(-1, 1, -10, 0)
          ..quadraticBezierTo(-1, -1, 0, -13);
        canvas.drawPath(
          star,
          pen
            ..shader = null
            ..color = Color(fire ? 0xffffe369 : 0xffffffff),
        );
      }
      canvas.restore();
    }
  }
}
