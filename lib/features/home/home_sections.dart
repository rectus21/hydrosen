import 'occasion_picker.dart';
import 'weather_picker.dart';
import '../../services/weather_controller.dart';
import 'accessory_wardrobe.dart';

import 'package:flutter/material.dart';

import '../../app/frosted_panel.dart';
import '../badges/badges_section.dart';
import '../badges/streak_rewards.dart';
import '../settings/settings_controller.dart';
import 'water_controller.dart';
import '../thermos/thermos_theme.dart';
import 'theme_catalog.dart';
import '../settings/bottle_name_card.dart';
import '../backup/backup_io.dart';
import '../backup/backup_section.dart';
import '../backup/backup_service.dart';
import '../../l10n/l10n.dart';
import '../../domain/app_settings.dart';
import '../settings/language_tile.dart';
export '../reminder/reminder_section.dart';
export 'records_section.dart';

class _HydrationSummary extends StatelessWidget {
  const _HydrationSummary({
    required this.settings,
    required this.controller,
    required this.onTap,
  });
  final SettingsController settings;
  final WaterController? controller;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final progress = controller?.progress ?? 0;
    Widget metric(String label, int amount, Widget icon) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          icon,
          const SizedBox(height: 8),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              l.mlValue(amount),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
    return FrostedPanel(
      padding: EdgeInsets.zero,
      child: InkWell(
        key: const ValueKey('profile-hydration'),
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              if (controller != null)
                metric(
                  l.today,
                  controller!.totalMl,
                  ExcludeSemantics(
                    child: SizedBox.square(
                      dimension: 26,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          TweenAnimationBuilder<double>(
                            duration: MediaQuery.disableAnimationsOf(context)
                                ? Duration.zero
                                : const Duration(milliseconds: 620),
                            curve: Curves.easeOutCubic,
                            tween: Tween(begin: 0, end: progress),
                            builder: (_, v, child) => CircularProgressIndicator(
                              value: v,
                              strokeWidth: 3,
                              strokeCap: StrokeCap.round,
                              backgroundColor: scheme.primary.withValues(
                                alpha: .18,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.water_drop_rounded,
                            size: 15,
                            color: scheme.primary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              metric(
                l.dailyGoal,
                settings.goalMl,
                Icon(Icons.flag_rounded, color: scheme.primary, size: 26),
              ),
              metric(
                l.glassSize,
                settings.glassMl,
                Icon(
                  Icons.local_drink_rounded,
                  color: scheme.primary,
                  size: 26,
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: scheme.onSurfaceVariant,
                size: 19,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ProfileSection extends StatelessWidget {
  final WeatherController? weather;
  const ProfileSection({
    this.weather,
    super.key,
    required this.settings,
    required this.onOpenSettings,
    required this.onCustom,
    this.onThemes,
    this.controller,
    this.backup,
    this.backupIo,
  });

  final SettingsController settings;

  /// Verilirse "Yedekle ve geri yükle" bölümü gösterilir.
  final BackupService? backup;

  /// Yedek dosya kanalı (verilmezse platformunki).
  final BackupFileIO? backupIo;

  /// Seri ve rozetler için; verilmezse "Rozetlerim" bölümü gösterilmez.
  final WaterController? controller;
  final VoidCallback onOpenSettings;
  final VoidCallback onCustom;
  final VoidCallback? onThemes;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          OverflowBar(
            alignment: MainAxisAlignment.spaceBetween,
            spacing: 8,
            overflowSpacing: 8,
            children: [
              SizedBox(
                width: MediaQuery.textScalerOf(context).scale(120),
                child: SceneTitle(context.l10n.profileTitle),
              ),
              FilledButton.tonalIcon(
                key: const ValueKey('profile-custom-amount'),
                onPressed: onCustom,
                icon: const Icon(Icons.add_circle_outline_rounded),
                label: Text(context.l10n.customAmount),
                style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (controller != null) ...[
            AccessoryTile(settings: settings, water: controller!),
            const SizedBox(height: 12),
            OccasionTile(settings: settings),
            if (weather case final controller?) ...[
              const SizedBox(height: 12),
              WeatherTile(controller),
            ],
            const SizedBox(height: 12),
            ListenableBuilder(
              listenable: controller!,
              builder: (context, _) => StreakRewards(
                theme: settings.theme,
                characterName: settings.bottleNameL(context.l10n),
                status: controller!.streak,
                earned: controller!.earnedBadges,
              ),
            ),
            const SizedBox(height: 12),
          ],
          _HydrationSummary(
            settings: settings,
            controller: controller,
            onTap: onOpenSettings,
          ),
          const SizedBox(height: 12),
          BottleNameCard(settings: settings),
          const SizedBox(height: 12),
          FrostedPanel(
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(left: 12),
                        child: Text(
                          context.l10n.personalSettings,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: context.l10n.editSettings,
                      onPressed: onOpenSettings,
                      icon: const Icon(Icons.tune_rounded),
                    ),
                  ],
                ),
                const Divider(height: 12),
                ListTile(
                  key: const ValueKey('profile-containers'),
                  leading: const Icon(Icons.local_cafe_outlined),
                  title: Text(context.l10n.myContainers),
                  subtitle: Text(
                    settings.containers
                        .map(
                          (c) =>
                              '${AppSettings.containerName(context.l10n, c)} ${c.ml}',
                        )
                        .join(' · '),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: onOpenSettings,
                ),
                ListTile(
                  leading: const Icon(Icons.palette_outlined),
                  title: Text(context.l10n.themeLabel),
                  subtitle: Text(
                    context.l10n.themeName(
                      settings.theme.id,
                      fallback: settings.theme.name,
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: onThemes ?? onOpenSettings,
                ),
                LanguageTile(settings: settings),
              ],
            ),
          ),
          if (controller != null) ...[
            const SizedBox(height: 12),
            BadgesSection(controller: controller!),
          ],
          if (backup != null) ...[
            const SizedBox(height: 12),
            BackupSection(service: backup!, io: backupIo),
          ],
        ],
      ),
    ),
  );
}

class ThemeSection extends StatelessWidget {
  const ThemeSection({
    super.key,
    required this.settings,
    required this.onOpenSettings,
  });

  final SettingsController settings;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: ThemeCatalog(
        settings: settings,
        footer: ListenableBuilder(
          listenable: settings,
          builder: (context, _) => FrostedPanel(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SegmentedButton<ThermosShape>(
                  key: const ValueKey('quick-shape'),
                  segments: [
                    for (final v in ThermosShape.values)
                      ButtonSegment(
                        value: v,
                        label: Text(v.labelOf(context.l10n)),
                      ),
                  ],
                  selected: {settings.shape},
                  showSelectedIcon: false,
                  onSelectionChanged: (v) => settings.setShape(v.first),
                ),
                const SizedBox(height: 8),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.palette_outlined),
                  title: Text(
                    context.l10n.themeName(
                      settings.theme.id,
                      fallback: settings.theme.name,
                    ),
                  ),
                  subtitle: Text(context.l10n.themeMoreSettings),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: onOpenSettings,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
