import 'water_entry.dart';

/// A local snapshot shared by the foreground and scheduled reminder plans.
class DrinkingHabits {
  DrinkingHabits._(this.minutes, this.days);
  final List<int> minutes;
  final List<int> days;
  static const requiredDays = 3;
  static const historyDays = 14;
  static int period(int hour) => hour < 12
      ? 0
      : hour < 18
      ? 1
      : 2;

  int after(DateTime anchor) => minutes[period(anchor.hour)];

  static int _median(List<int> values) {
    values.sort();
    final mid = values.length ~/ 2;
    return (values[mid] + values[(values.length - 1) ~/ 2]) ~/ 2;
  }

  static DrinkingHabits learn(
    Iterable<WaterEntry> entries,
    DateTime now, {
    required int start,
    required int end,
    required int minimum,
  }) {
    final today = DateTime(now.year, now.month, now.day);
    final from = DateTime(now.year, now.month, now.day - historyDays);
    final dates = <DateTime, List<int>>{};
    for (final entry in entries) {
      final time = entry.time.toLocal();
      if (time.isBefore(from) ||
          !time.isBefore(today) ||
          entry.countedMl <= 0) {
        continue;
      }
      final minute = time.hour * 60 + time.minute;
      if (minute < start || minute >= end) continue;
      (dates[DateTime(time.year, time.month, time.day)] ??= []).add(minute);
    }
    final samples = List.generate(3, (_) => <int>[]);
    for (final times in dates.values) {
      times.sort();
      final gaps = List.generate(3, (_) => <int>[]);
      for (var i = 1; i < times.length; i++) {
        final previous = times[i - 1];
        final gap = times[i] - previous;
        // Ignore grouped entries and long breaks with missing records.
        if (gap >= 15 && gap <= 240) gaps[period(previous ~/ 60)].add(gap);
      }
      for (var i = 0; i < 3; i++) {
        if (gaps[i].isNotEmpty) samples[i].add(_median(gaps[i]));
      }
    }
    // One vote per day. Give the user ten extra minutes to drink first.
    int interval(List<int> sample) {
      if (sample.length < requiredDays) return minimum;
      final learned = ((_median(sample) + 10) / 5).round() * 5;
      return learned >= end - start ? minimum : learned.clamp(minimum, 180);
    }

    return DrinkingHabits._(samples.map(interval).toList(), [
      for (final s in samples) s.length,
    ]);
  }
}
