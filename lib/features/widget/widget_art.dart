import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../domain/widget_snapshot.dart';
import '../thermos/thermos_theme.dart';

/// Shared artwork for the launcher, WidgetKit and the interactive preview.
class WidgetArt {
  const WidgetArt(this.data, this.glassMl, this.cap);
  final WidgetSnapshot data;
  final int glassMl;
  final ui.Image cap;
  static final _font = (FontLoader(
    "HydroWidget",
  )..addFont(rootBundle.load("google_fonts/Nunito-Bold.ttf"))).load();

  static Future<ui.Image> loadCap(String id, {bool happy = false}) async {
    final pose = happy ? (id == 'kurt' ? 'howl' : 'happy') : 'normal';
    final bytes = await rootBundle.load('assets/caps/${id}_$pose.png');
    final codec = await ui.instantiateImageCodec(
      bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
      targetWidth: 220,
    );
    try {
      return (await codec.getNextFrame()).image;
    } finally {
      codec.dispose();
    }
  }

  Future<Uint8List> render({required bool wide}) async {
    await _font;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(2);
    final w = wide ? 320.0 : 150.0;
    const ink = Color(0xff10283e);
    const mint = Color(0xff81f5dd);
    final theme = ThermosTheme.byId(data.themeId);
    final rect = Rect.fromLTWH(0, 0, w, 150);
    canvas.clipRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(24)),
      doAntiAlias: true,
    );
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(ink, theme.water, .46)!,
            ink,
            const Color(0xff101d35),
          ],
        ).createShader(rect),
    );
    void text(
      String value,
      double x,
      double y,
      double size,
      double maxWidth, {
      Color color = Colors.white,
      bool center = false,
    }) {
      final p = TextPainter(
        text: TextSpan(
          text: value,
          style: TextStyle(
            color: color,
            fontSize: size,
            fontFamily: "HydroWidget",
            fontWeight: FontWeight.w800,
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
        ellipsis: '…',
      )..layout(maxWidth: maxWidth);
      p.paint(canvas, Offset(center ? x - p.width / 2 : x, y));
      p.dispose();
    }

    void pill(Rect r, Color color) => canvas.drawRRect(
      RRect.fromRectAndRadius(r, const Radius.circular(30)),
      Paint()..color = color,
    );
    final center = Offset(wide ? 58 : 75, 75);
    final circle = Rect.fromCircle(center: center, radius: wide ? 46 : 63);
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = wide ? 3 : 4
      ..color = Colors.white24;
    canvas.drawOval(circle, ring);
    canvas.drawArc(
      circle,
      -1.570796,
      6.283185 * data.ringFraction,
      false,
      ring..color = mint,
    );
    final side = wide ? 92.0 : 128.0;
    canvas.drawImageRect(
      cap,
      Offset.zero & Size(cap.width.toDouble(), cap.height.toDouble()),
      Rect.fromCenter(center: center, width: side, height: side),
      Paint()..filterQuality = FilterQuality.high,
    );
    if (wide) {
      text(data.characterName, 118, 12, 16, 126, color: mint);
      text('${data.percent}%', 274, 12, 16, 66, center: true);
      text(data.amountText, 118, 37, 20, 194);
      pill(const Rect.fromLTWH(118, 76, 182, 7), Colors.white24);
      pill(Rect.fromLTWH(118, 76, 182 * data.ringFraction, 7), mint);
      pill(const Rect.fromLTWH(115, 96, 188, 42), mint);
      text('+ $glassMl ml', 209, 104, 18, 170, color: ink, center: true);
    }
    final picture = recorder.endRecording();
    final image = await picture.toImage((w * 2).round(), 300);
    picture.dispose();
    try {
      return (await image.toByteData(format: ui.ImageByteFormat.png))!.buffer
          .asUint8List();
    } finally {
      image.dispose();
    }
  }
}
