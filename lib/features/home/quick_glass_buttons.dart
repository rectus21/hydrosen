import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import 'resin_button.dart';

/// Single-row controls leave the scene open behind the bottle.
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

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final dark = foreground == Colors.white;
    Widget side(String key, String label, Widget face, VoidCallback? action) {
      return DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: dark ? const Color(0xf0183049) : const Color(0xfaffffff),
          boxShadow: const [
            BoxShadow(
              blurRadius: 12,
              offset: Offset(0, 3),
              color: Color(0x26102b40),
            ),
          ],
        ),
        child: ResinButton(
          key: ValueKey(key),
          label: label,
          foreground: foreground,
          tone: ResinTone.glass,
          width: 52,
          height: 52,
          onPressed: action,
          builder: (_, color) => face,
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, box) {
        final width = math.min(184.0, math.max(48.0, box.maxWidth - 128));
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              side(
                'quick-remove-1',
                '${l.quickRemove1}, $glassMl ml',
                Icon(Icons.remove_rounded, color: foreground),
                onRemove,
              ),
              const SizedBox(width: 12),
              ResinButton(
                key: const ValueKey('quick-add-1'),
                label: '${l.quickAdd1}, $glassMl ml',
                foreground: foreground,
                tone: ResinTone.primary,
                width: width,
                height: 58,
                onPressed: () => onAdd(1),
                builder: (context, color) => Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: DefaultTextStyle(
                      style: Theme.of(context).textTheme.titleLarge!.copyWith(
                        color: color,
                        fontWeight: FontWeight.w900,
                        fontSize: 20,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.water_drop_rounded,
                            color: color,
                            size: 22,
                          ),
                          const SizedBox(width: 5),
                          Text(l.quickDrink),
                          const Text(' · '),
                          Text('$glassMl ml'),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              side(
                'quick-add-2',
                '${l.quickAdd2}, ${glassMl * 2} ml',
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '+2',
                    style: TextStyle(
                      color: foreground,
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                () => onAdd(2),
              ),
            ],
          ),
        );
      },
    );
  }
}
