import 'package:flutter/material.dart';

import '../../domain/reminder_messages.dart';
import '../../l10n/l10n.dart';
import '../thermos/thermos_theme.dart';
import 'character_avatar.dart';
import 'reminder_banner.dart';
import 'reminder_notifier.dart';

/// Local samples only. Never requests permission or changes reminder counts.
class MessagePreview extends StatefulWidget {
  const MessagePreview({
    super.key,
    required this.theme,
    required this.name,
    required this.now,
  });
  final ThermosTheme theme;
  final String name;
  final DateTime now;
  @override
  State<MessagePreview> createState() => _MessagePreviewState();
}

class _MessagePreviewState extends State<MessagePreview> {
  late int hour = widget.now.hour < 5 || widget.now.hour >= 18
      ? 20
      : widget.now.hour < 11
      ? 8
      : 14;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final now = widget.now;
    final message = ReminderMessages.atTime(
      at: DateTime(now.year, now.month, now.day, hour),
      themeId: widget.theme.id,
      name: widget.name,
      l10n: l,
    );
    final tint = hour == 8
        ? const Color(0xffffd793)
        : hour == 14
        ? const Color(0xff86f0da)
        : const Color(0xffc6baff);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(const Color(0xff122039), tint, .20)!,
            const Color(0xff102238),
          ],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l.reminderPreview,
                    style: TextStyle(
                      color: tint,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                IconButton(
                  key: const ValueKey('sample-reminder'),
                  tooltip: l.reminderTry,
                  icon: Icon(
                    Icons.play_circle_fill_rounded,
                    color: tint,
                    size: 32,
                  ),
                  onPressed: () => showReminderBanner(
                    context,
                    ReminderMessage(
                      title: l.notificationTitle,
                      body: message,
                      themeId: widget.theme.id,
                    ),
                    widget.theme,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                CharacterAvatar(theme: widget.theme, size: 58),
                const SizedBox(width: 12),
                Expanded(
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      message,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        height: 1.35,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.spaceEvenly,
              children: [
                for (final entry in {
                  8: l.sipMorning,
                  14: l.sipDay,
                  20: l.sipEvening,
                }.entries)
                  Semantics(
                    selected: hour == entry.key,
                    child: TextButton(
                      key: ValueKey('sample-${entry.key}'),
                      style: TextButton.styleFrom(
                        foregroundColor: hour == entry.key
                            ? const Color(0xff102238)
                            : Colors.white,
                        backgroundColor: hour == entry.key
                            ? tint
                            : Colors.transparent,
                        minimumSize: const Size(72, 48),
                      ),
                      onPressed: () => setState(() => hour = entry.key),
                      child: Text(entry.value),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
