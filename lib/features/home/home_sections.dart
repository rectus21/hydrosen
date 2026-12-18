import 'package:flutter/material.dart';

import '../../app/frosted_panel.dart';
import '../badges/badges_section.dart';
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

class ProfileSection extends StatelessWidget {
  const ProfileSection({
    super.key,
    required this.settings,
    required this.onOpenSettings,
    required this.onCustom,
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

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SceneTitle(context.l10n.profileTitle),
          const SizedBox(height: 12),
          FilledButton.tonalIcon(
            key: const ValueKey('profile-custom-amount'),
            onPressed: onCustom,
            icon: const Icon(Icons.add_circle_outline_rounded),
            label: Text(context.l10n.customAmount),
            style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
          ),
          const SizedBox(height: 12),
          BottleNameCard(settings: settings),
          const SizedBox(height: 12),
          FrostedPanel(
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 28,
                  child: Icon(Icons.person_outline, size: 30),
                ),
                const SizedBox(height: 12),
                Text(
                  context.l10n.personalSettings,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                ListTile(
                  leading: const Icon(Icons.flag_outlined),
                  title: Text(context.l10n.dailyGoal),
                  trailing: Text(context.l10n.mlValue(settings.goalMl)),
                ),
                ListTile(
                  leading: const Icon(Icons.local_drink_outlined),
                  title: Text(context.l10n.glassSize),
                  trailing: Text(context.l10n.mlValue(settings.glassMl)),
                ),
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
                  trailing: Text(context.l10n.themeName(settings.theme.id, fallback: settings.theme.name)),
                ),
                LanguageTile(settings: settings),
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: onOpenSettings,
                  icon: const Icon(Icons.tune),
                  label: Text(context.l10n.editSettings),
                ),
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
                  title: Text(context.l10n.themeName(settings.theme.id, fallback: settings.theme.name)),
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
