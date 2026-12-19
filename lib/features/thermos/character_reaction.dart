import 'dart:math' as math;
import 'dart:ui';

import 'celebrations/celebration_context.dart';
import 'hydration_mood.dart';

enum TouchStyle { tap, pet, tickle }

enum SipStyle { hearts, twirl, bounce }

/// Kısa tepkiler hedef kutlamasından bağımsızdır. Zamanı termosun mevcut
/// animasyonundan alır, her dokunuşta yeni bir zamanlayıcı başlatmaz.
class CharacterReaction {
  const CharacterReaction({
    this.tap,
    this.touch = TouchStyle.tap,
    this.sip,
    this.sipStyle,
    this.lean = 0,
    this.side = 1,
  });
  static const still = CharacterReaction();
  final double? tap, sip;
  final TouchStyle touch;

  bool get eyesClosed {
    final t = tap!;
    return switch (touch) {
      TouchStyle.tap => t < .22,
      TouchStyle.pet => t < .68,
      TouchStyle.tickle =>
        t < .10 || (t > .31 && t < .40) || (t > .61 && t < .70),
    };
  }

  final SipStyle? sipStyle;
  final double lean, side;

  bool get smiling =>
      (tap != null && !eyesClosed && tap! < .90) ||
      (sip != null && sip! >= .14 && sip! < .89);

  CapPose pose(String id, {HydrationMood? mood, double time = 0}) {
    if (id == 'kurt') return CapPose.identity;
    final lively = const {
      'tavsan',
      'kedi',
      'kopek',
      'sincap',
      'pofuduk',
      'civciv',
      'maymun',
      'tilki',
      'yarisarabasi',
      'futbol',
      'voleybol',
      'basketbol',
    }.contains(id);
    final gentle = const {
      'gece',
      'baykus',
      'koala',
      'ayi',
      'fil',
      'koyun',
      'balina',
      'bulut',
      'geyik',
    }.contains(id);
    final gain = lively
        ? 1.24
        : gentle
        ? .72
        : 1.0;
    var angle = lean * .37;
    var scale = 1.0;
    if (id != 'panda' && sip == null && tap == null && mood != null) {
      final wave = math.sin(time * gain * 2.6);
      switch (mood) {
        case HydrationMood.thirsty:
          scale = .945 + .008 * wave;
          angle -= .05;
        case HydrationMood.curious:
          angle += .105 + .025 * wave;
        case HydrationMood.cheerful:
          angle += .035 * wave;
        case HydrationMood.excited:
          angle += .055 * math.sin(4.8 * time * gain);
          scale = 1.025 + .026 * wave;
        case HydrationMood.goal:
          break;
      }
    }
    if (tap case final t?) {
      final pulse = math.sin(math.pi * t);
      if (touch == TouchStyle.pet) {
        return CapPose(
          rotation: (.15 * side + .045 * math.sin(4 * math.pi * t)) * pulse,
          scale: 1 - .055 * pulse,
          dy: 3 * pulse,
        );
      }
      if (touch == TouchStyle.tickle) {
        final laugh = math.sin(8 * math.pi * t);
        return CapPose(
          rotation: .13 * side * gain * laugh * pulse,
          dy: -10 * pulse * laugh.abs(),
          scale: 1 + .05 * pulse * math.cos(8 * math.pi * t),
        );
      }
      final swing = math.sin(math.pi * t) * math.sin(math.pi * 2 * t);
      angle += side * .26 * gain * swing;
      scale += .095 * math.sin(math.pi * t);
    }
    if (sip case final t?) {
      if (sipStyle != null) {
        final beat = math.sin(math.pi * t) * gain;
        if (const {
          'okyanus',
          'ahtapot',
          'balina',
          'fok',
          'susamuru',
          'astronot',
          'bulut',
        }.contains(id)) {
          final glide = math.sin(t * math.pi * 2) * beat;
          return CapPose(
            dx: 9 * glide,
            dy: -beat * (sipStyle == SipStyle.bounce ? 18 : 9),
            rotation: sipStyle == SipStyle.hearts ? -.13 * beat : .22 * glide,
          );
        }
        if (const {
          'robot',
          'yarisarabasi',
          'futbol',
          'basketbol',
          'voleybol',
        }.contains(id)) {
          final beat2 = math.sin(4 * math.pi * t) * beat;
          return CapPose(
            dy: -8 * beat2.abs(),
            rotation: sipStyle == SipStyle.twirl ? .21 * beat2 : .09 * beat2,
            scale: 1 + (sipStyle == SipStyle.hearts ? .11 : .045) * beat,
          );
        }
        final sway = beat * math.sin(2 * math.pi * t);
        return switch (sipStyle!) {
          SipStyle.hearts => CapPose(
            rotation: -.16 * beat,
            scale: 1 + .105 * beat,
          ),
          SipStyle.twirl => CapPose(
            rotation: .28 * sway,
            scale: 1 + .045 * beat,
          ),
          SipStyle.bounce => CapPose(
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
    final laughing = tap != null && touch == TouchStyle.tickle;
    final hearts = tap != null ? !laughing : sipStyle == SipStyle.hearts;
    if (laughing) {
      final pulse = math.sin(math.pi * t);
      final pen = Paint()..strokeCap = StrokeCap.round;
      for (final sign in [-1, 1]) {
        for (var i = -1; i <= 1; i++) {
          final d = Offset(sign * math.cos(i * .46), math.sin(i * .46));
          final base =
              Offset(340, pivot - 88) +
              d * (103 + 5 * math.sin(8 * math.pi * t));
          final tip = base + d * ((i == 0 ? 29 : 18) * pulse);
          canvas.drawLine(
            base,
            tip,
            pen
              ..strokeWidth = 10 * pulse
              ..color = const Color(0xeeffffff),
          );
          canvas.drawLine(
            base,
            tip,
            pen
              ..strokeWidth = 6 * pulse
              ..color = const Color(0xffff982e),
          );
        }
      }
    }
    final swirl = tap == null && !hearts && sipStyle == SipStyle.twirl;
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
      final y = pivot - (laughing ? 56 : 32) - (i ~/ 2) * 27 - 48 * u;
      final r =
          (i < 2 ? 14.0 : 9.0) *
          wave *
          (tap != null && touch == TouchStyle.pet ? 1.35 : 1);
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
