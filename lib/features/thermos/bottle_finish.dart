part of 'thermos_painter.dart';

/// Şişenin kendi koordinatlarında çizilir. Ölçek ve kapak en son gelir.
extension _BottleFinish on ThermosPainter {
  void _contact(Canvas canvas, _Geometry g) {
    const center = Offset(340, 486);
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(1, .19);
    canvas.drawCircle(
      Offset.zero,
      g.shadowRx * 1.15,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset.zero,
          g.shadowRx * 1.15,
          [
            theme.deepWater.withValues(alpha: .50),
            const Color(0x30132F42),
            const Color(0x00132F42),
          ],
          [0, .56, 1],
        ),
    );
    canvas.restore();
  }

  void _water(Canvas canvas, _Geometry g) {
    final half = g.halfWidth;
    final depth = level.clamp(0.0, 1.0) * (g.bottom - g.top);
    final y = g.bottom - depth;
    final slope = math.tan(tilt.clamp(-.5, .5));
    final age = pourAge;
    final pouring =
        age != null && age >= 0 && age < ThermosPainter.pourDuration;
    // Dipte çok az su kalınca dalganın düşey hareketi de azalır.
    final gain = (depth / 16).clamp(0.0, 1.0);
    double surface(double x) {
      final u = (x - 340) / half;
      final idle = idleWave ? ThermosPainter._idleWaveY(x, time) * .56 : 0.0;
      final ripple = math.sin(x / 18 + time * 2.5) * (1.1 + slosh * .75);
      final impact = pouring
          ? 3.1 *
                pourStrength *
                math.exp(-age * 4.6) *
                math.cos(7 * u.abs() - age * 13)
          : 0.0;
      return y +
          gain *
              (-slope * half * u +
                  wave * math.cos(math.pi * u) +
                  (pandaTime == null ? 0 : PandaMoment.ripple(pandaTime!, u)) +
                  ripple +
                  idle +
                  impact -
                  3 * math.pow(u, 12));
    }

    // İki yüzey eğrisi, silindirin kenarında birleşen eliptik bir su çizgisi.
    final front = <Offset>[], back = <Offset>[];
    for (var i = 0; i <= 44; i++) {
      final u = i / 22 - 1;
      final x = 340 + u * half;
      final mid = surface(x);
      final d = math.sqrt(math.max(0, 1 - u * u)) * 4.6 * gain;
      back.add(Offset(x, mid - d));
      front.add(Offset(x, mid + d));
    }
    final water = Path()
      ..addPolygon(back, false)
      ..lineTo(340 + half, 500)
      ..lineTo(340 - half, 500)
      ..close();
    final rim = Path()..addPolygon([...back, ...front.reversed], true);
    final light = Color.lerp(theme.waterSurface, const Color(0xFFFFFFFF), .28)!;
    final deep = Color.lerp(theme.deepWater, theme.water, .18)!;
    final surfaceColor = Color.lerp(theme.water, theme.waterSurface, .48)!;
    canvas.drawPath(
      water,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(340, y - 4),
          Offset(340, g.bottom + 5),
          [
            surfaceColor.withValues(alpha: .87),
            theme.water.withValues(alpha: .88),
            deep.withValues(alpha: .96),
          ],
          [0, .37, 1],
        ),
    );
    canvas.save();
    canvas.clipPath(water);
    // İçeri kırılan gökyüzü ışığı ve dipteki yansıma.
    final bed = Offset(331 + 9 * math.sin(time * .72), g.bottom + 5);
    canvas.drawCircle(
      bed,
      half * 1.25,
      Paint()
        ..shader = ui.Gradient.radial(bed, half * 1.25, [
          light.withValues(alpha: .44),
          light.withValues(alpha: 0),
        ]),
    );
    if (lemonade > 0) {
      final top = 520 - (520 - (y - 16)) * lemonade.clamp(0.0, 1.0);
      canvas.drawRect(
        Rect.fromLTRB(200, top, 480, 520),
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(340, top),
            Offset(340, 520),
            const [Color(0xFFFFF3A0), Color(0xF2F3D13A), Color(0xF2E89A25)],
            const [0, .38, 1],
          ),
      );
    }
    if (pouring) _bubbles(canvas, g, age, surface);
    canvas.restore();
    final tint = Color.lerp(light, const Color(0xFFFFF9C0), lemonade)!;
    canvas.drawPath(rim, Paint()..color = tint.withValues(alpha: .56));
    canvas.drawPath(
      Path()..addPolygon(back, false),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.15
        ..color = const Color(0xCCFFFFFF),
    );
    canvas.drawPath(
      Path()..addPolygon(front, false),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.7
        ..shader = ui.Gradient.linear(
          Offset(340 - half, 0),
          Offset(340 + half, 0),
          const [
            Color(0x46FFFFFF),
            Color(0xFFFFFFFF),
            Color(0x50FFFFFF),
            Color(0xE0FFFFFF),
          ],
          const [0, .28, .55, 1],
        ),
    );
    if (pouring && age < .94) {
      _softRipples(canvas, g, age, surface);
    }
  }

  // Follow the moving meniscus so the highlights stay on the water as it tilts.
  void _softRipples(
    Canvas canvas,
    _Geometry g,
    double age,
    double Function(double) surface,
  ) {
    final paint = Paint()..style = PaintingStyle.stroke;
    for (final delay in [0.04, if (pourStrength >= math.sqrt(350 / 250)) .22]) {
      final t = (age - delay) / .72;
      if (t <= 0 || t >= 1) continue;
      final radius = g.halfWidth * (.08 + .76 * (1 - (1 - t) * (1 - t)));
      final light = math.sin(math.pi * t) * (1 - t);
      final ring = Path();
      for (int i = 0; i <= 40; i++) {
        final angle = i * math.pi / 20;
        final x = 340 + radius * math.cos(angle);
        final y = surface(x) + math.sin(angle) * radius * .105;
        if (i == 0) {
          ring.moveTo(x, y);
        } else {
          ring.lineTo(x, y);
        }
      }
      ring.close();
      canvas.drawPath(
        ring,
        paint
          ..strokeWidth = 4
          ..color = const Color(0xffffffff).withValues(alpha: .16 * light),
      );
      canvas.drawPath(
        ring,
        paint
          ..strokeWidth = 1.3
          ..color = const Color(0xffffffff).withValues(alpha: .66 * light),
      );
    }
  }

  // Etiket yükselen yüzeyi izler, boyna ulaşmadan durur.
  void _amount(Canvas canvas, _Geometry g, double age) {
    final t = (age / ThermosPainter.pourDuration).clamp(0.0, 1.0);
    final enter = math.min(1.0, t / .14);
    final exit = ((t - .72) / .28).clamp(0.0, 1.0);
    final alpha = enter * (1 - exit);
    if (alpha <= 0) return;
    final surface = g.bottom - level * (g.bottom - g.top);
    final y =
        math.max(g.top + 32, surface - 38) +
        16 * math.pow(1 - enter, 3) -
        18 * exit;
    final text = TextPainter(
      textDirection: TextDirection.ltr,
      text: TextSpan(
        text: '+${ActiveL10n.current.mlValue(addedMl)}',
        style: (labelStyle ?? const TextStyle()).copyWith(
          fontSize: 17,
          fontWeight: FontWeight.w800,
          letterSpacing: 0,
          height: 1.15,
          color: const Color(0xFFFFFFFF).withValues(alpha: alpha),
        ),
      ),
    )..layout();
    canvas.save();
    canvas.translate(340, y.toDouble());
    canvas.scale(math.min(1.0, (g.halfWidth * 2 - 8) / (text.width + 22)));
    final rect = Rect.fromCenter(
      center: Offset.zero,
      width: text.width + 22,
      height: 32,
    );
    final pill = RRect.fromRectAndRadius(rect, const Radius.circular(16));
    canvas.drawRRect(
      pill,
      Paint()
        ..shader = ui.Gradient.linear(rect.topCenter, rect.bottomCenter, [
          const Color(0xFF12556C).withValues(alpha: .94 * alpha),
          const Color(0xFF082E47).withValues(alpha: .97 * alpha),
        ]),
    );
    canvas.drawRRect(
      pill,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = const Color(0xFFB4F5FF).withValues(alpha: .9 * alpha),
    );
    text.paint(canvas, Offset(-text.width / 2, -text.height / 2));
    text.dispose();
    canvas.restore();
  }

  void _bubbles(
    Canvas canvas,
    _Geometry g,
    double age,
    double Function(double) surface,
  ) {
    final outline = Paint()..style = PaintingStyle.stroke;
    final glint = Paint();
    for (var i = 0; i < 4 + pourStrength * 3; i++) {
      final t = (age - i * .065) / (.8 + .08 * (i % 4));
      if (t <= 0 || t >= 1) continue;
      final x =
          340 +
          (((i * 37) % 101) / 100 - .5) * g.halfWidth * 1.52 +
          3 * math.sin(9 * t + i);
      final top = surface(x) + 3;
      final distance = math.min(g.bottom - top, 22.0 + (i * 19) % 62);
      if (distance < 3) continue;
      final pos = Offset(x, top + distance * (1 - t * t));
      final a = math.sin(t * math.pi);
      final r = (1.1 + (i * 17) % 7 * .46) * (.72 + t * .45);
      canvas.drawCircle(
        pos,
        r,
        outline
          ..strokeWidth = .8
          ..color = const Color(0xFFFFFFFF).withValues(alpha: .5 * a),
      );
      canvas.drawCircle(
        pos - Offset(.31 * r, .36 * r),
        r * .34,
        glint..color = const Color(0xFFFFFFFF).withValues(alpha: .7 * a),
      );
    }
  }

  void _glass(Canvas canvas, _Geometry g, Path body) {
    final bounds = body.getBounds();
    final left = bounds.left, right = bounds.right;
    final shade = theme.deepWater;
    // Silindir yanlarında optik kalınlık, iç kenarda parlak bir ışık çizgisi.
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = ui.Gradient.linear(
          bounds.centerLeft,
          bounds.centerRight,
          [
            shade.withValues(alpha: .68),
            const Color(0xBBFFFFFF),
            const Color(0x15FFFFFF),
            const Color(0x00FFFFFF),
            shade.withValues(alpha: 0),
            shade.withValues(alpha: .24),
            const Color(0xA8FFFFFF),
            shade.withValues(alpha: .64),
          ],
          const [0, .039, .118, .34, .69, .91, .969, 1],
        ),
    );
    final drift = 3.5 * math.sin(time * .84) + tilt * 16;
    final x = left + g.halfWidth * .26 + drift;
    final y = g.top, h = g.bottom - y;
    final gleam = Path()
      ..moveTo(x + 13, y - 17)
      ..quadraticBezierTo(x - 6, y - 6, x - 6, y + 30)
      ..quadraticBezierTo(x - 6, y + h * .7, x - 2, y + h * .93)
      ..quadraticBezierTo(x + 3, y + h * .95, x + 3, y + h * .76)
      ..lineTo(x + 6, y + 27)
      ..quadraticBezierTo(x + 6, y + 1, x + 18, y - 16)
      ..close();
    canvas.drawPath(
      gleam,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(x, y - 20),
          Offset(x, g.bottom),
          const [
            Color(0x16FFFFFF),
            Color(0xDDFFFFFF),
            Color(0x4DFFFFFF),
            Color(0x22FFFFFF),
            Color(0x85FFFFFF),
            Color(0x00FFFFFF),
          ],
          const [0, .14, .36, .61, .82, 1],
        ),
    );
    final skim = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.3
      ..strokeCap = StrokeCap.round
      ..shader = ui.Gradient.linear(
        Offset(x, y),
        Offset(x, g.bottom),
        const [
          Color(0x00FFFFFF),
          Color(0xC4FFFFFF),
          Color(0x00FFFFFF),
          Color(0x9CFFFFFF),
        ],
        const [0, .18, .64, 1],
      );
    canvas.drawPath(
      Path()
        ..moveTo(x + 17, y - 7)
        ..quadraticBezierTo(x + 9, y + 20, x + 10, y + h * .67),
      skim,
    );
    canvas.drawPath(
      Path()
        ..moveTo(right - 17, y - 15)
        ..quadraticBezierTo(right - 6, y + 15, right - 7, y + 60)
        ..lineTo(right - 8, g.bottom - 11),
      skim,
    );
    canvas.drawPath(
      body,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..shader = ui.Gradient.linear(
          bounds.topCenter,
          bounds.bottomCenter,
          const [
            Color(0xE6FFFFFF),
            Color(0x11FFFFFF),
            Color(0x4DFFFFFF),
            Color(0xD0FFFFFF),
          ],
          const [0, .24, .75, 1],
        ),
    );
    // Soğuk cam üstündeki ince buğu. Sağdaki cetvel daima açık kalır.
    final center = Offset(left + g.halfWidth * .73, y + h * .68);
    canvas.drawCircle(
      center,
      g.halfWidth * .93,
      Paint()
        ..shader = ui.Gradient.radial(center, g.halfWidth * .93, const [
          Color(0x38F5FDFF),
          Color(0x00F5FDFF),
        ]),
    );
    _condensation(canvas, g);
  }

  void _condensation(Canvas canvas, _Geometry g) {
    final shadow = Paint()..color = theme.deepWater.withValues(alpha: .39);
    final glint = Paint()..color = const Color(0xE8FFFFFF);
    final lens = Paint()
      ..shader = ui.Gradient.linear(
        const Offset(-.4, -1),
        const Offset(.35, 1),
        [
          theme.deepWater.withValues(alpha: .52),
          const Color(0x18FFFFFF),
          const Color(0xB8FFFFFF),
        ],
        [0, .55, 1],
      );
    final shine = Offset(-.32 + tilt * .5 + .09 * math.sin(time * .84), -.45);
    final trace = Paint()..color = const Color(0x70EDFAFF);
    for (final drop in GlassDrop.all) {
      final frame = drop.at(time);
      final r = frame.size;
      if (r < .08) continue;
      final x = 340 + g.halfWidth * drop.x;
      final y = g.top + (g.bottom - g.top) * drop.y + frame.distance;
      final dx = x + drop.drift(frame.distance);
      final length = frame.trail;
      if (length > .1) {
        final tail = x + drop.drift(frame.distance - length);
        final mid = x + drop.drift(frame.distance - length * .5);
        final width = r * .52;
        canvas.drawPath(
          Path()
            ..moveTo(tail, y - length)
            ..quadraticBezierTo(
              mid - width * .5,
              y - length * .5,
              dx - width,
              y,
            )
            ..lineTo(dx + width, y)
            ..quadraticBezierTo(
              mid + width * .5,
              y - length * .5,
              tail,
              y - length,
            )
            ..close(),
          trace,
        );
      }
      canvas.save();
      canvas.translate(dx, y);
      canvas.scale(
        r * (1 - drop.x.abs() * .19),
        r * (1 + r * .048) + length * .045,
      );
      canvas.drawCircle(const Offset(.11, .22), 1.02, shadow);
      canvas.drawCircle(Offset.zero, 1, lens);
      canvas.drawCircle(shine, .32, glint);
      canvas.restore();
    }
  }
}
