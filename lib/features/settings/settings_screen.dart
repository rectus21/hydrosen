import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/app_look.dart';
import '../../app/frosted_panel.dart';
import '../../app/hydro_toast.dart';
import '../../domain/app_settings.dart';
import '../../l10n/l10n.dart';
import '../thermos/thermos_theme.dart';
import 'containers_section.dart';
import 'settings_controller.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.controller});

  final SettingsController controller;

  @override
  Widget build(BuildContext context) {
    return InkTheme(child: Builder(builder: (context) => _build(context)));
  }

  Widget _build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l = context.l10n;
    return ThemeBackdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text(l.settingsTitle)),
        body: SafeArea(
          child: ListenableBuilder(
            listenable: controller,
            builder: (context, _) => Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (controller.saveFailed)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(
                          l.settingsSaveFailed,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                    Text(l.dailyGoal, style: text.titleMedium),
                    const SizedBox(height: 4),
                    Text(l.mlValue(controller.goalMl), style: text.headlineSmall),
                    Slider(
                      value: controller.goalMl.toDouble(),
                      min: AppSettings.minGoalMl.toDouble(),
                      max: AppSettings.maxGoalMl.toDouble(),
                      divisions:
                          (AppSettings.maxGoalMl - AppSettings.minGoalMl) ~/
                          AppSettings.goalStepMl,
                      label: l.mlValue(controller.goalMl),
                      semanticFormatterCallback: (v) => l.mlValue(v.round()),
                      onChanged: (v) => controller.setGoalMl(v.round()),
                    ),
                    const SizedBox(height: 16),
                    Text(l.glassSize, style: text.titleMedium),
                    const SizedBox(height: 4),
                    Text(l.mlValue(controller.glassMl), style: text.headlineSmall),
                    Slider(
                      key: const ValueKey('glass-slider'),
                      value: controller.glassMl.toDouble(),
                      min: AppSettings.minGlassMl.toDouble(),
                      max: AppSettings.maxGlassMl.toDouble(),
                      divisions:
                          (AppSettings.maxGlassMl - AppSettings.minGlassMl) ~/
                          AppSettings.glassStepMl,
                      label: l.mlValue(controller.glassMl),
                      semanticFormatterCallback: (v) => l.mlValue(v.round()),
                      onChanged: (v) => controller.setGlassMl(v.round()),
                    ),
                    const SizedBox(height: 16),
                    ContainersSection(controller: controller),
                    const SizedBox(height: 16),
                    Text(l.bottleShape, style: text.titleMedium),
                    const SizedBox(height: 8),
                    SegmentedButton<ThermosShape>(
                      segments: [
                        for (final s in ThermosShape.values)
                          ButtonSegment(value: s, label: Text(s.labelOf(l))),
                      ],
                      selected: {controller.shape},
                      showSelectedIcon: false,
                      onSelectionChanged: (s) => controller.setShape(s.first),
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      key: const ValueKey('animated-celebrations-switch'),
                      contentPadding: EdgeInsets.zero,
                      title: Text(l.animatedCelebrations),
                      subtitle: Text(l.animatedCelebrationsSub),
                      value: controller.animatedCelebrations,
                      onChanged: controller.setAnimatedCelebrations,
                    ),
                    const SizedBox(height: 16),
                    SwitchListTile(
                      key: const ValueKey('water-sound-switch'),
                      contentPadding: EdgeInsets.zero,
                      title: Text(l.waterSound),
                      subtitle: Text(l.localeName.startsWith('tr')
                          ? 'Günlük hedefine ulaştığında temana özel bir ses çalar.'
                          : 'Play a sound from your theme when you reach your daily goal.'),
                      value: controller.waterSound,
                      onChanged: controller.setWaterSound,
                    ),
                    SwitchListTile(
                      key: const ValueKey('character-speech-switch'),
                      contentPadding: EdgeInsets.zero,
                      title: Text(l.characterSpeech),
                      value: controller.characterSpeech,
                      onChanged: controller.setCharacterSpeech,
                    ),
                    Text(l.themeLabel, style: text.titleMedium),
                    const SizedBox(height: 8),
                    LayoutBuilder(
                      builder: (context, box) {
                        // Dar ekranda 3, geniş ekranda 4+ sütun; kartlar eşit.
                        const gap = 8.0;
                        final cols = math.max(3, (box.maxWidth / 104).floor());
                        final w = (box.maxWidth - gap * (cols - 1)) / cols;
                        return Wrap(
                          spacing: gap,
                          runSpacing: gap,
                          children: [
                            for (final t in ThermosTheme.all)
                              _ThemeChoice(
                                theme: t,
                                width: w.floorToDouble(),
                                selected: t == controller.theme,
                                onTap: () => controller.setTheme(t),
                              ),
                          ],
                        );
                      },
                    ),
                    const Divider(height: 32),
                    ListTile(
                      key: const ValueKey('settings-privacy-policy'),
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.privacy_tip_outlined),
                      title: Text(l.privacyTitle),
                      subtitle: Text(l.privacySubtitle),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _showPrivacyDialog(context),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showPrivacyDialog(BuildContext context) async {
    final l = context.l10n;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: const ValueKey('privacy-dialog'),
        title: Text(l.privacyTitle),
        content: Text(l.privacyBody),
        actions: [
          TextButton(
            onPressed: () async {
              await Clipboard.setData(
                const ClipboardData(
                  text: 'https://rectus21.github.io/hydrosen/privacy.html',
                ),
              );
              if (dialogContext.mounted) {
                Navigator.pop(dialogContext);
              }
              if (context.mounted) {
                HydroToast.show(
                  context,
                  message: l.privacyUrlCopied,
                  icon: Icons.check_circle_outline,
                  tone: HydroToastTone.success,
                );
              }
            },
            child: Text(l.privacyCopyUrl),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(MaterialLocalizations.of(dialogContext).okButtonLabel),
          ),
        ],
      ),
    );
  }
}

/// Temanın küçük önizlemesi: şerit, cam ve su renkleri.
class _ThemeChoice extends StatefulWidget {
  const _ThemeChoice({
    required this.theme,
    required this.width,
    required this.selected,
    required this.onTap,
  });

  final ThermosTheme theme;
  final double width;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_ThemeChoice> createState() => _ThemeChoiceState();
}

class _ThemeChoiceState extends State<_ThemeChoice> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) {
      setState(() => _pressed = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final name = context.l10n.themeName(
      widget.theme.id,
      fallback: widget.theme.name,
    );
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return Semantics(
      button: true,
      selected: widget.selected,
      label: name,
      excludeSemantics: true,
      onTap: widget.onTap,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _pressed ? 0.96 : 1.0,
          duration: reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 100),
          curve: Curves.easeOutCubic,
          child: Container(
            key: ValueKey('theme-${widget.theme.id}'),
            width: widget.width,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: scheme.surface,
              borderRadius: BorderRadius.circular(18),
              boxShadow: clayShadows(context, scale: 0.3),
              border: widget.selected
                  ? Border.all(color: scheme.primary, width: 3)
                  : null,
            ),
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: SizedBox(
                    height: 28,
                    // stretch: çocuksuz ColoredBox yoksa 0 yükseklik alır.
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final c in [
                          widget.theme.band,
                          widget.theme.glass,
                          widget.theme.water,
                          widget.theme.deepWater,
                        ])
                          Expanded(child: ColoredBox(color: c)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  // Ad, temanın kendi başlık yazı tipiyle: seçmeden önce görülsün.
                  style: AppLook.of(widget.theme).typeface.headline
                      .style(Theme.of(context).textTheme.labelLarge),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
