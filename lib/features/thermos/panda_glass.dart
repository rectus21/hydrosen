part of 'thermos_painter.dart';

/// Artwork in cylindrical glass coordinates, clipped by the bottle silhouette.
/// Static paths are shared by both sizes. The existing pour and tilt clocks
/// drive the reflective enamel without another ticker.
extension _PandaGlass on ThermosPainter {
  static final _leaf = Path()
    ..moveTo(0, 0)
    ..cubicTo(6, -5, 15, -5, 26, 2)
    ..cubicTo(15, -1, 9, 5, 0, 0)
    ..close();
  static final _vein = Path()
    ..moveTo(0, 0)
    ..quadraticBezierTo(11, -2.6, 24, 1.2);
  static final _crown = Path()
    ..moveTo(107, 0)
    ..quadraticBezierTo(91, 16, 53, 32)
    ..moveTo(107, 0)
    ..quadraticBezierTo(121, 26, 122, 56);
  static final _stem = Path()
    ..moveTo(4, 252)
    ..quadraticBezierTo(9, 181, 28, 146)
    ..quadraticBezierTo(33, 137, 46, 131);
  static final _twig = Path()
    ..moveTo(11, 204)
    ..quadraticBezierTo(23, 192, 43, 192)
    ..moveTo(19, 169)
    ..quadraticBezierTo(12, 150, 1, 147)
    ..moveTo(8, 224)
    ..quadraticBezierTo(25, 214, 31, 218);
  static final _far = Path()
    ..moveTo(-2, 198)
    ..quadraticBezierTo(21, 213, 39, 220)
    ..cubicTo(68, 228, 78, 185, 104, 198)
    ..quadraticBezierTo(118, 192, 134, 179);
  static final _near = Path()
    ..moveTo(-2, 210)
    ..cubicTo(32, 199, 43, 245, 82, 223)
    ..quadraticBezierTo(105, 207, 134, 210);
  static final _ridge = Path()
    ..moveTo(-2, 222)
    ..cubicTo(34, 207, 53, 255, 98, 230)
    ..quadraticBezierTo(116, 220, 134, 220);
  static Path _fillBelow(Path p) => Path.from(p)
    ..lineTo(134, 252)
    ..lineTo(-2, 252)
    ..close();
  static final _hills = [
    for (final p in [_far, _near, _ridge]) (_fillBelow(p), p),
  ];

  double get _shineX =>
      66 + (idleWave ? 30 * math.sin(time * .82) + tilt * 118 : 0);
  double get _bloom => pourAge == null
      ? 0
      : math.sin(
          math.pi * (pourAge! / ThermosPainter.pourDuration).clamp(0, 1),
        );
  ui.Shader _gold(double x) => ui.Gradient.linear(
    Offset(x - 78, 0),
    Offset(x + 78, 0),
    const [
      Color(0xff93632a),
      Color(0xffffe6a2),
      Color(0xffc59345),
      Color(0xfffffadd),
      Color(0xffffd680),
      Color(0xffb37a32),
      Color(0xffffefb4),
    ],
    const [0, .17, .33, .50, .57, .81, 1],
  );

  void _bambooGlass(Canvas c, _Geometry g) {
    c.save();
    c.translate(340 - g.halfWidth, g.neck.bottom);
    c.scale(g.halfWidth / 66, (g.base.top - g.neck.bottom) / 248);
    const rect = Rect.fromLTWH(0, 0, 132, 248);
    final pulse = _bloom;
    final x = _shineX;
    final gold = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = .85
      ..shader = _gold(x);
    final jade = Paint()
      ..shader = ui.Gradient.linear(
        rect.centerLeft,
        rect.centerRight,
        const [
          Color(0xd500473d),
          Color(0x5924ad88),
          Color(0x0024ad88),
          Color(0x0024ad88),
          Color(0x3326b789),
          Color(0xc5004d41),
        ],
        const [0, .09, .28, .72, .91, 1],
      );
    c.drawRect(rect, jade);
    for (final (i, (fill, line)) in _hills.indexed) {
      c.drawPath(
        fill,
        Paint()
          ..shader = ui.Gradient.linear(
            const Offset(0, 184),
            const Offset(0, 248),
            [
              const [
                Color(0x4439bca3),
                Color(0x991e9f83),
                Color(0xdd067265),
              ][i],
              const [
                Color(0x8045a78c),
                Color(0xc307665e),
                Color(0xff003c39),
              ][i],
            ],
          ),
      );
      c.drawPath(
        line,
        i == 0
            ? (Paint()
                ..style = PaintingStyle.stroke
                ..color = const Color(0x88eefff2))
            : gold,
      );
    }
    final enamel = Paint()
      ..shader = ui.Gradient.linear(
        const Offset(0, -4),
        const Offset(0, 4),
        const [
          Color(0xffc1ed9c),
          Color(0xeb379d68),
          Color(0xe5016452),
          Color(0xf302443e),
        ],
        const [0, .37, .55, 1],
      );
    final rib = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = .65
      ..color = const Color(0xfffbe89d);
    void leaf(double u, double v, double angle, double size) {
      c.save();
      c.translate(u, v);
      final flutter = pulse * .19 * math.sin((pourAge ?? 0) * 5 + v * .09);
      c.rotate(angle + flutter);
      c.scale(size, size * 1.42);
      c.drawPath(_leaf, enamel);
      c.drawPath(_vein, rib);
      c.restore();
    }

    void spray() {
      c.drawPath(
        _stem,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.4
          ..color = const Color(0xe3055445),
      );
      c.drawPath(_stem, gold);
      c.drawPath(_twig, gold);
      leaf(11, 203, -1.13, .95);
      leaf(20, 197, .22, 1.13);
      leaf(27, 194, -.58, .94);
      leaf(38, 192, .44, .78);
      leaf(13, 182, -1.98, .83);
      leaf(22, 160, -.45, 1.05);
      leaf(26, 152, -1.54, .88);
      leaf(33, 140, -.18, .88);
      leaf(41, 133, -.82, .78);
      leaf(10, 155, -1.85, 1);
      leaf(22, 217, .48, .92);
    }

    c.save();
    c.translate(-2, 248);
    c.scale(.95, .78);
    c.translate(0, -248);
    spray();
    c.restore();
    c.drawPath(_crown, gold);
    leaf(83, 16, 2.97, 1.07);
    leaf(80, 19, 2.0, 1.04);
    leaf(67, 25, 2.75, .9);
    leaf(55, 31, 2.14, .9);
    leaf(87, 13, 1.61, .82);
    leaf(117, 34, 1.27, 1.07);
    leaf(122, 52, 1.66, 1.24);
    // Light travels along the edges in response to a sip.
    for (final (i, p) in const [
      Offset(26, 194),
      Offset(48, 176),
      Offset(35, 164),
      Offset(79, 211),
      Offset(68, 45),
      Offset(48, 30),
      Offset(120, 85),
    ].indexed) {
      final glint = (idleWave ? .5 + .5 * math.sin(time * 1.9 + i * 2.7) : .35);
      final strength = (.2 + .6 * glint + pulse).clamp(0.0, 1.0);
      final pos = p.translate(0, -pulse * (4 + i % 3));
      final r = 6 * strength + 5 * pulse;
      c.drawCircle(
        pos,
        r,
        Paint()
          ..shader = ui.Gradient.radial(pos, r, [
            const Color(0xffffee8c).withValues(alpha: strength * .78),
            const Color(0x00ffe673),
          ]),
      );
      c.drawCircle(
        pos,
        1.55 * strength,
        Paint()..color = const Color(0xfffffbd6),
      );
    }
    if (pulse > 0) {
      final y = 248 * (1 - pourAge! / ThermosPainter.pourDuration);
      c.drawRect(
        rect,
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(0, y - 35),
            Offset(0, y + 35),
            [
              const Color(0x00ffef9f),
              Color.fromRGBO(255, 250, 181, .32 * pulse),
              const Color(0x00ffef9f),
            ],
            const [0, .5, 1],
          ),
      );
    }
    c.restore();
  }

  void _jadeBands(Canvas c, _Geometry g, Path base) {
    for (final rect in [g.neck, g.base]) {
      c.save();
      if (rect == g.base) {
        c.clipPath(base);
      } else {
        c.clipRect(rect);
      }
      c.translate(rect.left, rect.top);
      c.scale(rect.width / 132, rect.height / 26);
      c.drawRect(
        const Rect.fromLTWH(0, 0, 132, 26),
        Paint()
          ..shader = ui.Gradient.linear(
            Offset.zero,
            const Offset(132, 0),
            const [
              Color(0xff062825),
              Color(0xff0d5648),
              Color(0xff529d80),
              Color(0xff105749),
              Color(0xff042f2d),
              Color(0xff1b6858),
              Color(0xff031f21),
            ],
            const [0, .09, .19, .38, .76, .93, 1],
          ),
      );
      final brass = Paint()..shader = _gold(_shineX);
      c.drawRect(const Rect.fromLTWH(0, 0, 132, 2.6), brass);
      c.drawRect(const Rect.fromLTWH(0, 22, 132, 1.6), brass);
      c.drawRect(const Rect.fromLTWH(0, 4, 132, .8), brass);
      if (rect == g.base) {
        c.translate(66, 13);
        brass.shader = _gold(_shineX - 66);
        for (final angle in [-.85, 0.0, .85]) {
          c.save();
          c.rotate(angle);
          c.drawOval(const Rect.fromLTWH(-1.6, -6.8, 3.2, 8.8), brass);
          c.restore();
        }
        c.drawCircle(const Offset(0, 4), 1.1, brass);
        for (final sign in [-1, 1]) {
          c.drawLine(
            Offset(12.0 * sign, 0),
            Offset(35.0 * sign, 0),
            brass..strokeWidth = .7,
          );
        }
      }
      c.restore();
    }
  }
}
