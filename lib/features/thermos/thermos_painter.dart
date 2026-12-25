import '../../domain/accessory.dart';
import 'accessory_art.dart';
import '../../app/app_look.dart';
import '../../l10n/l10n.dart';

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';

import 'art.dart';
import 'condensation.dart';
import 'character_reaction.dart';
import 'character_idle.dart';
import 'hydration_mood.dart';
import 'celebrations/scene_motifs.dart';
import 'celebrations/celebration_context.dart';
import 'celebrations/fx_sprites.dart';
import 'celebrations/panda_moment.dart';
import 'celebrations/goal_finale.dart';
import 'svg_path.dart';
import 'thermos_theme.dart';
import 'wolf_artwork.dart';
import 'illustrated_artwork.dart';

part 'bottle_finish.dart';
part 'panda_glass.dart';
part 'glass_patterns.dart';
part 'signature_glass.dart';
part 'king.dart';

/// Taslaklardaki koordinat sistemi: 680x520 tuvalin arka plan kartı.
const designRect = Rect.fromLTWH(120, 8, 440, 504);

class _Geometry {
  const _Geometry({
    required this.body,
    required this.top,
    required this.bottom,
    required this.markRight,
    required this.labelX,
    required this.neck,
    required this.base,
    required this.shadowRx,
    required this.halfWidth,
  });

  final String body;
  final double top, bottom, markRight, labelX, shadowRx;

  /// Gövdenin yarı genişliği (merkez x = 340); dalga biçimi buna göre ölçeklenir.
  final double halfWidth;
  final Rect neck, base;

  static const chubby = _Geometry(
    body: 'M312 200 Q278 206 274 252 L274 428 Q274 476 316 478 L364 478 Q406 476 406 428 L406 252 Q402 206 368 200 Z',
    top: 222,
    bottom: 450,
    markRight: 386,
    labelX: 416,
    neck: Rect.fromLTRB(306, 182, 374, 204),
    base: Rect.fromLTRB(274, 452, 406, 478),
    shadowRx: 72,
    halfWidth: 66,
  );

  static const slim = _Geometry(
    body: 'M296 178 Q290 178 290 190 L290 456 Q290 482 316 482 L364 482 Q390 482 390 456 L390 190 Q390 178 384 178 Z',
    top: 196,
    bottom: 456,
    markRight: 370,
    labelX: 400,
    neck: Rect.fromLTRB(290, 160, 390, 182),
    base: Rect.fromLTRB(290, 458, 390, 482),
    shadowRx: 66,
    halfWidth: 50,
  );
}

/// Tombul kapakların boyun genişliğine göre ölçeği.
const chubbyCapScale = 0.72;

/// Termosu, suyu, litre çizgilerini ve kapağı çizer.
class ThermosPainter extends CustomPainter {
  ThermosPainter({
    required this.shape,
    required this.theme,
    this.accessory,
    required this.level,
    required this.goalMl,
    required this.time,
    required this.slosh,
    this.tilt = 0,
    this.reaction = CharacterReaction.still,
    this.moment,
    this.pourAge,
    this.addedMl = 0,
    this.pourStrength = 1,
    this.pandaTime,
    this.mood,
    this.night = false,
    this.goalPhase,
    this.wave = 0,
    this.happy = false,
    this.headLift = 1,
    this.labelStyle,
    this.decimalSeparator = ',',
    this.sceneLuma,
    this.capPose = CapPose.identity,
    this.lemonade = 0,
    this.umbrellaOn = true,
    this.umbrellaSway = 0,
    this.idleWave = false,
    this.blink = false,
  });

  /// Canlı bekleme hareketi (tüm temalar): yüzeyde iki katmanlı yumuşak dalga.
  final bool idleWave;

  /// Göz kırpma karesi (normal kapakta): kapalı gözlü kapak. Görseli olmayan
  /// temalarda ([BlinkArtwork.imageFor] null) etkisizdir.
  final bool blink;

  final ThermosShape shape;
  final ThermosTheme theme;
  final Accessory? accessory;

  /// 0..1 arası doluluk.
  final double level;
  final int goalMl;

  /// Saniye cinsinden dalga zamanı.
  final double time;

  /// Yalnız su eklenince çalışan kısa kabarcık ve sıçrama efekti.
  static const pourDuration = 1.8;
  final CharacterReaction reaction;
  final IdleMoment? moment;
  final int addedMl;
  final double? pourAge;
  final double pourStrength;

  /// Yüzeydeki küçük dalgacıkların ek şiddeti (0 = sakin); çalkalanırken artar.
  final double slosh;

  /// Yüzey eğimi (radyan, pozitif: sağ taraf yüksek); bkz. SloshModel.
  final double tilt;

  /// Ortası inip kalkan duran dalganın genliği (tasarım birimi).
  final double? pandaTime;
  final HydrationMood? mood;
  final bool night;
  final double? goalPhase;
  final double wave;

  /// Hedefe ulaşıldı mı (kapak ifadesi; kutlama adımında kullanılacak).
  final bool happy;

  /// Illustrated wolf face pitch, independent of the stationary cap band.
  final double headLift;

  /// Ölçek yazılarının taban stili (temanın yazı tipi); renk ve boyut
  /// termos temasından gelir.
  final TextStyle? labelStyle;

  /// Ölçek yazısındaki ondalık ayracı ("1,5 L" / "1.5 L").
  final String decimalSeparator;

  /// Sahnenin orta bandının parlaklığı (0..1); ölçek yazısı/çizgi rengi için.
  /// Null ise temanın kendi renkleri kullanılır.
  final double? sceneLuma;

  /// Kutlama sırasında imza animasyonunun kapağa uyguladığı hareket.
  final CapPose capPose;

  /// Limon: suyun limonataya dönüşme ilerlemesi (0..1, alttan yukarı).
  final double lemonade;

  /// Limon: kapaktaki duran şemsiye çizilsin mi (kutlamada hareketli çizilir).
  final bool umbrellaOn;

  /// Limon: şemsiyenin sallanma açısı (radyan).
  final double umbrellaSway;

  static final _paths = <String, Path>{};
  static Path _p(String d) => _paths.putIfAbsent(d, () => svgPath(d));

  _Geometry get _g =>
      shape == ThermosShape.chubby ? _Geometry.chubby : _Geometry.slim;

  @override
  void paint(Canvas canvas, Size size) {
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

    // Arka plan burada çizilmez: sahne tüm ekranı kaplar (ThemeScene).

    final geo = _g;
    final body = _p(geo.body);
    final fill = Paint()..style = PaintingStyle.fill;

    if (goalPhase case final phase?) {
      drawGoalLight(canvas, theme, night, phase);
    }
    _contact(canvas, geo);
    if (pandaTime != null) {
      canvas.translate(0, -PandaMoment.lift(pandaTime!));
    }
    canvas.drawPath(body, fill..color = theme.glass.withValues(alpha: .22));
    canvas.save();
    canvas.clipPath(body);
    if (level > 0) _water(canvas, geo);
    if (theme.id == 'panda') _bambooGlass(canvas, geo);
    if (_inlays[theme.id] case final inlay?) _signature(canvas, geo, inlay);
    _glass(canvas, geo, body);
    final wild = const {
      'bengal',
      'korates',
      'kutupkurdu',
      'kuzeykartali',
      'demirboga',
    }.contains(theme.id);
    if (wild) _wildEtching(canvas, geo, theme);
    if (theme.id == 'altinkral') _savanna(canvas, geo, time);
    canvas.restore();

    canvas.drawPath(
      body,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.65
        ..color = theme.edge.withValues(alpha: .84),
    );

    if (wild) {
      _wildBand(canvas, geo.base, theme);
      _wildBand(
        canvas,
        Rect.fromCenter(
          center: Offset(340, geo.neck.bottom - 9),
          width: 98,
          height: 22,
        ),
        theme,
      );
    } else if (theme.id == 'altinkral') {
      _regalMetal(canvas, geo.base);
      _regalMetal(
        canvas,
        Rect.fromCenter(
          center: Offset(340, geo.neck.bottom - 9),
          width: 98,
          height: 22,
        ),
      );
    } else {
      _bands(canvas, geo);
    }
    if (wildThemeIds.contains(theme.id)) {
      _wildShimmer(canvas, geo, theme, _shineX, _bloom);
    }
    _marks(canvas, geo);
    if (addedMl > 0 && pourAge != null) _amount(canvas, geo, pourAge!);
    final cap = shape == ThermosShape.chubby ? theme.capChubby : theme.capSlim;
    final companion = theme.id != 'panda' && mood != null;
    final idle = reaction.sip == null && reaction.tap == null && !happy;
    final joyful =
        companion &&
        idle &&
        (mood == HydrationMood.cheerful || mood == HydrationMood.excited);
    final grinning =
        happy || reaction.smiling || joyful || moment?.smile == true;
    final posed = !capPose.isIdentity;
    if (posed) {
      final pivotY = shape == ThermosShape.chubby ? 208.0 : 178.0;
      canvas.save();
      canvas.translate(340 + capPose.dx, pivotY + capPose.dy);
      canvas.rotate(capPose.rotation);
      canvas.scale(capPose.scale);
      canvas.translate(-340, -pivotY);
    }
    final artwork = theme.id == 'kurt' ? WolfArtwork.current : null;
    if (artwork != null) {
      canvas.save();
      if (shape == ThermosShape.chubby) {
        canvas.translate(340, 208);
        canvas.scale(chubbyCapScale);
        canvas.translate(-340, -208);
      }
      final rect = WolfArtwork.capRect(shape);
      void draw(ui.Image image, double opacity, {bool add = false}) {
        canvas.drawImageRect(
          image,
          Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
          rect,
          Paint()
            ..filterQuality = FilterQuality.medium
            ..color = Color.fromRGBO(255, 255, 255, opacity)
            ..blendMode = add ? BlendMode.plus : BlendMode.srcOver,
        );
      }

      canvas.saveLayer(rect, Paint());
      final lift = blink
          ? 0.0
          : reaction.tap != null
          ? math.sin(math.pi * reaction.tap!)
          : happy
          ? headLift.clamp(0.0, 1.0)
          : joyful
          ? (mood == HydrationMood.excited ? 1.0 : 0.0)
          : math.sin(math.pi * (reaction.sip ?? 0));
      final head0 =
          (blink ? BlinkArtwork.imageFor(theme.id) : null) ?? artwork.normal;
      draw(head0, 1 - lift);
      if (lift > 0) draw(artwork.howl, lift, add: true);
      canvas.restore();
      moment?.paint(canvas, rect, theme.id);
      canvas.restore();
    } else if (IllustratedArtwork.byId[theme.id] case final illustrated?) {
      canvas.save();
      if (shape == ThermosShape.chubby) {
        canvas.translate(340, 208);
        canvas.scale(chubbyCapScale);
        canvas.translate(-340, -208);
      }
      final smile = (wild || theme.id == 'altinkral')
          ? happy
          : !blink && grinning;
      final image = smile
          ? illustrated.happy
          : (blink ? BlinkArtwork.imageFor(theme.id) : null) ??
                illustrated.normal;
      final rect = IllustratedArtwork.capDestinationRect(
        shape,
        id: theme.id,
        happy: smile,
        image: image,
      );
      final src = IllustratedArtwork.capSourceRect(
        theme.id,
        image,
        happy: smile,
      );
      if (moment?.action == IdleAction.listen) {
        moment!.drawListening(canvas, theme.id, image, src, rect);
      } else {
        canvas.drawImageRect(
          image,
          src,
          rect,
          Paint()..filterQuality = FilterQuality.medium,
        );
      }
      moment?.paint(canvas, rect, theme.id);
      if (theme.id == 'panda' && idle) {
        mood?.draw(canvas, rect, blink, idleWave ? time : 0);
      }
      if (theme.id == 'limon' && umbrellaOn) _limonUmbrella(canvas, rect);
      canvas.restore();
    } else if (shape == ThermosShape.chubby) {
      // Kapaklar geniş boyun için çizildi; ince termos boynuna uyması için
      // alt-orta noktası (340, 208) etrafında küçültülür.
      canvas.save();
      canvas.translate(340, 208);
      canvas.scale(chubbyCapScale);
      canvas.translate(-340, -208);
      cap(Art(canvas), grinning);
      canvas.restore();
    } else {
      cap(Art(canvas), grinning);
    }
    if (posed) canvas.restore();
    final pivot = shape == ThermosShape.chubby ? 208.0 : 178.0;
    if (accessory case final item?) {
      canvas.save();
      canvas.translate(304, pivot - 23);
      AccessoryArt(item).paint(canvas, const Size(72, 43.2));
      canvas.restore();
    }
    if (theme.id != 'panda' &&
        reaction.tap != null &&
        reaction.touch == TouchStyle.tap) {
      SceneMotifs(canvas, theme, reaction.tap!, night).companion(
        mood: mood ?? HydrationMood.curious,
        pivot: pivot,
        time: time,
        style: night ? SipStyle.bounce : SipStyle.twirl,
      );
    } else if (companion &&
        reaction.tap == null &&
        (idle || reaction.sip != null)) {
      SceneMotifs(canvas, theme, reaction.sip ?? .65, night).companion(
        mood: mood!,
        pivot: pivot,
        time: idleWave ? time : 0,
        style: reaction.sip == null ? null : reaction.sipStyle,
      );
    } else {
      reaction.paint(canvas, pivot);
    }
    canvas.restore();
  }

  /// İki katmanlı, çok yavaş sinüs dalgası (periyotlar ~3,4 sn ve ~4,3 sn).
  static double _idleWaveY(double x, double t) =>
      2.0 * math.sin(x / 24 - t * 2 * math.pi / 3.4) +
      1.4 * math.sin(x / 14 + t * 2 * math.pi / 4.3 + 1.3);

  /// Limon kapağının sağ üstüne takılı kokteyl şemsiyesi (cap görseli
  /// koordinatlarında: sap ucu ~ (0.68, 0.2), 20 derece sağa yatık).
  void _limonUmbrella(Canvas canvas, ui.Rect cap) {
    final img = FxSprites.get('limon_umbrella_side');
    if (img == null) return;
    final uw = cap.width * 0.42;
    final uh = uw * img.height / img.width;
    canvas.save();
    canvas.translate(cap.left + cap.width * 0.66, cap.top + cap.height * 0.24);
    canvas.rotate(0.5 + umbrellaSway);
    canvas.drawImageRect(
      img,
      Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()),
      Rect.fromLTWH(-uw / 2, -uh * 0.97, uw, uh),
      Paint()..filterQuality = FilterQuality.medium,
    );
    canvas.restore();
  }

  void _bands(Canvas canvas, _Geometry geo) {
    final band = Paint()..color = theme.band;
    final light = Paint()..color = theme.bandLight;
    final n = geo.neck;
    final illustrated =
        IllustratedArtwork.byId.containsKey(theme.id) ||
        (theme.id == 'kurt' && WolfArtwork.current != null);
    canvas.save();
    if (illustrated) {
      // A shallow, rounded socket hides the squared-off corners beside
      // narrow jaws. Keep the lower band and the shoulder intact.
      final top = n.bottom - 11;
      canvas.clipPath(
        Path()
          ..moveTo(n.left, n.bottom)
          ..quadraticBezierTo(n.left, top, n.left + 12, top)
          ..lineTo(n.right - 12, top)
          ..quadraticBezierTo(n.right, top, n.right, n.bottom)
          ..close()
          ..addRect(geo.base.inflate(1)),
      );
    }
    canvas.drawRect(n, band);
    for (var x = n.left + 8; x < n.right - 6; x += 14) {
      canvas.drawRect(Rect.fromLTWH(x, n.top + 3, 4, n.height - 6), light);
    }
    final b = geo.base;
    final base = _p(
      'M${b.left} ${b.top} H${b.right} V${b.bottom - 24} Q${b.right} ${b.bottom} ${b.right - 26} ${b.bottom} '
      'H${b.left + 26} Q${b.left} ${b.bottom} ${b.left} ${b.bottom - 24} Z',
    );
    final dark = Color.lerp(theme.band, const Color(0xFF00152C), .53)!;
    final metal = Paint()
      ..shader = ui.Gradient.linear(
        b.centerLeft,
        b.centerRight,
        [
          dark,
          theme.band,
          Color.lerp(theme.band, theme.bandLight, .64)!,
          theme.band,
          dark,
          theme.band,
          dark,
        ],
        [0, .08, .19, .40, .81, .946, 1],
      );
    canvas.drawPath(base, metal);
    canvas.drawRect(Rect.fromLTWH(b.left, b.top, b.width, 4), light);
    canvas.drawRect(
      Rect.fromLTWH(b.left, b.top, b.width, 1.3),
      Paint()..color = const Color(0xAFFFFFFF),
    );
    canvas.drawPath(
      base,
      Paint()
        ..shader = ui.Gradient.linear(
          b.topCenter,
          b.bottomCenter,
          const [Color(0x0AFFFFFF), Color(0x00FFFFFF), Color(0x55001220)],
          [0, .55, 1],
        ),
    );
    if (theme.id == 'panda') _jadeBands(canvas, geo, base);
    if (_inlays[theme.id] case final inlay?) {
      _signatureBands(canvas, geo, base, inlay);
    }
    canvas.restore();
    if (!illustrated && shape == ThermosShape.slim) {
      canvas.drawPath(
        _p('M300 92 Q300 40 340 40 Q380 40 380 92'),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 10
          ..strokeCap = StrokeCap.round
          ..color = theme.band,
      );
      canvas.drawPath(
        _p('M304 90 Q304 48 340 48'),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round
          ..color = theme.bandLight,
      );
    }
  }

  /// Cetvel yazısının renkleri: koyu sahnede beyaz yazı + koyu, açık sahnede
  /// koyu yazı + açık yarı saydam hale. Hale, yazının arkasındaki sıvı ya da
  /// sahne (örn. karaejderha'nın turuncu lavı) ne olursa olsun yazıyı en az
  /// [rulerMinContrast] (büyük yazı için 3:1) kontrasta çıkarır.
  static ({Color text, Color halo}) rulerColors(
    ThermosTheme theme,
    double? sceneLuma,
  ) {
    final dark = sceneLuma != null && sceneLuma < 0.45;
    if (dark) {
      return (
        text: const Color(0xFFFFFFFF),
        halo: const Color(0xFF000000).withValues(alpha: rulerHaloAlpha),
      );
    }
    final halo = const Color(0xFFFFFFFF).withValues(alpha: rulerHaloAlpha);
    // En kötü zeminler: siyahın ve beyazın üstüne binen hale.
    final text = AppLook.pushContrast(
      theme.label,
      [
        Color.alphaBlend(halo, const Color(0xFF000000)),
        Color.alphaBlend(halo, const Color(0xFFFFFFFF)),
      ],
      const Color(0xFF000000),
      rulerMinContrast + 0.2,
    );
    return (text: text, halo: halo);
  }

  /// Cetvel yazısı arkasındaki halenin opaklığı.
  static const rulerHaloAlpha = 0.5;

  /// Cetvel yazısı için en düşük kontrast (büyük/kalın yazı eşiği).
  static const rulerMinContrast = 3.0;

  void _marks(Canvas canvas, _Geometry geo) {
    final dark = sceneLuma != null && sceneLuma! < 0.45;
    final markColor = dark ? const Color(0xF2FFFFFF) : theme.mark;
    final colors = rulerColors(theme, sceneLuma);
    final labelColor = colors.text;
    final shadowColor = dark
        ? const Color(0xCC000000)
        : const Color(0x99FFFFFF);
    final line = Paint()..color = markColor;
    final lineShadow = Paint()..color = shadowColor;
    final halo = Paint()..color = colors.halo;
    for (var ml = 250; ml <= goalMl; ml += 250) {
      final y = geo.bottom - (ml / goalMl) * (geo.bottom - geo.top);
      final big = ml % 500 == 0;
      // Leave a clear column for the percentage on both bottle shapes.
      final length = shape == ThermosShape.chubby
          ? (big ? 19.0 : 10.0)
          : (big ? 13.0 : 7.0);
      canvas.drawLine(
        Offset(geo.markRight - length, y + 1),
        Offset(geo.markRight, y + 1),
        lineShadow..strokeWidth = big ? 2 : 1.2,
      );
      canvas.drawLine(
        Offset(geo.markRight - length, y),
        Offset(geo.markRight, y),
        line..strokeWidth = big ? 2 : 1.2,
      );
      if (big) {
        final tp = TextPainter(
          text: TextSpan(
            text: ActiveL10n.current.literUnit(_liters(ml, decimalSeparator)),
            style: (labelStyle ?? const TextStyle()).copyWith(
              color: labelColor,
              fontSize: 12,
              fontWeight: dark ? FontWeight.w600 : FontWeight.w500,
              shadows: [Shadow(color: shadowColor, blurRadius: 4)],
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        final at = Offset(geo.labelX, y - tp.height / 2);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(at.dx - 4, at.dy - 1, tp.width + 8, tp.height + 2),
            const Radius.circular(7),
          ),
          halo,
        );
        tp.paint(canvas, at);
      }
    }
  }

  static String _liters(int ml, String separator) {
    final l = ml / 1000;
    final s = l == l.roundToDouble() ? l.toStringAsFixed(0) : l.toString();
    return s.replaceAll('.', separator);
  }

  @override
  bool shouldRepaint(ThermosPainter old) =>
      old.accessory != accessory ||
      old.decimalSeparator != decimalSeparator ||
      old.level != level ||
      old.time != time ||
      old.reaction != reaction ||
      old.moment != moment ||
      old.addedMl != addedMl ||
      old.pourAge != pourAge ||
      old.pourStrength != pourStrength ||
      old.slosh != slosh ||
      old.tilt != tilt ||
      old.pandaTime != pandaTime ||
      old.mood != mood ||
      old.night != night ||
      old.goalPhase != goalPhase ||
      old.wave != wave ||
      old.shape != shape ||
      old.theme != theme ||
      old.happy != happy ||
      old.headLift != headLift ||
      old.capPose != capPose ||
      old.lemonade != lemonade ||
      old.umbrellaOn != umbrellaOn ||
      old.umbrellaSway != umbrellaSway ||
      old.idleWave != idleWave ||
      old.blink != blink ||
      old.goalMl != goalMl ||
      old.sceneLuma != sceneLuma ||
      old.labelStyle != labelStyle;
}
