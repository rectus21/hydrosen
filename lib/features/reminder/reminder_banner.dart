import 'package:flutter/material.dart';

import '../../app/hydro_toast.dart';
import '../thermos/thermos_theme.dart';
import 'character_avatar.dart';
import 'reminder_notifier.dart';

/// Uygulama içi temalı hatırlatma: karakterin resmi ve "susadım" cümlesi.
void showReminderBanner(
  BuildContext context,
  ReminderMessage message,
  ThermosTheme theme,
) {
  HydroToast.show(
    context,
    key: const ValueKey('reminder-banner'),
    message: message.body,
    leading: CharacterAvatar(theme: theme, size: 44),
    accentBorderColor: theme.edge,
    duration: const Duration(seconds: 10),
    showClose: true,
    rootOverlay: false,
  );
}
