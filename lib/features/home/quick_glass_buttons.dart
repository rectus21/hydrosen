import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import 'resin_button.dart';

/// Bardak sırasının altında hızlı düğmeler: ortada büyük "İç" (+1 bardak),
/// solunda "−1 bardak", sağında "+2 bardak". [onRemove] null ise (bugün hiç
/// su yok) çıkarma düğmesi pasiftir.
///
/// Düğmeler sabit piksel değil, yazı boyutuna ve ekran genişliğine göre
/// esner: büyük sistem yazısında yükseklik artar, genişlik satıra sığacak
/// kadar kısılır, içerik [FittedBox] ile küçülür; hiçbir durumda taşmaz ve
/// dokunma hedefi 48 px'in altına inmez.
class QuickGlassButtons extends StatelessWidget {
  const QuickGlassButtons({
    super.key,
    required this.glassMl,
    required this.foreground,
    required this.onAdd,
    required this.onRemove,
  });

  final int glassMl;
  final Color foreground;
  final void Function(int glasses) onAdd;
  final VoidCallback? onRemove;

  /// Temel ölçüler (yazı ölçeği 1): yan düğme 102 x 76, "İç" dairesi 96.
  static const _sideW = 102.0, _sideH = 76.0, _drinkD = 96.0, _gap = 12.0;
  static const _minTouch = 48.0;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final scale = MediaQuery.textScalerOf(context)
        .scale(1)
        .clamp(1.0, 1.3)
        .toDouble();
    return LayoutBuilder(
      builder: (context, box) {
        // Satıra sığması için üst sınır: (genişlik - boşluklar) / taban toplam.
        final fit = box.hasBoundedWidth
            ? (box.maxWidth - 2 * _gap) / (2 * _sideW + _drinkD)
            : scale;
        final u = math.min(scale, fit);
        final sideW = math.max(_minTouch, _sideW * u);
        final sideH = math.max(_minTouch, _sideH * u);
        final drinkD = math.max(_minTouch, _drinkD * u);
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _SideButton(
              foreground: foreground,
              key: const ValueKey('quick-remove-1'),
              title: l.quickRemove1,
              sub: '$glassMl ml',
              icons: const [Icons.remove_rounded, Icons.water_drop_rounded],
              outlined: true,
              width: sideW,
              height: sideH,
              onPressed: onRemove,
            ),
            const SizedBox(width: _gap),
            _DrinkButton(
              foreground: foreground,
              key: const ValueKey('quick-add-1'),
              sub: '$glassMl ml',
              size: drinkD,
              onPressed: () => onAdd(1),
            ),
            const SizedBox(width: _gap),
            _SideButton(
              foreground: foreground,
              key: const ValueKey('quick-add-2'),
              title: l.quickAdd2,
              sub: '${glassMl * 2} ml',
              icons: const [
                Icons.add_rounded,
                Icons.water_drop_rounded,
                Icons.water_drop_rounded,
              ],
              width: sideW,
              height: sideH,
              onPressed: () => onAdd(2),
            ),
          ],
        );
      },
    );
  }
}

/// Düğme simgesi: damla ve artı/eksi. Okuma bilmeyen çocuk için; ekran okuyucu
/// düğmenin kendi etiketini okur, simge dışarıda bırakılır.
class _GlyphRow extends StatelessWidget {
  const _GlyphRow({required this.icons, required this.color});

  final List<IconData> icons;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [for (final i in icons) Icon(i, size: 18, color: color)],
  );
}

/// Küçük yan düğme: reçine; "outlined" olan sakin cam, diğeri ikincil ton.
class _SideButton extends StatelessWidget {
  const _SideButton({
    super.key,
    required this.title,
    required this.sub,
    required this.foreground,
    required this.icons,
    required this.width,
    required this.height,
    required this.onPressed,
    this.outlined = false,
  });

  final String title, sub;
  final Color foreground;
  final List<IconData> icons;
  final double width, height;
  final VoidCallback? onPressed;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return ResinButton(
      label: '$title, $sub',
      foreground: foreground,
      tone: outlined ? ResinTone.glass : ResinTone.secondary,
      width: width,
      height: height,

      onPressed: onPressed,
      builder: (context, color) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _GlyphRow(icons: icons, color: color),
              const SizedBox(height: 3),
              Text(
                title,
                maxLines: 1,
                style: text.labelLarge?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                  height: 1.15,
                ),
              ),
              Text(
                sub,
                maxLines: 1,
                style: text.labelSmall?.copyWith(
                  color: color.withValues(alpha: .82),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  height: 1.25,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Büyük yuvarlak "İç" düğmesi: en doygun reçine, basınca küçülür.
class _DrinkButton extends StatelessWidget {
  const _DrinkButton({
    super.key,
    required this.sub,
    required this.foreground,
    required this.size,
    required this.onPressed,
  });

  final String sub;
  final Color foreground;
  final double size;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return ResinButton(
      label: '${context.l10n.quickAdd1}, $sub',
      foreground: foreground,
      tone: ResinTone.primary,
      width: size,
      height: size,
      onPressed: onPressed,
      builder: (context, on) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.water_drop_rounded, size: 22, color: on),
                  const SizedBox(width: 4),
                  Text(
                    context.l10n.quickDrink,
                    maxLines: 1,
                    style: text.headlineSmall?.copyWith(
                      color: on,
                      fontWeight: FontWeight.w900,
                      height: 1.1,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Text(
                sub,
                maxLines: 1,
                style: text.labelSmall?.copyWith(
                  color: on,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  height: 1.1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
