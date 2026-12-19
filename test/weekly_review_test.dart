import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrosen/features/home/records_section.dart';
import 'package:hydrosen/app/app.dart';
import 'package:hydrosen/data/settings_repository.dart';
import 'package:hydrosen/data/water_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final start = DateTime(2024, 12, 30);
  final now = DateTime(2025, 1, 1, 14);
  final report = WeekReport(
    start,
    {
      start: 2100,
      DateTime(2025): 1500,
      DateTime(2025, 1, 2): 9999,
      DateTime(2024, 12, 23): 1900,
      DateTime(2024, 12, 26): 4000,
    },
    2000,
    now,
  );
  test('Only matching weekdays count across New Year', () {
    expect(report.values, [2100, 0, 1500, 0, 0, 0, 0]);
    expect(report.summary.average, 1200);
    expect(report.summary.hits, 1);
    expect(report.best, 0);
    expect(report.change, 1700);
    expect(WeekReport(start, {start: 1500}, 2000, now).change, isNull);
  });
  testWidgets('Animated total, replay, missing and future days', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 650);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: WeeklyReview(report: report, onClose: () {}),
      ),
    );
    expect(find.text('0,00 L'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('3,60 L'), findsOneWidget);
    expect(find.textContaining('1700 ml'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('review-day-1')));
    await tester.pump();
    expect(find.textContaining('Kayıt yok'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('review-day-4')));
    await tester.pump();
    expect(find.textContaining('Kayıt yok'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('review-replay')));
    await tester.pump();
    expect(find.text('0,00 L'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'From records, no data and reduced motion, close returns to records',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pumpWidget(
        HydroSenApp(
          repository: InMemoryWaterRepository(),
          settingsRepository: InMemorySettingsRepository(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kayıtlar'));
      await tester.pumpAndSettle();
      final open = find.byKey(const ValueKey('weekly-review-open'));
      await tester.ensureVisible(open);
      await tester.tap(open);
      await tester.pumpAndSettle();
      expect(find.textContaining('Bu hafta kayıt yok'), findsOneWidget);
      expect(find.byKey(const ValueKey('review-replay')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('review-close')));
      await tester.pumpAndSettle();
      expect(open, findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
