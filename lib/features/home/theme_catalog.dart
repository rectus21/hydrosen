import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback, rootBundle;

import '../settings/settings_controller.dart';
import 'theme_spotlight.dart';
import '../../app/hydro_toast.dart';
import '../../domain/theme_categories.dart';
import '../../l10n/l10n.dart';
import '../thermos/thermos_theme.dart';

export '../../domain/theme_categories.dart';

/// Kapak görseli ve opak sınırları (yalnız görünür kısım; avatarda ortalanır).
class _CapImage {
  const _CapImage(this.image, this.bounds);
  final ui.Image image;
  final Rect bounds;
}

final _capCache = <String, Future<_CapImage?>>{};

/// Yüklenemeyen kapak (null) önbellekte kalmaz; bir sonraki istekte yeniden denenir.
Future<_CapImage?> _loadCap(String id) {
  final f = _capCache.putIfAbsent(id, () => _loadCapUncached(id));
  f.then((v) {
    if (v == null) _capCache.remove(id);
  });
  return f;
}

Future<_CapImage?> _loadCapUncached(String id) async {
  try {
    final data = await rootBundle.load('assets/caps/${id}_normal.png');
    final codec = await ui.instantiateImageCodec(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      targetWidth: 192,
    );
    final ui.Image img;
    try {
      img = (await codec.getNextFrame()).image;
    } finally {
      codec.dispose();
    }
    final bytes = await img.toByteData(format: ui.ImageByteFormat.rawRgba);
    if (bytes == null) return _CapImage(img, Offset.zero & _sizeOf(img));
    var minX = img.width, minY = img.height, maxX = -1, maxY = -1;
    // These two PNGs have a translucent rim outside the character.
    final inset = id == 'kopek' || id == 'astronot' ? 3 : 0;
    for (var y = inset; y < img.height - inset; y++) {
      for (var x = inset; x < img.width - inset; x++) {
        if (bytes.getUint8((y * img.width + x) * 4 + 3) > 24) {
          if (x < minX) minX = x;
          if (x > maxX) maxX = x;
          if (y < minY) minY = y;
          if (y > maxY) maxY = y;
        }
      }
    }
    if (maxX < 0) return _CapImage(img, Offset.zero & _sizeOf(img));
    // Uzun boyunlu zürafada küçük resimde yalnız baş (genişlik kadar yükseklik).
    if (id == 'zurafa') {
      maxY = math.min(maxY, minY + ((maxX - minX) * 1.05).round());
    }
    return _CapImage(
      img,
      Rect.fromLTRB(minX.toDouble(), minY.toDouble(), maxX + 1.0, maxY + 1.0),
    );
  } catch (_) {
    return null;
  }
}

Size _sizeOf(ui.Image i) => Size(i.width.toDouble(), i.height.toDouble());

class _CapPainter extends CustomPainter {
  _CapPainter(this.cap);
  final _CapImage cap;

  @override
  void paint(Canvas canvas, Size size) {
    final box = size.shortestSide * 0.84;
    final b = cap.bounds;
    final s = math.min(box / b.width, box / b.height);
    final dst = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: b.width * s,
      height: b.height * s,
    );
    // Açık renkli kapaklar açık sahnede okunsun diye hafif gölge.
    canvas.drawImageRect(
      cap.image,
      b,
      dst.shift(const Offset(0, 2.5)),
      Paint()
        ..filterQuality = FilterQuality.medium
        ..colorFilter = const ColorFilter.mode(
          Color(0x66000000),
          BlendMode.srcIn,
        )
        ..imageFilter = ui.ImageFilter.blur(sigmaX: 2.5, sigmaY: 2.5),
    );
    canvas.drawImageRect(
      cap.image,
      b,
      dst,
      Paint()..filterQuality = FilterQuality.medium,
    );
  }

  @override
  bool shouldRepaint(_CapPainter old) => old.cap != cap;
}

/// Temanın kapağı (kapak resmi ya da baş harf). Avatarda kullanılır;
/// anlamsal içeriği yoktur (süs).
class ThemeCap extends StatelessWidget {
  const ThemeCap({super.key, required this.theme, this.initialSize = 56});

  final ThermosTheme theme;
  final double initialSize;

  @override
  Widget build(BuildContext context) {
    final name = context.l10n.themeName(theme.id, fallback: theme.name);
    final initial = name.isEmpty ? '?' : name.substring(0, 1).toUpperCase();
    return ExcludeSemantics(
      child: FutureBuilder<_CapImage?>(
        future: _loadCap(theme.id),
        builder: (context, snap) {
          final cap = snap.data;
          if (cap == null) {
            return Center(
              child: Text(
                initial,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: initialSize,
                  fontWeight: FontWeight.w900,
                  shadows: const [
                    Shadow(
                      color: Color(0xAA000000),
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
              ),
            );
          }
          return CustomPaint(painter: _CapPainter(cap));
        },
      ),
    );
  }
}

/// Favoriler filtresindeki kalp.
const Color kFavoriteHeart = Color(0xFFD32F2F);

/// Yalnız avatar: kapak ve seçiliyse mavi halka. Dokununca tema hemen
/// uygulanır (küçük "pop" animasyonu); uzun basınca ya da sağ üstteki kalbe
/// dokununca favori değişir (kalbe dokunmak temayı SEÇMEZ).
///
/// Not (2026-11-25): uygulama tamamen ücretsizdir; tüm temalar herkese açık.
class _ThemeAvatar extends StatefulWidget {
  const _ThemeAvatar({
    super.key,
    required this.theme,
    required this.selected,
    required this.favorite,
    required this.onTap,
    required this.onToggleFavorite,
  });

  final ThermosTheme theme;
  final bool selected;
  final bool favorite;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;

  @override
  State<_ThemeAvatar> createState() => _ThemeAvatarState();
}

class _ThemeAvatarState extends State<_ThemeAvatar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
  );
  late final Animation<double> _scale = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(
        begin: 1.0,
        end: 1.14,
      ).chain(CurveTween(curve: Curves.easeOut)),
      weight: 35,
    ),
    TweenSequenceItem(
      tween: Tween(
        begin: 1.14,
        end: 1.0,
      ).chain(CurveTween(curve: Curves.easeOutBack)),
      weight: 65,
    ),
  ]).animate(_pop);

  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) {
      setState(() => _pressed = value);
    }
  }

  @override
  void dispose() {
    _pop.dispose();
    super.dispose();
  }

  void _tap() {
    if (!(MediaQuery.maybeDisableAnimationsOf(context) ?? false)) {
      _pop.forward(from: 0);
    }
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.theme;
    final fav = widget.favorite;
    final l = context.l10n;
    final name = l.themeName(t.id, fallback: t.name);
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return Stack(
      children: [
        Positioned.fill(
          child: Semantics(
            button: true,
            selected: widget.selected,
            label: name,
            value: fav ? l.favoriteValue : null,
            excludeSemantics: true,
            onTap: _tap,
            onLongPress: widget.onToggleFavorite,
            child: GestureDetector(
              key: ValueKey('theme-card-${t.id}'),
              behavior: HitTestBehavior.opaque,
              onTapDown: (_) => _setPressed(true),
              onTapUp: (_) => _setPressed(false),
              onTapCancel: () => _setPressed(false),
              onTap: _tap,
              onLongPress: widget.onToggleFavorite,
              child: AnimatedScale(
                scale: _pressed ? 0.94 : 1.0,
                duration: reduceMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 100),
                curve: Curves.easeOutCubic,
                child: ScaleTransition(
                  scale: _scale,
                  child: AnimatedContainer(
                    duration: reduceMotion
                        ? Duration.zero
                        : const Duration(milliseconds: 220),
                    padding: const EdgeInsets.fromLTRB(4, 5, 4, 7),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(23),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: const [0, .44, .81, 1],
                        colors: [
                          t.water.withValues(
                            alpha: widget.selected ? .46 : .23,
                          ),
                          const Color(0x3011273b),
                          const Color(0xcb102537),
                          const Color(0xed0b1e30),
                        ],
                      ),
                      border: Border.all(
                        color: widget.selected
                            ? const Color(0xff72ffe3)
                            : const Color(0x66ffffff),
                        width: widget.selected ? 2.5 : 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: widget.selected
                              ? const Color(0x60045962)
                              : const Color(0x2811273b),
                          blurRadius: widget.selected ? 12 : 7,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Expanded(
                          child: SizedBox.expand(
                            child: ThemeCap(theme: t, initialSize: 36),
                          ),
                        ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (widget.selected)
                                const Icon(
                                  Icons.check_circle_rounded,
                                  size: 15,
                                  color: Color(0xff86ffe9),
                                ),
                              if (widget.selected) const SizedBox(width: 3),
                              Text(
                                name,
                                maxLines: 1,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        // Kalp: görünen rozet küçük, dokunma alanı 48x48 (görünmez).
        Positioned(
          top: 0,
          right: 0,
          child: Semantics(
            button: true,
            label: fav ? l.removeFromFavorites(name) : l.addToFavorites(name),
            excludeSemantics: true,
            onTap: widget.onToggleFavorite,
            child: GestureDetector(
              key: ValueKey('theme-fav-${t.id}'),
              behavior: HitTestBehavior.opaque,
              onTap: widget.onToggleFavorite,
              child: SizedBox(
                width: 48,
                height: 48,
                child: Align(
                  alignment: const Alignment(0.55, -0.55),
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: const BoxDecoration(
                      color: Color(0xd60c2434),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(color: Color(0x33000000), blurRadius: 4),
                      ],
                    ),
                    child: Icon(
                      fav ? Icons.favorite : Icons.favorite_border,
                      size: 18,
                      color: fav ? const Color(0xffff7f97) : Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Kategori süzgeçli, kaydırmalı avatar ızgarası; dokununca tema uygulanır.
class ThemeCatalog extends StatefulWidget {
  const ThemeCatalog({super.key, required this.settings, this.footer});

  final SettingsController settings;
  final Widget? footer;

  @override
  State<ThemeCatalog> createState() => _ThemeCatalogState();
}

class _ThemeCatalogState extends State<ThemeCatalog> {
  static const _all = 'Tümü';
  static const _fav = 'Favoriler';
  late final Map<String, List<ThermosTheme>> _groups = groupThemesByCategory();
  String _filter = _all;
  bool _hintDismissed = false;
  late final Map<String, ThermosTheme> _byId = {
    for (final t in ThermosTheme.all) t.id: t,
  };

  void _select(ThermosTheme t) {
    widget.settings.setTheme(t);
  }

  Future<void> _toggleFavorite(ThermosTheme t) async {
    HapticFeedback.lightImpact();
    final settings = widget.settings;
    final added = !settings.isFavorite(t);
    final done = settings.toggleFavorite(t);
    // Son favori çıkarılırsa "Favoriler" süzgeci "Tümü"ne döner.
    if (!added && _filter == _fav && settings.favoriteThemes.isEmpty) {
      setState(() => _filter = _all);
    }
    HydroToast.show(
      context,
      key: const ValueKey('favorite-toast'),
      rootOverlay: false,
      message: added
          ? context.l10n.favoriteAdded
          : context.l10n.favoriteRemoved,
      icon: added ? Icons.favorite : Icons.favorite_border,
      tone: HydroToastTone.success,
    );
    await done;
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.settings,
    builder: (context, _) {
      final l = context.l10n;
      final cats = _groups.keys.toList();
      final favs = <ThermosTheme>[
        for (final id in widget.settings.favoriteThemes)
          if (_byId[id] != null) _byId[id]!,
      ];
      // Favori kalmadıysa süzgeç "Tümü"ne döner (geri yükleme dahil).
      if (_filter == _fav && favs.isEmpty) _filter = _all;
      final specific = _filter != _all && _groups.containsKey(_filter);
      final themes = _filter == _fav
          ? favs
          : <ThermosTheme>[
              for (final c in specific ? [_filter] : cats) ..._groups[c]!,
            ];
      final footer = widget.footer;
      return LayoutBuilder(
        builder: (context, box) {
          final compact = box.maxHeight <= 400;
          final preview = ThemeSpotlight(theme: widget.settings.theme);
          final gallery = CustomScrollView(
            slivers: [
              if (compact) SliverToBoxAdapter(child: preview),
              SliverToBoxAdapter(
                child: SizedBox(
                  // 48 px'lik dokunma hedefi için chip'e 48 px yer kalır.
                  height: 64,
                  child: ListView(
                    key: const ValueKey('theme-chips'),
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    children: [
                      if (favs.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            key: const ValueKey('theme-chip-$_fav'),
                            avatar: const Icon(
                              Icons.favorite,
                              size: 18,
                              color: kFavoriteHeart,
                            ),
                            label: Text(l.filterFavorites),
                            showCheckmark: false,
                            selected: _filter == _fav,
                            onSelected: (_) => setState(() => _filter = _fav),
                          ),
                        ),
                      for (final c in [_all, ...cats])
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            key: ValueKey('theme-chip-$c'),
                            label: Text(
                              c == _all
                                  ? l.filterAll
                                  : themeCategoryLabel(l, c),
                            ),
                            selected: _filter == c,
                            onSelected: (_) => setState(() => _filter = c),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              if (favs.isEmpty && !_hintDismissed)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Semantics(
                        button: true,
                        hint: l.favoriteHintSemantics,
                        label: l.favoriteHintText,
                        excludeSemantics: true,
                        onTap: () => setState(() => _hintDismissed = true),
                        child: GestureDetector(
                          key: const ValueKey('favorite-hint'),
                          behavior: HitTestBehavior.opaque,
                          onTap: () => setState(() => _hintDismissed = true),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 48),
                            child: Align(
                              widthFactor: 1,
                              alignment: Alignment.center,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xE6FFFFFF),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.favorite_border,
                                      size: 16,
                                      color: Color(0xFF37474F),
                                    ),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        l.favoriteHintText,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF263238),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    const Icon(
                                      Icons.close,
                                      size: 14,
                                      color: Color(0xFF37474F),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                sliver: SliverGrid.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: .91,
                  ),
                  itemCount: themes.length,
                  itemBuilder: (_, i) {
                    final t = themes[i];
                    return _ThemeAvatar(
                      key: ValueKey('theme-avatar-${t.id}'),
                      theme: t,
                      selected: t == widget.settings.theme,
                      favorite: widget.settings.isFavorite(t),
                      onTap: () => _select(t),
                      onToggleFavorite: () => _toggleFavorite(t),
                    );
                  },
                ),
              ),
              if (footer != null)
                SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: SliverToBoxAdapter(child: footer),
                ),
            ],
          );
          return Column(
            children: [
              if (!compact) preview,
              Expanded(child: gallery),
            ],
          );
        },
      );
    },
  );
}
