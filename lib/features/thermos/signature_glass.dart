part of 'thermos_painter.dart';

/// Shared glass coordinates: 132 × 248 from collar to foot.
/// The percentage and measuring ticks stay above this layer.
extension _SignatureGlass on ThermosPainter {
  static const _edges = <_Finish, String>{
    _Finish.tide: 'M-4 210 Q15 181 42 209 Q72 237 96 205 Q118 188 136 202',
    _Finish.sky: 'M-4 186 Q45 253 136 194',
    _Finish.frost: 'M-4 207 L12 195 L32 210 L54 182 L92 219 L120 187 L136 200',
    _Finish.grove: 'M-4 206 Q32 189 58 210 Q94 233 136 179',
    _Finish.flame: 'M-4 181 L16 202 L23 190 L38 213 L51 201 L72 221 L106 195 L101 204 L136 172',
    _Finish.circuit: 'M-4 182 L22 208 H53 L63 218 H89 L103 204 H113 L136 181',
    _Finish.arena: 'M-4 199 Q67 232 136 182',
    _Finish.orchard: 'M-4 185 Q47 236 82 209 Q115 189 136 207',
    _Finish.meadow: 'M-4 211 Q16 174 45 203 Q62 192 85 211 Q118 188 136 202',
    _Finish.dunes: 'M-4 207 Q37 222 74 199 Q105 179 136 207',
    _Finish.jewel: 'M-4 209 L26 194 L44 207 L63 202 L92 219 L112 195 L136 201',
  };
  static final _grounds = {
    for (final entry in _edges.entries)
      entry.key: Path.from(ThermosPainter._p(entry.value))
        ..lineTo(136, 254)
        ..lineTo(-4, 254)
        ..close(),
  };
  static const _ornaments = <_Finish, String>{
    _Finish.tide: 'M7 90 Q36 72 29 46 Q21 22 65 7 M4 82 Q19 67 18 55 M16 177 Q27 165 21 154',
    _Finish.sky: 'M6 78L23 57L18 37L46 18L79 24 M12 172L35 164L56 190L71 181',
    _Finish.frost:
        'M6 65L23 74L17 35L51 12L73 21L83 5 M13 178L26 157L44 164L52 196',
    _Finish.grove: 'M3 95 Q17 49 33 31 Q61 21 88 2 M18 53 Q15 33 7 26 M3 173 Q20 149 43 164',
    _Finish.flame: 'M5 95L23 58L15 65L28 27L70 9L49 25L85 3 M5 185L21 152L18 171L34 159L47 170',
    _Finish.circuit:
        'M9 98V68L24 53V35L43 16H73L90 0 M15 96V71L31 55 M3 152H23L41 170H58',
    _Finish.arena:
        'M-4 84 Q0 20 90 11 M-4 73 Q0 12 86 6 M-4 174 Q31 137 64 184',
    _Finish.orchard: 'M-4 93 Q10 22 57 14 Q77 11 96 0 M9 47 Q11 24 27 10 M5 171Q34 151 64 190',
    _Finish.meadow: 'M-4 66Q22 61 26 33Q27 14 88 8 M4 180Q19 154 55 169',
    _Finish.dunes:
        'M2 71Q30 58 27 28Q41 7 86 8 M6 82Q37 57 30 34 M0 185Q18 149 56 178',
    _Finish.jewel:
        'M6 88L25 45L22 28L50 14L78 21L94 2 M3 168L19 156L55 175L61 197',
  };
  ui.Shader _foil(_Inlay spec, double x) {
    final m = spec.metal;
    return ui.Gradient.linear(
      Offset(x - 82, 0),
      Offset(x + 82, 0),
      [
        Color.lerp(spec.ink, m, .5)!,
        m,
        Color.lerp(m, spec.ink, .32)!,
        const Color(0xffffffff),
        m,
        Color.lerp(spec.ink, m, .54)!,
        m,
      ],
      const [0, .18, .35, .50, .58, .8, 1],
    );
  }

  void _signature(Canvas c, _Geometry g, _Inlay s) {
    final pigment = s.ink, foil = s.metal;
    final dark = Color.lerp(pigment, const Color(0xff000c20), .53)!;
    final pulse = _bloom;
    final x = _shineX;
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 1
      ..shader = _foil(s, x);
    final fill = Paint();
    c.save();
    c.translate(340 - g.halfWidth, g.neck.bottom);
    c.scale(g.halfWidth / 66, (g.base.top - g.neck.bottom) / 248);
    const rect = Rect.fromLTWH(0, 0, 132, 248);
    c.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.linear(
          rect.centerLeft,
          rect.centerRight,
          [
            dark.withValues(alpha: .8),
            pigment.withValues(alpha: .27),
            pigment.withValues(alpha: 0),
            pigment.withValues(alpha: 0),
            pigment.withValues(alpha: .2),
            dark.withValues(alpha: .84),
          ],
          const [0, .1, .29, .75, .91, 1],
        ),
    );
    final path = ThermosPainter._p(_edges[s.finish]!);
    for (int i = 0; i < 3; i++) {
      c.save();
      c.translate(0, 13.0 * i);
      if (i == 1) {
        c.translate(132, 0);
        c.scale(-1, 1);
      }
      c.drawPath(
        _grounds[s.finish]!,
        Paint()
          ..shader = ui.Gradient.linear(
            const Offset(0, 183),
            const Offset(0, 250),
            [
              pigment.withValues(alpha: .32 + i * .25),
              dark.withValues(alpha: .56 + i * .2),
            ],
          ),
      );
      c.drawPath(path, line..strokeWidth = i == 1 ? 1.45 : .76);
      c.restore();
    }
    c.drawPath(
      ThermosPainter._p(_ornaments[s.finish]!),
      line..strokeWidth = 1.15,
    );
    final symbol = ThermosPainter._p(s.silhouette);
    final detail = ThermosPainter._p(s.detail);
    final enamel = Paint()
      ..shader = ui.Gradient.linear(
        const Offset(2, 1),
        const Offset(21, 22),
        [Color.lerp(pigment, foil, .77)!, pigment, dark, pigment],
        const [0, .36, .76, 1],
      );
    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..color = foil;
    void stamp(double u, double v, double size, double angle) {
      c.save();
      c.translate(u, v);
      c.rotate(angle);
      c.scale(size / 24);
      c.translate(-12, -12);
      c.save();
      c.translate(.5, 1.4);
      c.drawPath(symbol, fill..color = dark.withValues(alpha: .56));
      c.restore();
      c.drawPath(symbol, enamel);
      c.drawPath(symbol, edge..strokeWidth = .9);
      if (size > 14) {
        c.drawPath(
          detail,
          edge
            ..strokeWidth = 1.4
            ..strokeCap = StrokeCap.round,
        );
      }
      c.restore();
    }

    final phase = (pourAge ?? 0) / ThermosPainter.pourDuration;
    final sway = math.sin(phase * math.pi * 2) * pulse;
    final turn = switch (s.finish) {
      _Finish.arena => phase * math.pi * 2,
      _Finish.jewel || _Finish.frost => .7 * sway,
      _ => .24 * sway,
    };
    final lift = switch (s.finish) {
      _Finish.tide || _Finish.sky => 12.0 * pulse,
      _Finish.arena => 10.0 * pulse,
      _ => 4.0 * pulse,
    };
    stamp(54, 38 - lift * .5, 30 + 2 * pulse, -.12 + turn);
    stamp(31, 185 - lift, 32 + 3 * pulse, .16 - turn);
    stamp(59, 202 - lift * .65, 13, -.3 + turn);
    if (s.finish == _Finish.meadow ||
        s.finish == _Finish.grove ||
        s.finish == _Finish.orchard) {
      stamp(19, 70, 15, -.4 + turn);
    } else if (s.finish == _Finish.arena) {
      c.drawArc(
        Rect.fromCircle(center: Offset(31, 185 - lift), radius: 21),
        .4 + turn,
        3.4,
        false,
        line,
      );
    } else if (s.finish == _Finish.circuit) {
      for (int i = 0; i < 5; i++) {
        c.drawRect(
          Rect.fromLTWH(12 + i * 6.0, 218 + i * 2.0, 4, 7),
          fill..color = foil,
        );
      }
    }
    final clock = idleWave ? time : 0.0;
    for (final (i, p) in const [
      Offset(23, 57),
      Offset(46, 18),
      Offset(79, 24),
      Offset(14, 92),
      Offset(19, 156),
      Offset(54, 172),
      Offset(73, 190),
      Offset(121, 165),
    ].indexed) {
      final f = .54 + .28 * math.sin(clock * 1.8 + i * 2.2) + pulse * .47;
      final pos = p.translate(sway * 3, -pulse * (4 + i));
      final radius = f * 7;
      c.drawCircle(
        pos,
        radius,
        Paint()
          ..shader = ui.Gradient.radial(pos, radius, [
            foil.withValues(alpha: .85),
            foil.withValues(alpha: 0),
          ]),
      );
      if (s.finish == _Finish.tide) {
        c.drawCircle(pos, 2.9 * f, line);
      } else {
        c.drawCircle(pos, 1.85 * f, fill..color = const Color(0xfffff9e9));
      }
    }
    if (pulse > 0) {
      final y = 248 * (1 - phase);
      c.drawRect(
        rect,
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(0, y - 31),
            Offset(0, y + 31),
            [
              foil.withValues(alpha: 0),
              foil.withValues(alpha: .34 * pulse),
              foil.withValues(alpha: 0),
            ],
            const [0, .5, 1],
          ),
      );
    }
    c.restore();
  }

  void _signatureBands(Canvas c, _Geometry g, Path base, _Inlay s) {
    final dark = Color.lerp(s.ink, const Color(0xff000718), .6)!;
    for (final r in [g.neck, g.base]) {
      c.save();
      if (r == g.base) {
        c.clipPath(base);
      } else {
        c.clipRect(r);
      }
      c.translate(r.left, r.top);
      c.scale(r.width / 132, r.height / 26);
      const area = Rect.fromLTWH(0, 0, 132, 26);
      c.drawRect(
        area,
        Paint()
          ..shader = ui.Gradient.linear(
            area.centerLeft,
            area.centerRight,
            [
              dark,
              s.ink,
              Color.lerp(s.ink, s.metal, .55)!,
              s.ink,
              dark,
              s.ink,
              dark,
            ],
            const [0, .08, .19, .35, .75, .92, 1],
          ),
      );
      final trim = Paint()..shader = _foil(s, _shineX);
      for (final (y, h) in const [(0.0, 2.2), (4.0, .7), (22.5, 1.6)]) {
        c.drawRect(Rect.fromLTWH(0, y, 132, h), trim);
      }
      if (r == g.base) {
        c.drawRect(const Rect.fromLTWH(24, 13, 29, .9), trim);
        c.drawRect(const Rect.fromLTWH(79, 13, 29, .9), trim);
        c.translate(59, 6);
        c.scale(.58);
        c.drawPath(ThermosPainter._p(s.silhouette), Paint()..color = s.metal);
        c.drawPath(
          ThermosPainter._p(s.detail),
          Paint()
            ..color = dark
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.55,
        );
      }
      c.restore();
    }
  }
}
