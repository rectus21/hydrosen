import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../thermos/illustrated_artwork.dart';
import '../thermos/thermos_theme.dart';

/// Only the selected character loads the scene and alternate expressions.
class ThemeSpotlight extends StatelessWidget {
  const ThemeSpotlight({super.key, required this.theme});
  final ThermosTheme theme;

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: SizedBox(
          height:
              122.0 +
              (MediaQuery.textScalerOf(context).scale(80) - 80).clamp(0, 56),
          width: double.infinity,
          child: AnimatedSwitcher(
            duration: reduce
                ? Duration.zero
                : const Duration(milliseconds: 360),
            switchInCurve: Curves.easeOutCubic,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: ScaleTransition(
                scale: Tween(begin: .94, end: 1.0).animate(animation),
                child: child,
              ),
            ),
            child: _Scene(
              key: ValueKey(theme.id),
              theme: theme,
              reduce: reduce,
            ),
          ),
        ),
      ),
    );
  }
}

class _Scene extends StatefulWidget {
  const _Scene({super.key, required this.theme, required this.reduce});
  final ThermosTheme theme;
  final bool reduce;
  @override
  State<_Scene> createState() => _SceneState();
}

class _SceneState extends State<_Scene> with SingleTickerProviderStateMixin {
  late final _motion = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  Timer? _idle;
  bool _happy = false;
  String get id => widget.theme.id;

  @override
  void initState() {
    super.initState();
    if (!widget.reduce) _start();
  }

  void _start() {
    BlinkArtwork.acquire(id);
    _idle = Timer.periodic(const Duration(milliseconds: 3200), (_) {
      if (!_motion.isAnimating && TickerMode.valuesOf(context).enabled) {
        _happy = false;
        _motion.forward(from: 0);
      }
    });
  }

  void _stop() {
    _idle?.cancel();
    _idle = null;
    _motion.reset();
    BlinkArtwork.release(id);
  }

  @override
  void didUpdateWidget(_Scene oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.reduce == widget.reduce) return;
    _happy = false;
    if (widget.reduce) {
      _stop();
    } else {
      _start();
    }
  }

  @override
  void dispose() {
    if (_idle != null) _stop();
    _motion.dispose();
    super.dispose();
  }

  String get pose => id == 'kurt' ? 'howl' : 'happy';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    precacheImage(
      ResizeImage(AssetImage('assets/caps/${id}_$pose.png'), width: 320),
      context,
    );
  }

  void _react() {
    if (widget.reduce) {
      setState(() => _happy = !_happy);
    } else {
      _happy = true;
      _motion.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final name = l.themeName(id, fallback: widget.theme.name);

    return Semantics(
      label: '${l.framePreview} · $name',
      button: true,
      excludeSemantics: true,
      child: GestureDetector(
        key: ValueKey('preview-$id'),
        onTap: _react,
        behavior: HitTestBehavior.opaque,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: widget.theme.water),
            if (id != 'sonbahar' && id != 'kurbaga')
              Image.asset(
                'assets/scenes/$id.png',
                fit: BoxFit.cover,
                alignment: const Alignment(0, -.58),
                cacheWidth: 760,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xf30a2234),
                    Color(0xcb102a3c),
                    Color(0x00102336),
                  ],
                  stops: [0, .38, 1],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                children: [
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              l.themePickTitle,
                              style: const TextStyle(
                                color: Color(0xffbbf8ed),
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          const SizedBox(height: 2),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 27,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.play_circle_fill_rounded,
                                  color: Colors.white,
                                  size: 19,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  l.framePreview,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    flex: 1,
                    child: RepaintBoundary(
                      child: AnimatedBuilder(
                        animation: _motion,
                        builder: (_, child) {
                          final t = _motion.value;
                          final happy = _happy && (widget.reduce || t < .88);
                          final blink = !_happy && t > .31 && t < .47
                              ? BlinkArtwork.imageFor(id)
                              : null;
                          final wave = math.sin(t * math.pi);
                          return Transform.translate(
                            offset: Offset(0, -wave * (happy ? 7 : 3)),
                            child: Transform.rotate(
                              angle:
                                  math.sin(2 * t * math.pi) *
                                  (happy ? .095 : .04),
                              child: blink != null
                                  ? RawImage(image: blink, fit: BoxFit.contain)
                                  : Image.asset(
                                      'assets/caps/${id}_${happy ? pose : "normal"}.png',
                                      cacheWidth: 320,
                                      fit: BoxFit.contain,
                                      gaplessPlayback: true,
                                    ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
