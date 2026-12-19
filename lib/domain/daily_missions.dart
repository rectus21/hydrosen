import 'water_entry.dart';

/// Derived from the daily log so edits, restores and undo never leave stale stars.
class DailyMissions {
  DailyMissions(Iterable<WaterEntry> entries, DateTime today, this.goal) {
    DateTime? first, last;
    for (final entry in entries) {
      final stamp = entry.time;
      if (stamp.year != today.year ||
          stamp.month != today.month ||
          stamp.day != today.day ||
          entry.countedMl <= 0) {
        continue;
      }
      if (first == null || stamp.isBefore(first)) first = stamp;
      if (last == null || stamp.isAfter(last)) last = stamp;
      total += entry.countedMl;
    }
    if (first != null && last != null) {
      spanMinutes = last.difference(first).inMinutes;
    }
  }
  final int goal;
  int total = 0, spanMinutes = 0;
  bool get started => total > 0;
  bool get spaced => spanMinutes >= 60;
  bool get reached => goal > 0 && total >= goal;
  int get stars => (started ? 1 : 0) + (spaced ? 1 : 0) + (reached ? 1 : 0);
}
