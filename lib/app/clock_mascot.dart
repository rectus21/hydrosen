import 'dart:math' as math;

import 'package:flutter/material.dart';

/// The launcher illustration in its original 1024 px coordinates.
/// The bells rotate around their posts, behind the fixed glass dial.
class ClockMascot extends StatelessWidget {
  const ClockMascot({super.key, required this.side, required this.ring});
  static const artwork = AssetImage('assets/fx/hydro_clock.png');
  final double side, ring;
  @override
  Widget build(BuildContext context) {
    final phase = ring.clamp(0.0, 1.0);
    final swing = math.sin(phase * math.pi * 8) * math.sin(phase * math.pi);
    return SizedBox.square(
      dimension: side,
      child: FittedBox(
        child: SizedBox.square(
          dimension: 820,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              for (int layer = 0; layer < 3; layer++)
                Positioned(
                  left: -102,
                  top: -72,
                  width: 1024,
                  height: 1024,
                  child: Transform.rotate(
                    alignment: layer == 0
                        ? const Alignment(-.28, -.34)
                        : const Alignment(.28, -.34),
                    angle: layer == 2 ? 0 : swing * .067,
                    child: ClipPath(
                      clipper: _Part(layer),
                      child: const Image(
                        image: artwork,
                        excludeFromSemantics: true,
                        filterQuality: FilterQuality.high,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Part extends CustomClipper<Path> {
  const _Part(this.layer);
  final int layer;
  static final left = Path()
    ..moveTo(244, 389)
    ..cubicTo(154, 276, 366, 108, 459, 237)
    ..cubicTo(493, 279, 367, 321, 304, 377)
    ..quadraticBezierTo(256, 405, 244, 389)
    ..close()
    ..moveTo(273, 228)
    ..lineTo(259, 210)
    ..cubicTo(246, 187, 289, 160, 301, 183)
    ..lineTo(316, 206)
    ..close()
    ..moveTo(331, 310)
    ..lineTo(368, 288)
    ..lineTo(400, 340)
    ..lineTo(361, 359)
    ..close()
    ..moveTo(158, 250)
    ..cubicTo(158, 189, 241, 116, 259, 140)
    ..cubicTo(279, 166, 195, 154, 180, 257)
    ..cubicTo(178, 271, 157, 269, 158, 250)
    ..close()
    ..moveTo(198, 280)
    ..cubicTo(198, 246, 235, 204, 243, 224)
    ..cubicTo(247, 236, 220, 241, 213, 286)
    ..cubicTo(209, 302, 198, 295, 198, 280)
    ..close()
    ..moveTo(295, 131)
    ..cubicTo(309, 106, 381, 90, 381, 116)
    ..cubicTo(378, 135, 357, 109, 304, 141)
    ..quadraticBezierTo(291, 146, 295, 131)
    ..close()
    ..moveTo(314, 168)
    ..cubicTo(332, 145, 393, 140, 391, 160)
    ..cubicTo(389, 173, 361, 156, 322, 178)
    ..quadraticBezierTo(307, 182, 314, 168)
    ..close();
  static final right = left.transform(
    (Matrix4.identity()
          ..translateByDouble(1024, 0, 0, 1)
          ..scaleByDouble(-1, 1, 1, 1))
        .storage,
  );
  static final body = Path()
    ..addOval(const Rect.fromLTRB(224, 287, 795, 844))
    ..addRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(469, 201, 563, 251),
        const Radius.circular(24),
      ),
    )
    ..addRect(const Rect.fromLTRB(496, 245, 536, 295))
    ..moveTo(307, 751)
    ..lineTo(275, 816)
    ..cubicTo(261, 855, 299, 874, 325, 848)
    ..lineTo(380, 798)
    ..close()
    ..moveTo(714, 751)
    ..lineTo(745, 816)
    ..cubicTo(759, 855, 721, 874, 695, 848)
    ..lineTo(641, 798)
    ..close();
  @override
  Path getClip(Size size) => [left, right, body][layer];
  @override
  bool shouldReclip(_Part old) => layer != old.layer;
}
