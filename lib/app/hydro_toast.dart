import 'dart:async';

import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import 'frosted_panel.dart';

enum HydroToastTone { info, success, error }

/// Sonner yaklaşımından esinlenen, HydroSen'in [ClaySurface] estetiğine
/// uyumlu tek aktif bildirim kapsülü.
///
/// Aynı anda yalnızca bir bildirim gösterilir (üst üste yığılmaz); yeni
/// bildirim geldiğinde önceki kapatılır. Otomatik kapanma zamanlayıcısı
/// [_HydroToastCardState] içinde tutulduğu için host ağaç unmount olduğunda
/// bekleyen zamanlayıcı bırakmaz.
abstract final class HydroToast {
  static OverlayEntry? _activeEntry;

  static bool get isVisible => _activeEntry != null;

  static void show(
    BuildContext context, {
    required String message,
    Key? key,
    IconData? icon,
    Widget? leading,
    Color? accentBorderColor,
    HydroToastTone tone = HydroToastTone.info,
    Duration? duration,
    bool showClose = false,
    bool rootOverlay = true,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    dismiss();

    final overlay = Overlay.maybeOf(context, rootOverlay: rootOverlay);
    if (overlay == null) return;

    final effectiveDuration =
        duration ??
        (tone == HydroToastTone.error
            ? const Duration(milliseconds: 3500)
            : const Duration(milliseconds: 2800));

    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _HydroToastCard(
        entry: entry,
        cardKey: key,
        message: message,
        icon: icon,
        leading: leading,
        accentBorderColor: accentBorderColor,
        tone: tone,
        duration: effectiveDuration,
        showClose: showClose,
        actionLabel: actionLabel,
        onAction: onAction,
        onDismiss: () => _removeEntry(entry),
      ),
    );

    _activeEntry = entry;
    overlay.insert(entry);
  }

  static void dismiss() => _removeEntry(_activeEntry);

  static void _removeEntry(OverlayEntry? entry) {
    if (entry == null) return;
    if (_activeEntry == entry) {
      _activeEntry = null;
    }
    if (entry.mounted) {
      entry.remove();
    }
  }
}

class _HydroToastCard extends StatefulWidget {
  const _HydroToastCard({
    required this.entry,
    required this.message,
    required this.tone,
    required this.duration,
    required this.showClose,
    required this.onDismiss,
    this.actionLabel,
    this.onAction,
    this.cardKey,
    this.icon,
    this.leading,
    this.accentBorderColor,
  });

  final OverlayEntry entry;
  final Key? cardKey;
  final String message;
  final IconData? icon;
  final Widget? leading;
  final Color? accentBorderColor;
  final HydroToastTone tone;
  final Duration duration;
  final bool showClose;
  final VoidCallback onDismiss;

  /// İsteğe bağlı eylem düğmesi (ör. "Geri al"); basınca [onAction] çalışır
  /// ve bildirim kapanır.
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  State<_HydroToastCard> createState() => _HydroToastCardState();
}

class _HydroToastCardState extends State<_HydroToastCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<double> _scale;
  late final Animation<Offset> _slide;
  Timer? _timer;
  double _dragDy = 0.0;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
    );
    final curved = CurvedAnimation(
      parent: _controller,
      curve: const Cubic(0.32, 0.72, 0.0, 1.0),
    );
    _opacity = curved;
    _scale = Tween<double>(begin: 0.94, end: 1.0).animate(curved);
    _slide = Tween<Offset>(
      begin: const Offset(0, -0.35),
      end: Offset.zero,
    ).animate(curved);

    _timer = Timer(widget.duration, () {
      if (mounted) widget.onDismiss();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (disableAnimations) {
      _controller.value = 1.0;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _timer = null;
    if (HydroToast._activeEntry == widget.entry) {
      HydroToast._activeEntry = null;
    }
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final borderColor =
        widget.accentBorderColor ??
        (widget.tone == HydroToastTone.error ? scheme.error : null);

    Widget panel = ClaySurface(
      radius: 16,
      child: Builder(
        builder: (panelContext) {
          final panelTheme = Theme.of(panelContext);
          final panelScheme = panelTheme.colorScheme;
          final iconColor = switch (widget.tone) {
            HydroToastTone.error => panelScheme.error,
            HydroToastTone.success => panelScheme.primary,
            HydroToastTone.info => panelScheme.onSurface,
          };
          final content = Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Semantics(
              liveRegion: true,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.leading != null) ...[
                    widget.leading!,
                    const SizedBox(width: 12),
                  ] else if (widget.icon != null) ...[
                    Icon(widget.icon, size: 20, color: iconColor),
                    const SizedBox(width: 10),
                  ],
                  Flexible(
                    child: Text(
                      widget.message,
                      style: panelTheme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (widget.actionLabel != null &&
                      widget.onAction != null) ...[
                    const SizedBox(width: 6),
                    TextButton(
                      key: const ValueKey('toast-action'),
                      style: TextButton.styleFrom(
                        foregroundColor: panelScheme.primary,
                        minimumSize: const Size(48, 48),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        textStyle: panelTheme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      onPressed: () {
                        widget.onDismiss();
                        widget.onAction!();
                      },
                      child: Text(widget.actionLabel!),
                    ),
                  ],
                  if (widget.showClose) ...[
                    const SizedBox(width: 4),
                    IconButton(
                      tooltip: context.l10n.close,
                      icon: Icon(
                        Icons.close,
                        size: 18,
                        color: panelScheme.onSurface,
                      ),
                      onPressed: widget.onDismiss,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints.tightFor(
                        width: 32,
                        height: 32,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );

          final decorated = borderColor == null
              ? content
              : Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(
                      16 + ClaySurface.extraRadius,
                    ),
                    border: Border.all(color: borderColor, width: 1.6),
                  ),
                  child: content,
                );

          return Material(type: MaterialType.transparency, child: decorated);
        },
      ),
    );

    if (widget.cardKey != null) {
      panel = KeyedSubtree(key: widget.cardKey, child: panel);
    }

    return SafeArea(
      bottom: false,
      child: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: SlideTransition(
              position: _slide,
              child: FadeTransition(
                opacity: _opacity,
                child: ScaleTransition(
                  scale: _scale,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: widget.onDismiss,
                    onVerticalDragUpdate: (details) {
                      _dragDy += details.delta.dy;
                      if (_dragDy <= -18.0) {
                        widget.onDismiss();
                      }
                    },
                    onVerticalDragEnd: (details) {
                      if ((details.primaryVelocity ?? 0) < -180) {
                        widget.onDismiss();
                      }
                      _dragDy = 0.0;
                    },
                    child: panel,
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
