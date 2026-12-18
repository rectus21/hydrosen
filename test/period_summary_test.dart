import 'package:flutter_test/flutter_test.dart';
import 'package:hydrosen/features/home/records_section.dart';

void main() {
  final days = List.generate(7, (i) => DateTime(2024, 2, 26 + i));

  test('Includes empty days and today but excludes future days', () {
    final summary = PeriodSummary(
      days,
      {days[0]: 2000, days[2]: 1500, days[3]: 2500, days[4]: 3000},
      2000,
      DateTime(2024, 2, 29, 12),
    );
    expect(summary.elapsed, 4);
    expect(summary.total, 6000);
    expect(summary.average, 1500);
    expect(summary.hits, 2);
  });

  test('Empty past week has no goal hits or water', () {
    final summary = PeriodSummary(days, {}, 2000, DateTime(2024, 4));
    expect(summary.elapsed, 7);
    expect(summary.hits, 0);
    expect(summary.average, 0);
  });
}
