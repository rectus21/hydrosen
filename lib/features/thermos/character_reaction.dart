import 'dart:math' as math;
import 'dart:ui';

import 'celebrations/celebration_context.dart';

enum PandaSip { hearts, twirl, bounce }

/// Kısa tepkiler hedef kutlamasından bağımsızdır. Zamanı termosun mevcut
/// animasyonundan alır, her dokunuşta yeni bir zamanlayıcı başlatmaz.
class CharacterReaction {
  const CharacterReaction({
    this.tap,
    this.sip,
    this.pandaSip,
    this.lean = 0,
    this.side = 1,
  });
  static const still = CharacterReaction();
  final double? tap, sip;
  final PandaSip? pandaSip;
  final double lean, side;

  bool get smiling =>
      (tap != null && tap! >= .22 && tap! < .84) ||
      (sip != null && sip! >= .14 && sip! < .89);

  CapPose pose(String id) {
    if (id == 'kurt') return CapPose.identity;
    final lively = const {
      'tavsan',
      'kedi',
      'kopek',
      'sincap',
      'kurbaga',
    }.contains(id);
    final gentle = const {'gece', 'baykus', 'koala', 'ayi'}.contains(id);
    final gain = lively
        ? 1.24
        : gentle
        ? .72
        : 1.0;
    var angle = lean * .37;
    var scale = 1.0;
    if (tap case final t?) {
      final swing = math.sin(math.pi * t) * math.sin(math.pi * 2 * t);
      angle += side * .26 * gain * swing;
      scale += .095 * math.sin(math.pi * t);
    }
    if (sip case final t?) {
      if (pandaSip != null) {
        final beat = math.sin(math.pi * t);
        final sway = beat * math.sin(2 * math.pi * t);
        return switch (pandaSip!) {
          PandaSip.hearts => CapPose(
            rotation: -.16 * beat,
            scale: 1 + .105 * beat,
          ),
          PandaSip.twirl => CapPose(
            rotation: .28 * sway,
            scale: 1 + .045 * beat,
          ),
          PandaSip.bounce => CapPose(
            dy: -14 * beat * math.sin(2 * math.pi * t).abs(),
            scale: 1 - .065 * beat * math.cos(4 * math.pi * t),
          ),
        };
      }
      final nod =
          math.sin(math.pi * t) * math.sin(math.pi * (lively ? 5 : 3) * t);
      scale -= .085 * nod * gain;
      angle += .055 * math.sin(2 * math.pi * t) * gain;
    }
    return CapPose(rotation: angle.clamp(-.21, .21), scale: scale);
  }

  // Kalpler dokunmaya, parıltılar yeni yuduma karşılık gelir.
  void paint(Canvas canvas, double pivot) {
    final t = tap ?? sip;
    if (t == null || t <= 0 || t >= 1) return;
    final hearts = tap != null || pandaSip == PandaSip.hearts;
    final swirl = !hearts && pandaSip == PandaSip.twirl;
    final paint = Paint();
    for (var i = 0; i < 4; i++) {
      final u = (t - i * .06) / .82;
      if (u <= 0 || u >= 1) continue;
      final wave = math.sin(math.pi * u);
      final dir = (i.isEven ? 1 : -1) * side;
      final x =
          340 +
          dir *
              (swirl
                  ? 104 + 18 * math.sin(u * 6 + i)
                  : 80 + u * 32 + math.sin(6 * u + i) * 5);
      final y = pivot - 32 - (i ~/ 2) * 27 - 48 * u;
      final r = (i < 2 ? 14.0 : 9.0) * wave;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(dir * (hearts ? 0.24 : u * 1.4));
      canvas.scale(r);
      final path = swirl
          ? (Path()
              ..moveTo(-1.35, 0)
              ..quadraticBezierTo(-.3, -1.6, 1.35, 0)
              ..quadraticBezierTo(.2, 1.55, -1.35, 0)
              ..close())
          : hearts
          ? (Path()
              ..moveTo(0, .92)
              ..cubicTo(-2, -.25, -.55, -1.45, 0, -.54)
              ..cubicTo(.55, -1.45, 2, -.25, 0, .92)
              ..close())
          : (Path()
              ..moveTo(0, -1.3)
              ..quadraticBezierTo(.1, -.1, 1, 0)
              ..quadraticBezierTo(.1, .1, 0, 1.3)
              ..quadraticBezierTo(-.1, .1, -1, 0)
              ..quadraticBezierTo(-.1, -.1, 0, -1.3)
              ..close());
      canvas.drawPath(
        path,
        paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = .22
          ..color = const Color(0xEEFFFFFF),
      );
      canvas.drawPath(
        path,
        paint
          ..style = PaintingStyle.fill
          ..color = swirl
              ? const Color(0xff78c644)
              : hearts
              ? const Color(0xFFFF527B)
              : const Color(0xFFFFB928),
      );
      canvas.restore();
    }
  }
}
