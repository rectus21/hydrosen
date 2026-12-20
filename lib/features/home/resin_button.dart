import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;

import '../../app/app_look.dart';
import '../thermos/thermos_theme.dart';

/// Reçine düğmenin yoğunluk basamağı: [primary] en doygun ve opak,
/// [secondary] aynı paletten açık ton, [glass] sakin ve saydam cam.
enum ResinTone { primary, secondary, glass }

/// Bir düğmenin çözülmüş renkleri.
@immutable
class ResinColors {
  const ResinColors({
    required this.top,
    required this.bottom,
    required this.shadow,
    required this.text,
  });

  final Color top, bottom, shadow, text;

  /// Metin rengi: düğmenin orta rengine (saydamsa [backdrop] üstünde) karşı
  /// WCAG >= 4.5 sağlayan beyaz ya da aynı tonun çok koyu hali.
  static Color readableOn(Color mid, {Color? backdrop}) {
    final base = backdrop == null ? mid : Color.alphaBlend(mid, backdrop);
    final hsl = HSLColor.fromColor(base);
    final dark = hsl
        .withLightness(0.10)
        .withSaturation((hsl.saturation * 0.8).clamp(0.0, 0.6))
        .toColor();
    const light = Color(0xFFFFFFFF);
    return _contrast(light, base) >= _contrast(dark, base) ? light : dark;
  }

  static double _contrast(Color a, Color b) {
    final la = a.computeLuminance(), lb = b.computeLuminance();
    final hi = la > lb ? la : lb, lo = la > lb ? lb : la;
    return (hi + 0.05) / (lo + 0.05);
  }

  /// Tema paletinden renk türetir. Birincil = baskın karakter/bant rengi
  /// (gri/soluksa su rengi), ikincil = aynı paletten su/cam tonu.
  static ResinColors derive({
    required ResinTone tone,
    required Color band,
    required Color water,
    required Color glass,
    required Color deep,
    required Color backdrop,
  }) {
    var c = _derive(
      tone: tone,
      band: band,
      water: water,
      glass: glass,
      deep: deep,
      backdrop: backdrop,
      nudge: 0,
    );
    for (var i = 1; i <= 12; i++) {
      final fill = Color.lerp(c.top, c.bottom, 0.5)!;
      final grounds = tone == ResinTone.primary
          ? [const Color(0x00000000)]
          : tone == ResinTone.glass
          ? [backdrop, const Color(0xFFFFFFFF), const Color(0xFF000000)]
          : [backdrop];
      final worst = grounds
          .map((g) => _contrast(c.text, Color.alphaBlend(fill, g)))
          .reduce((a, b) => a < b ? a : b);
      if (worst >= 4.5) break;
      // Beyaz yazı için dolguyu koyulaştır, koyu yazı için aç.
      final whiteText = c.text.computeLuminance() > 0.5;
      c = _derive(
        tone: tone,
        band: band,
        water: water,
        glass: glass,
        deep: deep,
        backdrop: backdrop,
        nudge: (whiteText ? -0.03 : 0.03) * i,
      );
    }
    return c;
  }

  static ResinColors _derive({
    required ResinTone tone,
    required Color band,
    required Color water,
    required Color glass,
    required Color deep,
    required Color backdrop,
    required double nudge,
  }) {
    Color clamp(Color c, double lMin, double lMax, double sMin, double sMax) {
      final h = HSLColor.fromColor(c);
      return h
          .withLightness(
            (h.lightness.clamp(lMin, lMax) + nudge).clamp(0.0, 1.0),
          )
          .withSaturation(h.saturation.clamp(sMin, sMax))
          .toColor();
    }

    final bandHsl = HSLColor.fromColor(band);
    final dominant = bandHsl.saturation < 0.18 ? water : band;
    final shadow = clamp(deep, 0.04, 0.2, 0.15, 0.6);
    switch (tone) {
      case ResinTone.primary:
        // Beyaz yazının altında, gradyanın en açık ucunda da 4,5:1.
        final base = clamp(dominant, .38, .43, .72, .92);
        var top = base;
        while (_contrast(Colors.white, top) < 4.5) {
          top = _shift(top, -.025, 0);
        }
        return ResinColors(
          top: top,
          bottom: _shift(top, -.115, .04),
          shadow: shadow,
          text: Colors.white,
        );
      case ResinTone.secondary:
        final seed = dominant == water ? glass : water;
        final base = clamp(seed, 0.84, 0.9, 0.35, 0.75);
        final top = _shift(base, 0.06, 0);
        final bottom = _shift(base, -0.06, 0.03);
        final mid = Color.lerp(top, bottom, 0.5)!;
        return ResinColors(
          top: top,
          bottom: bottom,
          shadow: shadow,
          text: readableOn(mid, backdrop: backdrop),
        );
      case ResinTone.glass:
        final base = clamp(glass, 0.9, 0.94, 0.3, 0.7);
        final top = _shift(base, 0.04, 0).withValues(alpha: 0.96);
        final bottom = _shift(base, -0.05, 0.03).withValues(alpha: 0.96);
        final h = HSLColor.fromColor(base);
        final text = h
            .withLightness(0.14)
            .withSaturation(h.saturation.clamp(0.3, 0.7))
            .toColor();
        return ResinColors(
          top: top,
          bottom: bottom,
          shadow: shadow,
          text: text,
        );
    }
  }

  static Color _shift(Color c, double dl, double ds) {
    final h = HSLColor.fromColor(c);
    return h
        .withLightness((h.lightness + dl).clamp(0.0, 1.0))
        .withSaturation((h.saturation + ds).clamp(0.0, 1.0))
        .toColor();
  }

  /// Bağlamdaki geçerli temadan renkleri çözer.
  static ResinColors of(BuildContext context, ResinTone tone) {
    final theme = Theme.of(context);
    final backdropExt = theme.extension<BackdropColors>();
    final ThermosTheme? t = backdropExt?.scene;
    // Düğmeler opak pastel panelin üstünde durur; metin kontrastı o yüzeye
    // göre seçilir.
    final backdrop = theme.colorScheme.surface;
    final scheme = theme.colorScheme;
    return derive(
      tone: tone,
      band: t?.band ?? scheme.primary,
      water: t?.water ?? scheme.primary,
      glass: t?.glass ?? scheme.primaryContainer,
      // Gölge, panel renginin koyusu: tutarlı, sert olmayan bir ton.
      deep: Color.lerp(scheme.surface, Colors.black, 0.6)!,
      backdrop: backdrop,
    );
  }
}

/// Hızlı kayıt düğmesi. Dokunma, klavye ve ekran okuyucu aynı eylemi çağırır.
class ResinButton extends StatefulWidget {
  const ResinButton({
    super.key,
    required this.tone,
    required this.label,
    required this.width,
    required this.height,
    required this.onPressed,
    required this.builder,
    required this.foreground,
  });

  final ResinTone tone;
  final String label;
  final double width, height;
  final VoidCallback? onPressed;
  final Color foreground;
  final Widget Function(BuildContext, Color) builder;

  @override
  State<ResinButton> createState() => _ResinButtonState();
}

class _ResinButtonState extends State<ResinButton>
    with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 480),
  );
  bool _down = false;

  void _activate() {
    final action = widget.onPressed;
    if (action == null) return;
    if (!MediaQuery.disableAnimationsOf(context)) _pulse.forward(from: 0);
    HapticFeedback.lightImpact();
    action();
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = ResinColors.of(context, widget.tone);
    final primary = widget.tone == ResinTone.primary;
    final enabled = widget.onPressed != null;
    final reduced = MediaQuery.disableAnimationsOf(context);
    final dark = widget.foreground == Colors.white;
    final color = primary ? c.text : widget.foreground;
    final radius = BorderRadius.circular(widget.height / 2);
    final down = enabled && _down;
    return Semantics(
      label: widget.label,
      excludeSemantics: true,
      button: true,
      enabled: enabled,
      onTap: enabled ? _activate : null,
      child: SizedBox(
        width: widget.width,
        height: widget.height,
        child: CustomPaint(
          painter: reduced || !enabled
              ? null
              : _Ripple(
                  _pulse,
                  radius,
                  primary && !dark ? c.bottom : widget.foreground,
                ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              enableFeedback: false,
              onTap: enabled ? _activate : null,
              onHighlightChanged: (v) => setState(() => _down = v),
              borderRadius: radius,
              child: AnimatedScale(
                duration: reduced
                    ? Duration.zero
                    : const Duration(milliseconds: 115),
                scale: down && !reduced ? .945 : 1,
                child: AnimatedOpacity(
                  duration: reduced
                      ? Duration.zero
                      : const Duration(milliseconds: 130),
                  opacity: enabled ? 1 : .45,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: radius,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: primary
                            ? [c.top, c.bottom]
                            : dark
                            ? [
                                c.top.withValues(alpha: .14),
                                c.bottom.withValues(alpha: .08),
                              ]
                            : [
                                Colors.white.withValues(alpha: .84),
                                c.bottom.withValues(alpha: .48),
                              ],
                      ),
                      border: Border.all(
                        color: Colors.white.withValues(
                          alpha: primary
                              ? .94
                              : dark
                              ? .18
                              : .8,
                        ),
                        width: primary ? 2.5 : 1,
                      ),
                      boxShadow: primary
                          ? [
                              BoxShadow(
                                color: c.bottom.withValues(alpha: .29),
                                blurRadius: down ? 5 : 15,
                                offset: const Offset(0, 5),
                              ),
                            ]
                          : null,
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        if (primary)
                          const Positioned.fill(
                            child: CustomPaint(painter: _WaterEdge()),
                          ),
                        widget.builder(context, color),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Düğmenin iç kenarına vuran ışık ve alttaki iki ince su katmanı.
class _WaterEdge extends CustomPainter {
  const _WaterEdge();
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final bounds = (Offset.zero & size).deflate(3);
    canvas.save();
    canvas.clipRRect(RRect.fromRectAndRadius(bounds, Radius.circular(h / 2)));
    for (final flip in [false, true]) {
      final line = Path()
        ..moveTo(0, h * (flip ? .76 : .86))
        ..cubicTo(
          w * .32,
          h * (flip ? 1 : .65),
          w * .68,
          h * (flip ? .63 : .94),
          w,
          h * .73,
        )
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close();
      canvas.drawPath(line, Paint()..color = const Color(0x2454EAFF));
    }
    canvas.restore();
    canvas.drawArc(
      bounds.deflate(1.5),
      3.59,
      1.9,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round
        ..shader = LinearGradient(
          colors: const [
            Color(0x00FFFFFF),
            Color(0xBBFFFFFF),
            Color(0x00FFFFFF),
          ],
        ).createShader(Rect.fromLTWH(0, 0, w, h / 2)),
    );
  }

  @override
  bool shouldRepaint(_WaterEdge oldDelegate) => false;
}

class _Ripple extends CustomPainter {
  _Ripple(this.animation, this.radius, this.color) : super(repaint: animation);
  final Animation<double> animation;
  final BorderRadius radius;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final t = animation.value;
    if (t == 0 || t == 1) return;
    final distance = Curves.easeOutCubic.transform(t) * 8;
    final shape = radius.toRRect(Offset.zero & size).inflate(distance);
    canvas.drawRRect(
      shape,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2 - t
        ..color = color.withValues(alpha: .65 * (1 - t)),
    );
  }

  @override
  bool shouldRepaint(_Ripple old) =>
      old.color != color || old.radius != radius || old.animation != animation;
}
