import 'package:flutter/material.dart';

import '../../app/hydro_sheet.dart';
import '../../domain/app_language.dart';
import '../../l10n/l10n.dart';
import 'settings_controller.dart';

/// "Dil / Language" satırı: dokununca seçenekler açılır (sistem dili, Türkçe,
/// English). Seçim anında uygulanır ve kalıcı saklanır.
class LanguageTile extends StatelessWidget {
  const LanguageTile({super.key, required this.settings});

  final SettingsController settings;

  static String labelOf(AppLocalizations l, AppLanguage language) =>
      switch (language) {
        AppLanguage.system => l.languageSystem,
        AppLanguage.tr => l.languageTurkish,
        AppLanguage.en => l.languageEnglish,
      };

  Future<void> _pick(BuildContext context) async {
    final picked = await HydroSheet.show<AppLanguage>(
      context: context,
      builder: (_) => LanguagePicker(selected: settings.language),
    );
    if (picked != null) await settings.setLanguage(picked);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: settings,
    builder: (context, _) => ListTile(
      key: const ValueKey('language-tile'),
      leading: const Icon(Icons.language),
      title: Text(context.l10n.languageTitle),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(labelOf(context.l10n, settings.language)),
          const Icon(Icons.chevron_right),
        ],
      ),
      onTap: () => _pick(context),
    ),
  );
}

/// Dil seçenekleri (alt sayfa içeriği).
class LanguagePicker extends StatelessWidget {
  const LanguagePicker({super.key, required this.selected});

  final AppLanguage selected;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              l.languageTitle,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          for (final language in AppLanguage.values)
            ListTile(
              key: ValueKey('language-${language.code}'),
              leading: Icon(
                language == selected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
              ),
              title: Text(LanguageTile.labelOf(l, language)),
              selected: language == selected,
              onTap: () => Navigator.pop(context, language),
            ),
        ],
      ),
    );
  }
}
