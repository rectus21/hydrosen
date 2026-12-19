/// Telefon bildirimleri için ileriye dönük zamanlama: saf Dart.
///
/// [ReminderPlanner] yalnız "sonraki" hatırlatmayı söyler. Uygulama kapalıyken
/// bildirim gelebilmesi için birkaç hatırlatma önceden sisteme kurulur; bu
/// sınıf, kullanıcı hiçbir şey içmezmiş gibi planlayıcıyı ileri sararak o
/// listeyi çıkarır. Su içilince / ayar değişince liste silinip yeniden kurulur
/// ("son içme" aralığı sıfırlar). Uyanık saat, sıklık, günlük üst sınır ve
/// "hedefe ulaşınca sus" kuralları planlayıcıdan aynen gelir.
library;

import 'reminder_planner.dart';

/// Sisteme kurulacak tek bir hatırlatma.
class PlannedReminder {
  const PlannedReminder({
    required this.id,
    required this.at,
    required this.kind,
    required this.index,
  });

  /// Bildirim kimliği (her kurulumda 1'den başlar).
  final int id;
  final DateTime at;
  final ReminderKind kind;

  /// O günkü kaçıncı hatırlatma (0'dan); metin seçimi için.
  final int index;

  @override
  String toString() => 'PlannedReminder(#$id ${at.toIso8601String()} $kind)';
}

class ReminderScheduleBuilder {
  const ReminderScheduleBuilder._();

  /// Bugün + yarın için en çok bu kadar hatırlatma kurulur (iOS'un 64'lük
  /// bekleyen bildirim sınırının çok altında).
  static const maxItems = 30;

  /// Zamanı gelmiş bir hatırlatma bu kadar sonrasına kurulur.
  static const dueDelay = Duration(seconds: 5);

  /// [now] anından başlayıp yarının sonuna kadar olan hatırlatmaları döndürür.
  static List<PlannedReminder> build({
    required ReminderPlanner planner,
    required DateTime now,
    DateTime? lastDrink,
    bool goalReached = false,
    ReminderDayState? state,
  }) {
    final horizon = DateTime(now.year, now.month, now.day + 2);
    var simNow = now;
    var day = (state ?? ReminderDayState(day: now)).forDay(now);
    final out = <PlannedReminder>[];
    DateTime? previous;

    while (out.length < maxItems) {
      final plan = planner.plan(
        now: simNow,
        lastDrink: lastDrink,
        goalReached: goalReached && _sameDay(simNow, now),
        state: day,
      );
      final at = plan.at;
      if (at == null || !at.isBefore(horizon)) break;
      // İlerleme garantisi: aynı ya da daha eski an tekrar gelirse dur.
      if (previous != null && !at.isAfter(previous)) break;
      // Zamanı gelmiş (gecikmiş) hatırlatma hemen kurulur.
      final when = at.isAfter(now) ? at : now.add(dueDelay);
      // The backend delay must not put an overdue smart reminder in quiet hours.
      if (planner.habits != null &&
          !at.isAfter(now) &&
          when.hour * 60 + when.minute >= planner.endMinute) {
        simNow = when;
        continue;
      }
      out.add(
        PlannedReminder(
          id: out.length + 1,
          at: when,
          kind: plan.kind,
          index: day.forDay(when).sent,
        ),
      );
      day = day.afterSent(plan.kind, when);
      previous = at;
      simNow = when;
    }
    return out;
  }
}

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;
