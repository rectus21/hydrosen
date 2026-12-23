import 'atmosphere.dart';
import 'match.dart';
import '../../../l10n/l10n.dart';

import 'dart:math' as math;

import 'package:flutter/animation.dart';
import 'package:flutter/rendering.dart';

import '../celebration_style.dart';
import 'celebration_context.dart';

// Spor temalarında top ve hedef aynı sahnede, tebrik şeridinin üzerinde
// çizilir. Kapak hareketleri bu dosyada, saha ve top çizimi match.dart'ta.

const Map<String, SignatureCelebration> sportsCelebrations = {
  'yesilelma': _elma,
  'futbol': drawMatch,
  'basketbol': drawMatch,
  'voleybol': drawMatch,
  'karaejderha': _kara,
  'yarisarabasi': _yaris,
};

const Map<String, SignatureCelebration> sportsLoops = {
  'yesilelma': _elmaLoop,
  'futbol': drawMatch,
  'basketbol': drawMatch,
  'voleybol': drawMatch,
  'karaejderha': _karaLoop,
  'yarisarabasi': _yarisLoop,
};

const Map<String, CapPoseFn> sportsCapPoses = {
  'yesilelma': _elmaPose,
  'futbol': _futbolPose,
  'basketbol': _basketPose,
  'voleybol': _voleyPose,
  'karaejderha': _karaPose,
  'yarisarabasi': _yarisPose,
};

const Map<String, CapPoseFn> sportsLoopPoses = {
  'yesilelma': _elmaLoopPose,
  'futbol': _futbolLoopPose,
  'basketbol': _basketLoopPose,
  'voleybol': _voleyLoopPose,
  'karaejderha': _karaLoopPose,
  'yarisarabasi': _yarisLoopPose,
};

const _tau = math.pi * 2;

/// Kapak geometrisi: kapağın (poz uygulanmamış) merkezi ve genişliği. Toplar
/// kapak genişliğinin ~0.4'ü kadardır; zemin termosun alt çizgisidir.
class _G {
  _G(CelebrationContext c)
    : head = c.capCenter - Offset(c.pose.dx, c.pose.dy),
      w = c.capWidth / c.pose.scale;
  final Offset head;
  final double w;
  double get r => w * 0.2;
  double get ground => 470 - r;
}

const _minX = 168.0, _maxX = 512.0, _minY = 76.0;

double _back(double x) => Curves.easeOutBack.transform(x.clamp(0.0, 1.0));
double _sp(double t, double a, double b) => ((t - a) / (b - a)).clamp(0.0, 1.0);
double _eo(double x) => Curves.easeOutCubic.transform(x.clamp(0.0, 1.0));
double _hump(double x) => math.sin(x.clamp(0.0, 1.0) * math.pi);
double _lerp(double a, double b, double x) => a + (b - a) * x;
double _fract(double x) => x - x.floorToDouble();

/// Giriş ilerlemesi 0..1 (hareket azaltılmışken bitmiş kare).
double _ti(CelebrationContext c) => c.reduceMotion ? 0.72 : c.t;

/// Döngü fazı 0..1 (hareket azaltılmışken sabit).
double _lp(CelebrationContext c) => c.reduceMotion ? 0.25 : c.loop;

Paint _fill(CelebrationContext c, int hex, [double op = 1]) =>
    c.paintOf(hex, op);

Paint _line(CelebrationContext c, int hex, double w, [double op = 1]) =>
    c.paintOf(hex, op)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

// --- Ortak çizimler ----------------------------------------------------------

final _tpCache = <String, TextPainter>{};

/// Konuşma balonu: [at] merkez, [scale] 0..1.1 (büyüyerek belirir).
void _bubble(
  Canvas cv,
  CelebrationContext c,
  String text,
  Offset at,
  double scale,
  int ink, {
  double tailDx = 0,
  int fillHex = 0xFFFFFF,
}) {
  if (scale <= 0.02) return;
  final bucket = (c.alpha.clamp(0.0, 1.0) * 8).round();
  if (bucket <= 0) return;
  final tp = _tpCache.putIfAbsent('$text|$ink|$bucket|$fillHex', () {
    return TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w900,
          color: Color(0xFF000000 | ink).withValues(alpha: bucket / 8),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
  });
  final w = tp.width + 30, h = tp.height + 10;
  at = Offset(
    at.dx.clamp(_minX + w * scale / 2, _maxX - w * scale / 2),
    math.max(at.dy, _minY + h * scale / 2),
  );
  cv.save();
  cv.translate(at.dx, at.dy);
  cv.scale(scale);
  final body = RRect.fromRectAndRadius(
    Rect.fromCenter(center: Offset.zero, width: w, height: h),
    const Radius.circular(16),
  );
  final tail = Path()
    ..moveTo(-8, h / 2 - 2)
    ..lineTo(tailDx, h / 2 + 16)
    ..lineTo(8, h / 2 - 2)
    ..close();
  cv.drawPath(tail, _fill(c, fillHex));
  cv.drawRRect(body, _fill(c, fillHex));
  cv.drawRRect(body, _line(c, ink, 3));
  cv.drawPath(tail, _line(c, ink, 3));
  // Kuyruğun gövdeyle birleşen çizgisini sil.
  cv.drawLine(Offset(-6, h / 2), Offset(6, h / 2), _line(c, fillHex, 4));
  tp.paint(cv, Offset(-tp.width / 2, -tp.height / 2));
  cv.restore();
}

/// Tekrarlı zıplama: 0 = yerde, 1 = en yukarıda.
double _bounceH(double x) => math.sin(x * math.pi).abs();

CapPose _loopBounce(CelebrationContext c, double n, double h, double sway) {
  if (c.reduceMotion) return CapPose.identity;
  final b = _bounceH(_lp(c) * n);
  return CapPose(
    dy: -h * b,
    scale: 1 - 0.035 * (1 - b),
    rotation: sway * math.sin(_lp(c) * _tau * (n / 2)),
  );
}

// ============================================================ YEŞİL ELMA ===

const _elmaDrop = [
  (x: 177.0, delay: .08, radius: 31.0, tilt: -.22),
  (x: 244.0, delay: .65, radius: 26.0, tilt: .18),
  (x: 436.0, delay: .34, radius: 27.0, tilt: -.12),
  (x: 503.0, delay: .94, radius: 32.0, tilt: .27),
];

final _skin = Path()
  ..moveTo(0, -.69)
  ..cubicTo(-.48, -1.05, -1.04, -.77, -1, -.06)
  ..cubicTo(-.96, .52, -.56, 1.17, -.14, .96)
  ..quadraticBezierTo(0, .9, .16, .96)
  ..cubicTo(.6, 1.15, 1, .49, 1, -.11)
  ..cubicTo(1, -.74, .53, -1.03, 0, -.69);
final _sprout = Path()
  ..moveTo(.04, -.91)
  ..quadraticBezierTo(.23, -1.58, .99, -1.34)
  ..quadraticBezierTo(.7, -.72, .04, -.91);
final _stem = Path()
  ..moveTo(0, -.61)
  ..quadraticBezierTo(-.11, -1, .06, -1.34);
final _shine = Path()
  ..moveTo(-.74, -.19)
  ..quadraticBezierTo(-.72, -.48, -.47, -.55);
final _skinLight = const RadialGradient(
  center: Alignment(-.38, -.48),
  radius: .78,
  colors: [
    Color(0xfff8ff94),
    Color(0xffc7e51a),
    Color(0xff86b609),
    Color(0xff477812),
    Color(0xff9fd531),
  ],
  stops: [0, .36, .68, .91, 1],
).createShader(const Rect.fromLTRB(-1, -1, 1, 1));

void _orchard(Canvas cv, CelebrationContext c, {double? loop}) {
  const floor = 485.0;
  for (final d in _elmaDrop) {
    final settled = loop != null || c.reduceMotion;
    final t = settled ? 2.0 : c.elapsed - d.delay;
    if (t <= 0) continue;
    final r = d.radius;
    final side = d.x < 340 ? -1.0 : 1.0;
    final fall = .73 + (32 - r) * .012;
    final u = _sp(t, 0, fall);
    final hit = t - fall;
    // Two progressively shorter ballistic arcs after contact.
    double arc(double start, double length, double height) {
      final v = _sp(hit, start, start + length);
      return 4 * height * v * (1 - v);
    }

    final lift =
        (floor - r - _leafY0) * (1 - u * u) +
        arc(0, .39, 65) +
        arc(.39, .18, 14);
    final squash =
        .14 * _hump(_sp(hit, -.04, .07)) + .065 * _hump(_sp(hit, .36, .45));
    final drift = (d.x - 340).abs() > 130 ? side : -side;
    final x = d.x - drift * (14 * (1 - u) + 10 * (1 - _eo(hit / .57)));
    final angle =
        d.tilt +
        side *
            (-.83 * (1 - u) +
                .32 *
                    math.sin(12 * hit) *
                    math.exp(-5 * math.max(0, hit)) *
                    _sp(hit, 0, .06)) +
        (loop == null || c.reduceMotion
            ? 0
            : .055 * math.sin(loop * _tau) * side);
    final op = _sp(t, 0, .14);
    final near = 1 - _sp(lift, 0, 105);
    cv.drawOval(
      Rect.fromCenter(
        center: Offset(x, floor),
        width: r * (1.1 + .65 * near),
        height: r * .24,
      ),
      _fill(c, 0x24350a, .32 * near * op),
    );
    if (hit > 0 && hit < .32) {
      final k = hit / .32;
      for (final dir in [-1, 1]) {
        c.star(
          cv,
          Offset(x + dir * r * (.72 + .6 * k), floor - r * (.4 + 1.25 * k)),
          8 * _hump(k),
          0xfff9a3,
        );
      }
    }
    cv.save();
    cv.translate(x, floor - r * (1 - squash) - lift);
    cv.scale(r * (1 + squash), r * (1 - squash));
    cv.rotate(angle);
    cv.drawPath(_skin, _fill(c, 0xffffff, op)..shader = _skinLight);
    cv.drawPath(
      _skin,
      _line(c, c.painter.night ? 0xe8fc83 : 0x5a8511, .044, op),
    );
    cv.drawOval(
      const Rect.fromLTRB(-.27, -.73, .27, -.54),
      _fill(c, 0x577213, .58 * op),
    );
    cv.drawPath(_stem, _line(c, 0x71380f, .14, op));
    cv.drawPath(_sprout, _fill(c, 0x478515, op));
    cv.drawLine(
      const Offset(.09, -.93),
      const Offset(.81, -1.28),
      _line(c, 0xbbe647, .045, op),
    );
    cv.drawPath(_shine, _line(c, 0xffffff, .115, .83 * op));
    for (final dot in const [
      Offset(.57, .04),
      Offset(.66, .19),
      Offset(.42, .29),
      Offset(-.56, .37),
      Offset(-.4, .47),
    ]) {
      cv.drawCircle(dot, .032, _fill(c, 0xffffbc, .86 * op));
    }
    cv.restore();
  }
}

CapPose _elmaPose(CelebrationContext c) {
  final t = c.t;
  final a = _hump(_sp(t, 0.12, 0.26));
  final b = _hump(_sp(t, 0.28, 0.4));
  return CapPose(dy: -12 * a - 8 * b, rotation: 0.05 * (a - b));
}

CapPose _elmaLoopPose(CelebrationContext c) => _loopBounce(c, 2, 9, 0.03);

void _leaf(
  Canvas cv,
  CelebrationContext c,
  Offset p,
  double s,
  double rot,
  int hex,
  double op,
) {
  if (op <= 0.02) return;
  cv.save();
  cv.translate(p.dx, p.dy);
  cv.rotate(rot);
  final path = Path()
    ..moveTo(-s, 0)
    ..quadraticBezierTo(0, -s * 0.8, s, 0)
    ..quadraticBezierTo(0, s * 0.8, -s, 0);
  cv.drawPath(path, _fill(c, hex, op));
  cv.drawLine(
    Offset(-s, 0),
    Offset(s * 0.7, 0),
    _line(c, 0x2F6B1F, 1.8, 0.7 * op),
  );
  cv.restore();
}

const _leafColors = [0x7CC243, 0xA8DB6A, 0x4E9A2E, 0x9AD25E];
const _leafY0 = 82.0;

void _elma(Canvas cv, CelebrationContext c) {
  final g = _G(c);
  final el = c.reduceMotion ? 2.4 : c.elapsed;
  if (!c.reduceMotion) {
    for (var i = 0; i < 14; i++) {
      final tau = el - 0.05 - c.rand(i, 1) * 1.0;
      if (tau < 0) continue;
      final y = _leafY0 + 170 * tau;
      if (y > g.ground + 20) continue;
      final x =
          340 +
          (i.isEven ? -1 : 1) * (100 + c.rand(i, 2) * 65) +
          12 * math.sin(tau * 3 + i);
      final fade = math.min(
        ((y - _leafY0) / 24).clamp(0.0, 1.0),
        ((g.ground + 20 - y) / 40).clamp(0.0, 1.0),
      );
      _leaf(
        cv,
        c,
        Offset(x, y),
        12 + 5 * c.rand(i, 3),
        tau * 2.5 + i + math.sin(tau * 4) * 0.5,
        _leafColors[i % 4],
        fade,
      );
    }
  }
  _orchard(cv, c);
}

void _elmaLoop(Canvas cv, CelebrationContext c) {
  final g = _G(c);
  final l = _lp(c);
  for (var i = 0; i < 10; i++) {
    final k = _fract(l + i / 10);
    final y = _leafY0 + k * (g.ground - _leafY0);
    final x =
        340 +
        (i.isEven ? -1 : 1) * (102 + i * 37 % 60) +
        12 * math.sin(k * _tau * 2 + i);
    _leaf(
      cv,
      c,
      Offset(x, y),
      12 + (i % 3) * 2,
      k * _tau * 1.5 + i + 0.5 * math.sin(k * _tau * 3),
      _leafColors[i % 4],
      _hump(k) * 0.95,
    );
  }
  _orchard(cv, c, loop: l);
}

// ================================================================= FUTBOL ===

CapPose _futbolPose(CelebrationContext c) {
  final a = _hump(_sp(c.t, 0.3, 0.46));
  final b = _hump(_sp(c.t, 0.44, 0.6));
  return CapPose(
    dy: -10 * a - 6 * b,
    rotation: 0.06 * (a - b),
    scale: 1 - 0.03 * a,
  );
}

CapPose _futbolLoopPose(CelebrationContext c) => _loopBounce(c, 3, 15, 0.05);

CapPose _basketPose(CelebrationContext c) {
  final a = _hump(_sp(c.t, 0.4, 0.56));
  final b = _hump(_sp(c.t, 0.54, 0.7));
  return CapPose(dy: -10 * a - 6 * b, rotation: -0.05 * (a - b));
}

CapPose _basketLoopPose(CelebrationContext c) => _loopBounce(c, 2, 14, 0.03);

CapPose _voleyPose(CelebrationContext c) {
  final a = _hump(_sp(c.t, 0.44, 0.6));
  return CapPose(dy: -11 * a, scale: 1 + 0.03 * a, rotation: -0.04 * a);
}

CapPose _voleyLoopPose(CelebrationContext c) => _loopBounce(c, 2, 8, 0.025);

// =========================================================== KARA EJDERHA ===

CapPose _karaPose(CelebrationContext c) {
  final t = c.t;
  // Kısa ağır sarsıntı, sonra kükreme: hafif öne eğilip büyür.
  final shake = (1 - _sp(t, 0.0, 0.2)) * (t < 0.2 ? 1 : 0);
  final roar = _hump(_sp(t, 0.18, 0.5));
  return CapPose(
    dx: 4 * shake * math.sin(t * 90),
    dy: 2 * shake * math.sin(t * 70) - 5 * roar,
    scale: 1 + 0.06 * roar,
    rotation: 0.02 * shake * math.sin(t * 60),
  );
}

CapPose _karaLoopPose(CelebrationContext c) {
  if (c.reduceMotion) return CapPose.identity;
  final b = 0.5 - 0.5 * math.cos(_lp(c) * _tau);
  return CapPose(scale: 1 + 0.025 * b, dy: -2 * b);
}

Offset _clampP(Offset p, [double m = 6]) =>
    Offset(p.dx.clamp(_minX + m, _maxX - m), math.max(_minY + m, p.dy));

void _kara(Canvas cv, CelebrationContext c) => dragonBreath(cv, c);

void _karaLoop(Canvas cv, CelebrationContext c) => dragonBreath(cv, c);

// ========================================================= YARIŞ ARABASI ===

CapPose _yarisPose(CelebrationContext c) {
  final t = c.t;
  final rev = math.sin(t * 120) * (1 - _sp(t, 0.0, 0.14)) * (t < 0.14 ? 1 : 0);
  final hop = _hump(_sp(t, 0.16, 0.34));
  return CapPose(dx: 2 * rev, dy: -10 * hop + 1.5 * rev, scale: 1 + 0.03 * hop);
}

CapPose _yarisLoopPose(CelebrationContext c) => _loopBounce(c, 6, 3.5, 0.01);

void _speedLines(
  Canvas cv,
  CelebrationContext c,
  _G g,
  double phase,
  double op,
) {
  final top = c.capImagePt(0.5, 0.4).dy;
  final bot = c.capImagePt(0.5, 0.92).dy;
  for (var i = 0; i < 12; i++) {
    final side = i.isEven;
    final k = _fract(phase + c.rand(i, 1));
    final y = _lerp(top, bot, (i % 6) / 5 + 0.0) + (c.rand(i, 2) - 0.5) * 8;
    final len = 34 + 30 * c.rand(i, 3);
    final lo = side ? _minX + 4 : 428.0;
    final hi = side ? 262.0 : _maxX - 4;
    // Çizgiler arabanın gittiği yönün tersine akar (kenara doğru).
    final x0 = side ? _lerp(hi, lo, k) : _lerp(lo, hi, k);
    final x1 = side ? x0 + len : x0 - len;
    final a = math.min(x0, x1).clamp(lo, hi),
        b = math.max(x0, x1).clamp(lo, hi);
    cv.drawLine(
      Offset(a, math.max(_minY, y)),
      Offset(b, math.max(_minY, y)),
      _line(c, i % 3 == 0 ? 0xD8282A : 0xFFFFFF, 3.5, op * _hump(k)),
    );
  }
}

void _tyreSmoke(
  Canvas cv,
  CelebrationContext c,
  double secs,
  double life,
  double n,
) {
  for (var s = 0; s < 2; s++) {
    final base = c.capImagePt(s == 0 ? 0.14 : 0.86, 0.94);
    for (var i = 0; i < n; i++) {
      final k = (secs - 0.1 - i * 0.18) / life;
      if (k <= 0 || k >= 1) continue;
      final dir = s == 0 ? -1.0 : 1.0;
      final p = base + Offset(dir * (6 + 22 * _eo(k)), -26 * _eo(k) + 6);
      cv.drawCircle(
        _clampP(p, 10),
        7 + 14 * k,
        _fill(c, 0xE4E4EA, 0.75 * (1 - k)),
      );
    }
  }
}

void _flag(
  Canvas cv,
  CelebrationContext c,
  Offset pole,
  double top,
  double pop,
  double phase,
) {
  if (pop <= 0.02) return;
  const cols = 5, rows = 3;
  const cell = 12.0;
  final base = _lerp(470, top, _eo(pop));
  cv.drawLine(
    Offset(pole.dx, 470),
    Offset(pole.dx, base),
    _line(c, 0x3A3A40, 5),
  );
  if (pop < 0.6) return;
  final fo = ((pop - 0.6) / 0.4).clamp(0.0, 1.0);
  for (var j = 0; j < cols; j++) {
    final wy = 3.5 * math.sin(phase - j * 0.9) * (j / cols + 0.2);
    for (var r = 0; r < rows; r++) {
      final x = pole.dx - (j + 1) * cell * fo;
      final y = base + r * cell + wy;
      cv.drawRect(
        Rect.fromLTWH(x, y, cell * fo + 0.6, cell + 0.6),
        _fill(c, (j + r).isEven ? 0x2A2A30 : 0xFFFFFF),
      );
    }
  }
  cv.drawRect(
    Rect.fromLTWH(
      pole.dx - cols * cell * fo,
      base,
      cols * cell * fo,
      rows * cell,
    ),
    _line(c, 0x2A2A30, 1.5, 0.0),
  );
}

void _yaris(Canvas cv, CelebrationContext c) {
  final g = _G(c);
  final t = _ti(c);
  final el = c.reduceMotion ? 2.4 : c.elapsed;
  if (!c.reduceMotion) {
    _speedLines(cv, c, g, el * 1.1, 0.85 * _sp(t, 0.02, 0.1));
    _tyreSmoke(cv, c, el, 1.1, 4);
    c.kind(cv, CelebrationKind.confetti, const [0xD8282A, 0xFFFFFF, 0x2A2A30]);
  }
  final poleX = math.max(_minX + 84, g.head.dx - g.w * 0.62);
  final top = math.max(_minY + 6, c.capImagePt(0.5, 0.4).dy - 4);
  _flag(cv, c, Offset(poleX, 0), top, _sp(t, 0.04, 0.22), el * 9);
  _bubble(
    cv,
    c,
    ActiveL10n.current.sfxVroom,
    Offset(g.head.dx + g.w * 0.42, c.capImagePt(0.5, 0.36).dy - 8),
    _back(_sp(t, 0.2, 0.34)),
    0xD8282A,
    tailDx: -22,
  );
}

void _yarisLoop(Canvas cv, CelebrationContext c) {
  final g = _G(c);
  final l = _lp(c);
  _speedLines(cv, c, g, l * 2, 0.8);
  final poleX = math.max(_minX + 84, g.head.dx - g.w * 0.62);
  final top = math.max(_minY + 6, c.capImagePt(0.5, 0.4).dy - 4);
  _flag(cv, c, Offset(poleX, 0), top, 1, l * _tau * 3);
}
