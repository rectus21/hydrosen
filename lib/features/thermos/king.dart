part of 'thermos_painter.dart';

const _sun = Color(0xffffdf91);
const _brass = Color(0xffc88029);
void _regalMetal(Canvas c, Rect r) {
  final shape = RRect.fromRectAndRadius(r, const Radius.circular(6));
  c.drawRRect(
    shape,
    Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0xff321706),
          _brass,
          Color(0xff5b2a08),
          Color(0xff2c1405),
          Color(0xff73370e),
          _brass,
          Color(0xff311302),
        ],
        stops: [0, .08, .24, .5, .78, .93, 1],
      ).createShader(r),
  );
  final ink = Paint()
    ..color = _sun
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1;
  c.drawRRect(shape, ink);
  c.drawRRect(shape.deflate(2.5), ink..color = _brass);
  c.save();
  c.translate(r.center.dx, r.center.dy);
  c.scale(r.width / 130, r.height / 26);
  c.drawLine(const Offset(-14, 6), const Offset(14, 6), ink..color = _sun);
  c.drawArc(
    Rect.fromCircle(center: const Offset(0, 4), radius: 6),
    math.pi,
    math.pi,
    true,
    Paint()..color = _sun,
  );
  for (int i = 0; i <= 10; i++) {
    final a = math.pi * i / 10;
    final v = Offset(math.cos(a), -math.sin(a));
    c.drawLine(
      const Offset(0, 4) + v * 7.8,
      const Offset(0, 4) + v * (i.isEven ? 13 : 11),
      ink,
    );
  }
  for (final side in [-1.0, 1.0]) {
    c.save();
    c.scale(side, 1);
    c.drawPath(
      Path()
        ..moveTo(18, 6)
        ..quadraticBezierTo(36, 6, 51, -5),
      ink,
    );
    for (int i = 0; i < 6; i++) {
      c.save();
      c.translate(19 + 5.0 * i, 5 - .26 * i * i);
      c.rotate(-.65 - .075 * i);
      c.drawOval(const Rect.fromLTWH(0, -1.2, 8, 2.4), Paint()..color = _sun);
      c.rotate(.85);
      c.drawOval(const Rect.fromLTWH(1, 1, 7, 2), Paint()..color = _brass);
      c.restore();
    }
    c.restore();
  }
  c.restore();
}

void _savanna(Canvas c, _Geometry g, double time) {
  for (final dir in [-1.0, 1.0]) {
    c.save();
    c.translate(340, g.bottom + 3);
    c.scale(dir, 1);
    for (int i = 0; i < 14; i++) {
      final x = g.halfWidth - 3 - i * 2.7,
          h = (24 + 40 * (1 - i / 14) + 13 * math.sin(i * 2));
      final d = math.sin(time * .9 + i * .3) * 3 + math.sin(i * 12) * 11 - 4;
      final p = Paint()
        ..color = (i.isEven ? _sun : _brass).withValues(alpha: .92)
        ..strokeWidth = .82
        ..style = PaintingStyle.stroke;
      c.drawPath(
        Path()
          ..moveTo(x, 0)
          ..quadraticBezierTo(x + 5, -h * .6, x + d, -h),
        p,
      );
      if (i % 3 == 0) {
        c.save();
        c.translate(x + d, -h);
        c.rotate((d - 5) / h * 2);
        for (int j = 0; j < 8; j++) {
          c.drawOval(
            Rect.fromCenter(
              center: Offset(j.isEven ? 1.3 : -1.3, -j * 1.7),
              width: 1.45,
              height: 4,
            ),
            p,
          );
        }
        c.restore();
      }
    }
    c.restore();
  }
}

void _wildBand(Canvas c, Rect r, ThermosTheme t) {
  final rr = RRect.fromRectAndRadius(r, const Radius.circular(6));
  final light = t.bandLight, dark = t.band;
  c.drawRRect(
    rr,
    Paint()
      ..shader = LinearGradient(
        colors: [dark, light, dark, const Color(0xff111723), dark, light, dark],
        stops: const [0, .085, .22, .5, .78, .915, 1],
      ).createShader(r),
  );
  final line = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1
    ..color = light;
  c.drawRRect(rr, line);
  c.drawRRect(rr.deflate(2.3), line..color = light.withValues(alpha: .56));
  c.save();
  c.translate(r.center.dx, r.center.dy);
  c.scale(r.width / 120, r.height / 24);
  line.color = light;
  for (final d in [-1.0, 1.0]) {
    c.save();
    c.scale(d, 1);
    for (int i = 0; i < 4; i++) {
      final x = 15.0 + i * 6;
      c.drawPath(
        Path()
          ..moveTo(x + 5, -5)
          ..lineTo(x, 0)
          ..lineTo(x + 5, 5),
        line,
      );
    }
    c.restore();
  }
  c.rotate(math.pi / 4);
  c.drawRect(const Rect.fromLTWH(-5, -5, 10, 10), line);
  c.drawRect(const Rect.fromLTWH(-2, -2, 4, 4), Paint()..color = light);
  c.restore();
}

void _wildEtching(Canvas c, _Geometry g, ThermosTheme t) {
  for (final side in [-1.0, 1.0]) {
    c.save();
    c.translate(340, g.bottom);
    c.scale(side, 1);
    final edge = g.halfWidth - 1;
    for (int i = 0; i < 6; i++) {
      final x = edge - 9 * i, h = 78.0 - 10 * i;
      final p = Path()..moveTo(x, 0);
      switch (t.id) {
        case 'bengal':
          p.quadraticBezierTo(x - 24, -h * .5, x - 8, -h);
          p.quadraticBezierTo(x - 16, -h * .5, x + 5, 0);
        case 'korates':
          p
            ..lineTo(x - 12, -h * .4)
            ..lineTo(x - 5, -h * .5)
            ..lineTo(x - 20, -h)
            ..lineTo(x - 1, -h * .48)
            ..lineTo(x - 8, -h * .4)
            ..lineTo(x + 3, 0);
        case 'kutupkurdu':
          p
            ..lineTo(x - 13, -h * .56)
            ..lineTo(x - 20, -h * .32)
            ..lineTo(x - 32, 0);
        default:
          p.cubicTo(x - 16, -8, x - 38, -h * .64, x - 35, -h);
          p.quadraticBezierTo(x - 30, -h * .48, x + 5, 0);
      }
      c.drawPath(p, Paint()..color = t.band.withValues(alpha: .33));
      c.drawPath(
        p,
        Paint()
          ..color = t.bandLight.withValues(alpha: .83)
          ..style = PaintingStyle.stroke
          ..strokeWidth = .95,
      );
    }
    c.restore();
  }
}

void _wildShimmer(
  Canvas canvas,
  _Geometry geo,
  ThermosTheme theme,
  double x,
  double bloom,
) {
  final r = geo.base.deflate(2);
  canvas.save();
  canvas.clipRRect(RRect.fromRectAndRadius(r, const Radius.circular(4)));
  canvas.drawRect(
    r,
    Paint()
      ..shader = ui.Gradient.linear(
        Offset(340 + x - 90, r.top),
        Offset(340 + x - 42, r.bottom),
        const [Color(0x00ffffff), Color(0x99ffffff), Color(0x00ffffff)],
        const [0, .5, 1],
      ),
  );
  canvas.restore();
  if (bloom <= 0) return;
  canvas.save();
  canvas.clipPath(ThermosPainter._p(geo.body));
  final y = geo.bottom - (geo.bottom - geo.top) * .32;
  canvas.drawRect(
    Rect.fromLTRB(240, y - 60, 440, y + 60),
    Paint()
      ..shader = ui.Gradient.linear(
        Offset(340, y - 60),
        Offset(340, y + 60),
        [
          theme.bandLight.withValues(alpha: 0),
          theme.bandLight.withValues(alpha: bloom * .32),
          theme.bandLight.withValues(alpha: 0),
        ],
        const [0, .5, 1],
      ),
  );
  canvas.restore();
}
