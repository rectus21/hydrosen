import 'package:flutter/material.dart';

/// NumberFlow yaklaşımından esinlenen akıcı tamsayı sayacı.
///
/// Tek bir [Text] düğümü döndürür ve [FontFeature.tabularFigures] kullanır;
/// böylece metin kayması olmaz ve widget testlerindeki metin aramaları
/// (`find.text('0 / 2000 ml')` vb.) korunur.
class AnimatedIntText extends StatelessWidget {
  const AnimatedIntText({
    super.key,
    required this.value,
    required this.format,
    this.style,
    this.textAlign,
    this.duration = const Duration(milliseconds: 260),
    this.curve = Curves.easeOutCubic,
  });

  final int value;
  final String Function(int value) format;
  final TextStyle? style;
  final TextAlign? textAlign;
  final Duration duration;
  final Curve curve;

  @override
  Widget build(BuildContext context) {
    final disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final effectiveDuration = disableAnimations ? Duration.zero : duration;
    final tabularStyle = (style ?? const TextStyle()).copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: value.toDouble()),
      duration: effectiveDuration,
      curve: curve,
      builder: (context, animated, _) => Text(
        format(animated.round()),
        textAlign: textAlign,
        style: tabularStyle,
      ),
    );
  }
}
