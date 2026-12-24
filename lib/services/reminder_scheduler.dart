import 'dart:async';

import 'package:flutter/foundation.dart';

import '../domain/reminder_planner.dart';
import '../l10n/l10n.dart';
import '../domain/reminder_schedule.dart';
import '../features/reminder/reminder_notifier.dart' show ReminderPermission;
import 'notification_backend.dart';

/// Telefon (Android/iOS) bildirimlerini zamanlayan servis. Planı
/// [ReminderScheduleBuilder] çıkarır; gerçek bildirim eklentisi
/// [NotificationBackend] arkasındadır (testlerde sahtesi verilir).
///
/// Web ve testlerde [NotificationBackend.supported] false'tur: hiçbir şey
/// yapmaz, uygulama içi banner yolu aynen çalışır.
class ReminderScheduler {
  ReminderScheduler(this.backend);

  /// Hiçbir şey yapmayan servis (web, masaüstü, testler).
  ReminderScheduler.none() : backend = const UnsupportedNotificationBackend();

  final NotificationBackend backend;

  Future<void> _queue = Future.value();

  /// Son isteğin sırası; eski istekler işi yarıda bırakır (son istek kazanır).
  int _latest = 0;

  /// Son kurulumda sisteme verilen hatırlatmalar (arayüz ve test için).
  List<PlannedReminder> lastScheduled = const [];

  bool get supported => backend.supported;

  /// Güncel izin durumu; sormaz.
  Future<ReminderPermission> permission() async {
    if (!supported) return ReminderPermission.unsupported;
    try {
      return await backend.permission();
    } catch (e) {
      debugPrint('ReminderScheduler.permission: $e');
      return ReminderPermission.denied;
    }
  }

  /// İzin ister (Android 13+ ve iOS'ta sistem penceresi açar). Hatırlatıcı
  /// açılırken, bir dokunuştan sonra çağır.
  Future<ReminderPermission> requestPermission() async {
    if (!supported) return ReminderPermission.unsupported;
    try {
      return await backend.requestPermission();
    } catch (e) {
      debugPrint('ReminderScheduler.requestPermission: $e');
      return ReminderPermission.denied;
    }
  }

  /// Bekleyen bütün hatırlatmaları siler.
  Future<void> cancelAll() async {
    if (!supported) return;
    _latest++;
    await _enqueue(() async {
      lastScheduled = const [];
      await backend.cancelAll();
    });
  }

  /// Bekleyenleri silip güncel durumdan yeniden kurar. [enabled] false ya da
  /// izin yoksa yalnız siler. Sıralı çalışır; hata uygulamayı etkilemez.
  /// Sırada daha yeni bir istek varsa bu istek uygulanmaz. [futureDaysOnly]
  /// true ise bugün kurulmaz (uygulama açıkken banner gösterir), sonraki
  /// günler kurulu kalır.
  Future<List<PlannedReminder>> sync({
    required bool enabled,
    required ReminderPlanner planner,
    required DateTime now,
    required String Function(PlannedReminder item) bodyFor,
    String? title,
    String? channelName,
    String? channelDescription,
    DateTime? lastDrink,
    bool goalReached = false,
    ReminderDayState? state,
    bool futureDaysOnly = false,
  }) async {
    if (!supported) return const [];
    final request = ++_latest;
    await _enqueue(() async {
      if (request != _latest) return;
      await backend.cancelAll();
      lastScheduled = const [];
      if (!enabled) return;
      if (await backend.permission() != ReminderPermission.granted) return;
      final items = ReminderScheduleBuilder.build(
        planner: planner,
        now: now,
        lastDrink: lastDrink,
        goalReached: goalReached,
        state: state,
      );
      if (futureDaysOnly) {
        final tomorrow = DateTime(now.year, now.month, now.day + 1);
        items.removeWhere((r) => r.at.isBefore(tomorrow));
      }
      for (final r in items) {
        if (request != _latest) return;
        await backend.schedule(
          id: r.id,
          at: r.at,
          title: title ?? trL10n.notificationTitle,
          body: bodyFor(r),
          channelName: channelName,
          channelDescription: channelDescription,
        );
      }
      lastScheduled = items;
    });
    return lastScheduled;
  }

  Future<void> _enqueue(Future<void> Function() job) {
    final next = _queue.then((_) => job()).catchError((Object e) {
      debugPrint('ReminderScheduler: $e');
    });
    _queue = next;
    return next;
  }
}
