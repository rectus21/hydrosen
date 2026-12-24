import 'package:flutter/material.dart';

import '../../app/frosted_panel.dart';
import '../../app/hydro_toast.dart';
import '../../domain/backup.dart';
import '../../l10n/l10n.dart';
import 'backup_io.dart';
import 'backup_service.dart';

/// Profil'deki "Yedekle ve geri yükle" bölümü.
class BackupSection extends StatefulWidget {
  const BackupSection({super.key, required this.service, this.io, this.now});

  final BackupService service;

  /// Verilmezse platformun dosya kanalı ([createBackupFileIO]).
  final BackupFileIO? io;

  /// Testlerde sabit saat.
  final DateTime Function()? now;

  @override
  State<BackupSection> createState() => _BackupSectionState();
}

class _BackupSectionState extends State<BackupSection> {
  late final BackupFileIO _io = widget.io ?? createBackupFileIO();
  String? _error;
  bool _busy = false;

  DateTime get _now => (widget.now ?? DateTime.now)();

  void _toast(String message) => HydroToast.show(
    context,
    message: message,
    icon: Icons.check_circle_outline,
    tone: HydroToastTone.success,
  );

  Future<void> _export() async {
    setState(() => _error = null);
    final name = BackupCodec.fileName(_now);
    final String content;
    try {
      content = await widget.service.exportAfterRead(now: _now);
    } on StateError {
      if (mounted) setState(() => _error = context.l10n.backupFailed);
      return;
    }
    if (!mounted) return;
    final ok = await _io.saveFile(fileName: name, content: content);
    if (!mounted) return;
    if (ok) {
      _toast(context.l10n.backupReady(name));
    } else {
      setState(
        () => _error = _io.canSave
            ? context.l10n.backupFailed
            : context.l10n.backupExportLater,
      );
    }
  }

  Future<void> _restore() async {
    if (_busy) return;
    setState(() {
      _error = null;
      _busy = true;
    });
    try {
      final text = await _io.pickFileText();
      if (!mounted) return;
      if (text == null) {
        if (!_io.canPick) {
          setState(() => _error = context.l10n.backupRestoreLater);
        }
        return;
      }
      final BackupData data;
      try {
        data = BackupCodec.decode(text);
      } on BackupException catch (e) {
        setState(() => _error = e.messageFor(context.l10n));
        return;
      }
      final ok = await showDialog<bool>(
        context: context,
        builder: (_) =>
            _ConfirmDialog(summary: BackupSummary.of(data).textFor(context.l10n)),
      );
      if (ok != true || !mounted) return;
      try {
        await widget.service.restore(data);
        if (mounted) _toast(context.l10n.backupRestored);
      } on BackupException catch (e) {
        if (mounted) setState(() => _error = e.messageFor(context.l10n));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_io.canSave && !_io.canPick) {
      return const SizedBox.shrink();
    }
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return FrostedPanel(
      key: const ValueKey('backup-section'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(context.l10n.backupTitle, style: text.titleLarge),
          ),
          const SizedBox(height: 6),
          Text(
            context.l10n.backupBody,
            style: text.bodyMedium,
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            key: const ValueKey('backup-export'),
            style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
            onPressed: _busy ? null : _export,
            icon: const Icon(Icons.file_download_outlined),
            label: Text(context.l10n.backupCreate),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            key: const ValueKey('backup-restore'),
            style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48)),
            onPressed: _busy ? null : _restore,
            icon: const Icon(Icons.file_upload_outlined),
            label: Text(context.l10n.backupRestore),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  _error!,
                  key: const ValueKey('backup-error'),
                  style: TextStyle(color: scheme.error),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ConfirmDialog extends StatelessWidget {
  const _ConfirmDialog({required this.summary});

  final String summary;

  @override
  Widget build(BuildContext context) => AlertDialog(
    key: const ValueKey('backup-confirm'),
    title: Text(context.l10n.backupConfirmTitle),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          summary,
          key: const ValueKey('backup-summary'),
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Text(context.l10n.backupConfirmBody),
      ],
    ),
    actions: [
      TextButton(
        key: const ValueKey('backup-confirm-cancel'),
        onPressed: () => Navigator.pop(context, false),
        child: Text(context.l10n.cancel),
      ),
      FilledButton(
        key: const ValueKey('backup-confirm-ok'),
        onPressed: () => Navigator.pop(context, true),
        child: Text(context.l10n.backupConfirmOk),
      ),
    ],
  );
}
