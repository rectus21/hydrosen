import 'package:flutter/material.dart';

import '../thermos/illustrated_artwork.dart';
import '../../l10n/l10n.dart';
import '../thermos/thermos_theme.dart';

/// Karakterin küçük yuvarlak resmi (kapak). Resim bulunamazsa adın baş harfi.
class CharacterAvatar extends StatelessWidget {
  const CharacterAvatar({super.key, required this.theme, this.size = 44});

  final ThermosTheme theme;
  final double size;

  @override
  Widget build(BuildContext context) {
    // Uygulama açılışında çözülmüş kapak varsa onu kullan (anında görünür).
    final preloaded = IllustratedArtwork.byId[theme.id]?.normal;
    final name = context.l10n.themeName(theme.id, fallback: theme.name);
    final initial = name.isEmpty ? '?' : name[0].toUpperCase();
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.08),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.92),
        border: Border.all(color: theme.edge.withValues(alpha: 0.7), width: 2),
      ),
      child: ClipOval(
        child: preloaded != null
            ? RawImage(
                image: preloaded,
                // Uzun boyunlu zürafada yalnız baş görünsün (üstten kırp).
                fit: theme.id == 'zurafa' ? BoxFit.cover : BoxFit.contain,
                alignment: Alignment.topCenter,
                filterQuality: FilterQuality.medium,
              )
            : Image.asset(
                'assets/caps/${theme.id}_normal.png',
                // Uzun boyunlu zürafada yalnız baş görünsün (üstten kırp).
                fit: theme.id == 'zurafa' ? BoxFit.cover : BoxFit.contain,
                alignment: Alignment.topCenter,
                filterQuality: FilterQuality.medium,
                excludeFromSemantics: true,
                errorBuilder: (_, _, _) => Center(
                  child: Text(
                    initial,
                    style: TextStyle(
                      color: theme.label,
                      fontWeight: FontWeight.w800,
                      fontSize: size * 0.45,
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}
