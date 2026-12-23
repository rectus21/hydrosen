import 'celebrations/match.dart';
import 'celebrations/nature.dart';
import 'celebrations/scene_motifs.dart';
import '../../l10n/l10n.dart';

import 'dart:math' as math;

import 'package:flutter/animation.dart';
import 'package:flutter/rendering.dart';

import 'celebration_style.dart';
import 'celebrations/celebration_registry.dart';
import 'svg_path.dart';
import 'thermos_painter.dart';
import 'thermos_theme.dart';

/// Hedefe ulaşınca termos kartının üstünde oynayan, temaya özgü kutlama.
/// [ThermosPainter] ile aynı tasarım koordinatlarını kullanır; böylece
/// parçacıklar kapağa ve arka plana göre doğru yere düşer.
///
/// Temalar (Termos-ve-Temalar.md fikir notundan):
/// - Klasik: termosun çevresinde genişleyen su damlası halkası.
/// - Çilek: yükselen kalpler.
/// - Kaplan: kükreme dalgaları ve turuncu-siyah konfeti.
/// - Panda: süzülen bambu yaprakları (panda kapakta güler).
/// - Tekboynuz: boynuz parlar, gökkuşağı yıldız tozu.
/// - Astronot: kaskın vizöründe kayan "TEBRİKLER!" yazısı ve yıldızlar.
/// - Kamp: pusula iğnesi döner, güneş ışınları parlar, kıvılcımlar yükselir.
class CelebrationPainter extends CustomPainter {
  CelebrationPainter({
    required this.theme,
    required this.shape,
    required this.t,
    this.night = false,
    this.reduceMotion = false,
    this.level = 1.0,
    this.loop,
    this.loopCount = 0,
    this.intensity = 1.0,
    this.sceneToLocal,
  });

  /// Hedef aşıldığı sürece oynayan döngü evresi için çizici. [loop] 0..1
  /// tekrarlayan evre, [loopCount] kaçıncı tur. Varsayılan imza kutlamasının
  /// orta bölümü (t ~0.18..0.88) döngüsel olarak yeniden oynatılır; tur
  /// başında/sonunda kısa bir alfa geçişi vardır (sıçrama olmaz).
  factory CelebrationPainter.looping({
    required ThermosTheme theme,
    required ThermosShape shape,
    required double loop,
    int loopCount = 0,
    bool night = false,
    bool reduceMotion = false,
    double level = 1.0,
    double intensity = loopIntensity,
    Offset? Function(double u, double v)? sceneToLocal,
  }) {
    final l = loop - loop.floorToDouble();
    return CelebrationPainter(
      theme: theme,
      shape: shape,
      t: loopT0 + (loopT1 - loopT0) * l,
      night: night,
      reduceMotion: reduceMotion,
      level: level,
      loop: l,
      loopCount: loopCount,
      intensity: intensity,
      sceneToLocal: sceneToLocal,
    );
  }

  /// Döngü süresi (sn) ve varsayılan eşleme penceresi.
  static const loopPeriod = 3.2;
  static const loopT0 = 0.18, loopT1 = 0.88;
  static const loopIntensity = 0.8;

  /// Sahne görselindeki normalleştirilmiş noktayı (u, v) bu katmanın yerel
  /// konumuna çeviren işlev (sahne yoksa null döner).
  final Offset? Function(double u, double v)? sceneToLocal;

  Size _size = Size.zero;

  /// Sahne noktasını kart (tasarım) koordinatına çevirir.
  Offset? sceneToDesign(double u, double v) {
    final p = sceneToLocal?.call(u, v);
    if (p == null || _size.isEmpty) return null;
    final s = math.min(
      _size.width / designRect.width,
      _size.height / designRect.height,
    );
    return Offset(
      (p.dx - (_size.width - designRect.width * s) / 2) / s + designRect.left,
      (p.dy - (_size.height - designRect.height * s) / 2) / s + designRect.top,
    );
  }

  /// Döngü evresi 0..1 (giriş kutlamasında null).
  final double? loop;
  final int loopCount;

  /// Efekt şiddeti: giriş 1.0, döngü ~0.8.
  final double intensity;

  bool get looping => loop != null;

  /// Tur başı/sonu alfa geçişi (0..1).
  static double loopFade(double loop) =>
      (math.min(loop, 1 - loop) / 0.08).clamp(0.0, 1.0);

  /// Su doluluğu 0..1 (imza kutlamalarına çapa olarak verilir).
  final double level;

  final ThermosTheme theme;
  final ThermosShape shape;

  /// Kutlamanın ilerlemesi, 0..1.
  final double t;

  /// "Animasyonları azalt": vizör yazısı kaymaz, sığacak şekilde ortada durur.
  final bool reduceMotion;
  final bool night;

  bool get _chubby => shape == ThermosShape.chubby;

  /// Tombul kapak çizimindeki bir noktayı, ThermosPainter'ın küçülttüğü
  /// kapağa göre dönüştürür (ince termos için değişmez).
  Offset _capPt(double x, double y) => _chubby
      ? Offset(
          340 + (x - 340) * chubbyCapScale,
          208 + (y - 208) * chubbyCapScale,
        )
      : Offset(x, y);

  /// Başta hızlı belirir, sonda yumuşakça söner.
  double get _alpha {
    final l = loop;
    if (l != null) return loopFade(l) * (0.5 + 0.5 * intensity);
    if (t < 0.08) return t / 0.08;
    if (t > 0.8) return ((1 - t) / 0.2).clamp(0.0, 1.0);
    return 1;
  }

  /// Parçacık başına sabit, tekrarlanabilir "rastgele" değer (0..1).
  static double rnd(int i, int salt) => _r(i, salt);

  /// Genel zarf (imza kutlamaları da kullanır).
  double get alphaEnvelope => _alpha;

  Paint paintOf(int hex, [double op = 1]) => _paint(hex, op);

  void drawStar(Canvas canvas, Offset c, double r, int hex, [double op = 1]) =>
      _star(canvas, c, r, hex, op);

  /// Genel parçacık efektini (CelebrationKind) çizer.
  void drawKind(Canvas canvas, CelebrationKind kind, List<int> colors) =>
      _generic(canvas, CelebrationStyle(kind, colors));

  static double _r(int i, int salt) {
    final v = math.sin(i * 127.1 + salt * 311.7) * 43758.5453;
    return v - v.floorToDouble();
  }

  Paint _paint(int hex, [double op = 1]) =>
      Paint()
        ..color = Color(0xFF000000 | hex)
            .withValues(alpha: (op * _alpha).clamp(0.0, 1.0));

  @override
  void paint(Canvas canvas, Size size) {
    _size = size;
    final scale = math.min(
      size.width / designRect.width,
      size.height / designRect.height,
    );
    canvas.save();
    canvas.translate(
      (size.width - designRect.width * scale) / 2,
      (size.height - designRect.height * scale) / 2,
    );
    canvas.scale(scale);
    canvas.translate(-designRect.left, -designRect.top);
    // Sprite tabanlı kutlamalar (fxThemeIds) kart kırpmasına tabi değildir.
    final family = theme.id;
    if (!fxThemeIds.contains(family)) {
      canvas.clipRRect(
        RRect.fromRectAndRadius(designRect, const Radius.circular(24)),
      );
    }
    if (!looping &&
        !wildThemeIds.contains(theme.id) &&
        family != 'boga' &&
        family != 'karaejderha' &&
        !matchIds.contains(theme.id) &&
        !natureScenes.containsKey(theme.id)) {
      SceneMotifs(canvas, theme, t, night).draw();
    }
    final signature =
        (looping ? signatureLoops[family] : null) ??
        signatureCelebrations[family];
    if (signature != null) {
      // İmza kutlaması genel efektin yerine geçer; kapağın üstünde çizilir.
      signature(
        canvas,
        CelebrationContext(
          painter: this,
          level: level,
          pose: resolveCapPose(this),
        ),
      );
      canvas.restore();
      return;
    }
    switch (theme.id) {
      case 'cilek':
        _hearts(canvas);
      case 'kaplan':
        _roar(canvas);
        _confetti(canvas, const [0xEF9F27, 0xBA7517, 0x2C2C2A, 0xFAC775]);
      case 'panda':
        _falling(canvas, const [0x1D9E75, 0x97C459, 0x639922], flowers: false);
      case 'tekboynuz':
        _hornGlow(canvas);
        _stardust(canvas);
      case 'astronot':
        _twinkles(
          canvas,
          const [0xFFFFFF, 0xFFE58F, 0x9CCBF5, 0x5DCAA5],
          count: 24,
          boost: 1.6,
        );
        _shootingStars(canvas);
        _visorText(canvas);
      case 'kamp':
        _sunRays(canvas);
        _embers(canvas);
        _compassSpin(canvas);
      default:
        _generic(canvas, theme.celebration);
    }
    canvas.restore();
  }

  /// Özel kutlaması olmayan (8 özgün tema dışındaki) temalar için.
  void _generic(Canvas canvas, CelebrationStyle? style) {
    final colors = (style == null || style.colors.isEmpty)
        ? null
        : style.colors;
    switch (style?.kind ?? CelebrationKind.droplets) {
      case CelebrationKind.droplets:
        _dropletRing(canvas, colors);
      case CelebrationKind.hearts:
        _hearts(canvas, colors ?? _heartColors);
      case CelebrationKind.confetti:
        _confetti(canvas, colors ?? _rainbow);
      case CelebrationKind.fallingLeaves:
        _falling(canvas, colors ?? _rainbow, flowers: false);
      case CelebrationKind.fallingFlowers:
        _falling(canvas, colors ?? _rainbow, flowers: true);
      case CelebrationKind.stardust:
        _stardust(canvas, colors ?? _rainbow);
      case CelebrationKind.twinkles:
        _twinkles(canvas, colors ?? const [0xFFFFFF]);
      case CelebrationKind.embers:
        _embers(canvas, colors ?? _emberColors);
      case CelebrationKind.snow:
        _snow(canvas, colors ?? const [0xFFFFFF, 0xE6F1FB]);
      case CelebrationKind.bubbles:
        _bubbles(canvas, colors ?? const [0xB5D4F4, 0x85B7EB]);
    }
  }

  // --- Genel: kar, baloncuk ---------------------------------------------------

  void _snow(Canvas canvas, List<int> colors) {
    for (var i = 0; i < 28; i++) {
      final delay = _r(i, 21) * 0.4;
      final p = ((t - delay) / (1 - delay)).clamp(0.0, 1.0);
      if (p <= 0) continue;
      final x = 130 + _r(i, 22) * 420 + math.sin(p * 6 + i) * 16;
      final y = -10 + p * (400 + _r(i, 23) * 120);
      canvas.drawCircle(
        Offset(x, y),
        2.5 + _r(i, 24) * 3.5,
        _paint(colors[i % colors.length], 0.95),
      );
    }
  }

  void _bubbles(Canvas canvas, List<int> colors) {
    for (var i = 0; i < 18; i++) {
      final delay = _r(i, 25) * 0.4;
      final p = ((t - delay) / (1 - delay)).clamp(0.0, 1.0);
      if (p <= 0) continue;
      final x = 150 + _r(i, 26) * 380 + math.sin(p * 8 + i) * 12;
      final y = 510 - p * (330 + _r(i, 27) * 160);
      final r = 5 + _r(i, 28) * 9;
      final c = colors[i % colors.length];
      canvas.drawCircle(Offset(x, y), r, _paint(c, 0.25));
      canvas.drawCircle(
        Offset(x, y),
        r,
        _paint(c, 0.9)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
      canvas.drawCircle(
        Offset(x - r * 0.35, y - r * 0.35),
        r * 0.2,
        _paint(0xFFFFFF, 0.9),
      );
    }
  }

  // --- Klasik ---------------------------------------------------------------

  void _dropletRing(Canvas canvas, [List<int>? colors]) {
    const n = 14;
    final e = Curves.easeOutCubic.transform(t);
    for (var ring = 0; ring < 2; ring++) {
      final radius = 40 + e * (170 + ring * 50);
      for (var i = 0; i < n; i++) {
        final a = (i + ring * 0.5) / n * 2 * math.pi + t * 0.6;
        final c = Offset(
          340 + math.cos(a) * radius,
          320 + math.sin(a) * radius,
        );
        canvas.save();
        canvas.translate(c.dx, c.dy);
        canvas.rotate(a + math.pi / 2);
        // Damla: sivri ucu dışarı bakar.
        final s = 1.0 - ring * 0.25;
        canvas.drawPath(
          Path()
            ..moveTo(0, -12 * s)
            ..quadraticBezierTo(8 * s, 0, 0, 6 * s)
            ..quadraticBezierTo(-8 * s, 0, 0, -12 * s)
            ..close(),
          _paint(
            colors == null
                ? (ring == 0 ? 0x378ADD : 0x85B7EB)
                : colors[(i + ring) % colors.length],
            0.9,
          ),
        );
        canvas.restore();
      }
    }
  }

  // --- Çilek ----------------------------------------------------------------

  static const _heartColors = [0xE24B4A, 0xED93B1, 0xD4537E, 0xF09595];

  void _hearts(Canvas canvas, [List<int> colors = _heartColors]) {
    for (var i = 0; i < 16; i++) {
      final delay = _r(i, 1) * 0.35;
      final p = ((t - delay) / (1 - delay)).clamp(0.0, 1.0);
      if (p <= 0) continue;
      final x = 140 + _r(i, 2) * 400 + math.sin(p * 6 + i) * 14;
      final y = 520 - p * (300 + _r(i, 3) * 200);
      final s = 8 + _r(i, 4) * 8;
      canvas.save();
      canvas.translate(x, y);
      canvas.scale(s / 10);
      canvas.drawPath(
        Path()
          ..moveTo(0, 8)
          ..cubicTo(-12, 0, -10, -10, 0, -4)
          ..cubicTo(10, -10, 12, 0, 0, 8)
          ..close(),
        _paint(colors[i % colors.length], 0.9),
      );
      canvas.restore();
    }
  }

  // --- Kaplan ---------------------------------------------------------------

  void _roar(Canvas canvas) {
    final cy = _chubby ? _capPt(340, 170).dy : 140.0;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 3; i++) {
      final p = ((t * 2.2 - i * 0.25) % 1.0).clamp(0.0, 1.0);
      if (t > 0.7) break;
      final r = 30 + p * 70;
      final op = (1 - p) * 0.8;
      for (final side in const [-1, 1]) {
        final cx = 340.0 + side * (_chubby ? 100 * chubbyCapScale : 56);
        canvas.drawArc(
          Rect.fromCircle(center: Offset(cx, cy), radius: r),
          side > 0 ? -0.6 : math.pi - 0.6,
          1.2,
          false,
          stroke
            ..strokeWidth = 4
            ..color = _paint(0xBA7517, op).color,
        );
      }
    }
  }

  void _confetti(Canvas canvas, List<int> colors) {
    final origin = _chubby ? _capPt(340, 110) : const Offset(340, 120);
    for (var i = 0; i < 30; i++) {
      final ang = -math.pi / 2 + (_r(i, 5) - 0.5) * 2.4;
      final speed = 240 + _r(i, 6) * 220;
      final x = origin.dx + math.cos(ang) * speed * t;
      final y = origin.dy + math.sin(ang) * speed * t + 520 * t * t;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(t * 12 * (_r(i, 7) - 0.5));
      canvas.drawRect(
        const Rect.fromLTWH(-5, -3, 10, 6),
        _paint(colors[i % colors.length]),
      );
      canvas.restore();
    }
  }

  // --- Panda --------------------------------------------------------

  void _falling(Canvas canvas, List<int> colors, {required bool flowers}) {
    for (var i = 0; i < 18; i++) {
      final delay = _r(i, 8) * 0.3;
      final p = ((t - delay) / (1 - delay)).clamp(0.0, 1.0);
      if (p <= 0) continue;
      final x = 130 + _r(i, 9) * 420 + math.sin(p * 7 + i) * 22;
      final y = -10 + p * (380 + _r(i, 10) * 140);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(math.sin(p * 5 + i) * 0.9);
      if (flowers && i % 4 == 0) {
        for (var k = 0; k < 5; k++) {
          final a = k * 2 * math.pi / 5;
          canvas.drawCircle(
            Offset(math.cos(a) * 5, math.sin(a) * 5),
            4,
            _paint(0xFFFFFF),
          );
        }
        canvas.drawCircle(Offset.zero, 3, _paint(0xFAC775));
      } else {
        canvas.drawOval(
          const Rect.fromLTWH(-12, -4, 24, 8),
          _paint(colors[i % colors.length], 0.95),
        );
      }
      canvas.restore();
    }
  }

  // --- Tekboynuz -------------------------------------------------------------

  void _hornGlow(Canvas canvas) {
    final tip = _chubby ? _capPt(340, 30) : const Offset(340, 60);
    final pulse = 0.6 + 0.4 * math.sin(t * math.pi * 6);
    canvas.drawCircle(
      tip,
      26 + pulse * 10,
      _paint(0xFAC775, 0.35 * pulse)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );
    canvas.drawCircle(tip, 6, _paint(0xFFFFFF, 0.9 * pulse));
  }

  static const _rainbow = [
    0xE24B4A,
    0xEF9F27,
    0xFAC775,
    0x97C459,
    0x85B7EB,
    0xAFA9EC,
  ];

  void _stardust(Canvas canvas, [List<int> colors = _rainbow]) {
    final origin = _chubby ? _capPt(340, 30) : const Offset(340, 60);
    for (var i = 0; i < 26; i++) {
      final delay = _r(i, 11) * 0.3;
      final p = ((t - delay) / (1 - delay)).clamp(0.0, 1.0);
      if (p <= 0) continue;
      final ang = math.pi * (0.1 + _r(i, 12) * 0.8);
      final dist = p * (140 + _r(i, 13) * 160);
      final x = origin.dx + math.cos(ang) * dist * (i.isEven ? 1 : -1);
      final y = origin.dy + math.sin(ang) * dist * 0.9 + p * p * 120;
      final twinkle = 0.6 + 0.4 * math.sin(p * 20 + i);
      _star(
        canvas,
        Offset(x, y),
        (5 + _r(i, 14) * 5) * twinkle,
        colors[i % colors.length],
      );
    }
  }

  void _star(Canvas canvas, Offset c, double r, int hex, [double op = 1]) {
    final path = Path();
    for (var k = 0; k < 8; k++) {
      final a = k * math.pi / 4 - math.pi / 2;
      final rr = k.isEven ? r : r * 0.35;
      final pt = c + Offset(math.cos(a) * rr, math.sin(a) * rr);
      k == 0 ? path.moveTo(pt.dx, pt.dy) : path.lineTo(pt.dx, pt.dy);
    }
    canvas.drawPath(path..close(), _paint(hex, op));
  }

  // --- Astronot --------------------------------------------------------------

  void _twinkles(
    Canvas canvas,
    List<int> colors, {
    int count = 14,
    double boost = 1,
  }) {
    for (var i = 0; i < count; i++) {
      final x = 140 + _r(i, 15) * 400;
      final y = 20 + _r(i, 16) * 460;
      final tw = math.max(0.0, math.sin(t * math.pi * 4 + i * 1.3));
      _star(
        canvas,
        Offset(x, y),
        (4 + tw * 6) * boost,
        colors[i % colors.length],
        tw,
      );
    }
  }

  /// Gökyüzünde çapraz kayan üç kuyruklu yıldız.
  void _shootingStars(Canvas canvas) {
    for (var i = 0; i < 3; i++) {
      final p = t * 1.4 - i * 0.22;
      if (p < 0 || p > 1) continue;
      final head = Offset(520 - p * 330 - i * 20, 40 + i * 90 + p * 150);
      final tail = head + const Offset(54, -26);
      final fade = math.sin(p * math.pi);
      canvas.drawLine(
        head,
        tail,
        Paint()
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round
          ..color = _paint(0xFFFFFF, 0.8 * fade).color,
      );
      canvas.drawCircle(head, 3.5, _paint(0xFFFFFF, fade));
    }
  }

  static String get visorMessage => ActiveL10n.current.celebrationVisorLong;
  static String get visorStaticText => ActiveL10n.current.celebrationVisorShort;

  void _visorText(Canvas canvas) {
    canvas.save();
    if (_chubby) {
      canvas.translate(340, 208);
      canvas.scale(chubbyCapScale);
      canvas.translate(-340, -208);
    }
    final visor = _chubby ? _visorChubby : _visorSlim;
    final b = visor.getBounds();
    // Vizör kutlama boyunca yeşil parlar.
    final glow = 0.25 + 0.15 * math.sin(t * math.pi * 8);
    canvas.drawPath(visor, _paint(0x5DCAA5, glow));
    final tp = TextPainter(
      text: TextSpan(
        text: reduceMotion ? visorStaticText : visorMessage,
        style: TextStyle(
          color: const Color(0xFFB8F5E0).withValues(alpha: _alpha),
          fontSize: _chubby ? 24 : 17,
          fontWeight: FontWeight.w700,
          letterSpacing: 1,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    canvas.save();
    canvas.clipPath(visor);
    if (reduceMotion) {
      // Hareket yok: yazı vizöre sığacak kadar küçültülüp ortalanır.
      final k = math.min(1.0, (b.width - 8) / tp.width);
      canvas.translate(b.center.dx, b.center.dy);
      canvas.scale(k);
      tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
    } else {
      // Kayan yazı: sağdan girer, sola doğru akar.
      final x = b.right - t * (b.width + tp.width) * 1.05;
      tp.paint(canvas, Offset(x, b.center.dy - tp.height / 2));
    }
    canvas.restore();
    canvas.restore();
  }

  static final _visorChubby = svgPath(visorChubby);
  static final _visorSlim = svgPath(visorSlim);

  // --- Kamp ------------------------------------------------------------------

  void _sunRays(Canvas canvas) {
    const c = Offset(440, 150); // arka plandaki güneş
    final grow = Curves.easeOutBack.transform(math.min(1, t * 2.5));
    final ray = Paint()
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..color = _paint(0xEF9F27, 0.8).color;
    for (var i = 0; i < 12; i++) {
      final a = i * math.pi / 6 + t * 1.5;
      canvas.drawLine(
        c + Offset(math.cos(a), math.sin(a)) * 56,
        c + Offset(math.cos(a), math.sin(a)) * (56 + 26 * grow),
        ray,
      );
    }
    canvas.drawCircle(c, 50, _paint(0xFAC775, 0.35));
  }

  static const _emberColors = [0xEF9F27, 0xE24B4A, 0xFAC775];

  void _embers(Canvas canvas, [List<int> colors = _emberColors]) {
    for (var i = 0; i < 18; i++) {
      final delay = _r(i, 17) * 0.4;
      final p = ((t - delay) / (1 - delay)).clamp(0.0, 1.0);
      if (p <= 0) continue;
      final x = 160 + _r(i, 18) * 360 + math.sin(p * 9 + i) * 10;
      final y = 500 - p * (260 + _r(i, 19) * 120);
      canvas.drawCircle(
        Offset(x, y),
        2.5 + _r(i, 20) * 2.5,
        _paint(colors[i % colors.length], 1 - p * 0.6),
      );
    }
  }

  void _compassSpin(Canvas canvas) {
    final c = _chubby ? _capPt(340, 118) : const Offset(340, 122);
    final r = _chubby ? 30.0 * chubbyCapScale : 16.0;
    // İğne hızla döner, sonunda kuzeyi gösterip durur.
    final angle = Curves.easeOutCubic.transform(t) * math.pi * 6;
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.drawCircle(
      Offset.zero,
      r * 0.8,
      Paint()..color = const Color(0xFF2C2C2A),
    );
    canvas.rotate(angle);
    canvas.drawPath(
      Path()
        ..moveTo(0, -r * 0.67)
        ..lineTo(r * 0.2, 0)
        ..lineTo(0, r * 0.67)
        ..lineTo(-r * 0.2, 0)
        ..close(),
      Paint()..color = const Color(0xFFE24B4A),
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, 0)
        ..lineTo(r * 0.2, 0)
        ..lineTo(0, r * 0.67)
        ..lineTo(-r * 0.2, 0)
        ..close(),
      Paint()..color = const Color(0xFFFFFFFF),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(CelebrationPainter old) =>
      old.night != night ||
      old.t != t ||
      old.theme != theme ||
      old.shape != shape ||
      old.level != level ||
      old.loop != loop ||
      old.loopCount != loopCount ||
      old.intensity != intensity ||
      old.reduceMotion != reduceMotion;
}
