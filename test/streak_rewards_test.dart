import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrosen/domain/badges.dart';
import 'package:hydrosen/domain/streak.dart';
import 'package:hydrosen/features/badges/streak_rewards.dart';
import 'package:hydrosen/features/thermos/thermos_theme.dart';

void main() {
  testWidgets(
    'Previewing locked frames preserves the highest earned frame after a reset',
    (tester) async {
      tester.view.physicalSize = const Size(360, 760);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final earned = {
        for (final b in Badges.all.take(4)) b.id: DateTime(2026, 1, 7),
      };
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StreakRewards(
              theme: ThermosTheme.byId('panda'),
              status: const StreakStatus(
                current: 0,
                best: 10,
                rights: 0,
                todayDone: false,
                goalDaysTotal: 10,
                protectedDays: {},
                yesterdayProtected: false,
              ),
              earned: earned,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('15 gün kaldı'), findsOneWidget);
      Future<void> open() async {
        await tester.tap(find.byKey(const ValueKey('streak-rewards')));
        await tester.pumpAndSettle();
        expect(find.text('7 gün · Kazanıldı'), findsOneWidget);
      }

      await open();
      await tester.tap(find.byKey(const ValueKey('frame-s365')));
      await tester.pumpAndSettle();
      expect(find.text('365 gün · Önizleme'), findsOneWidget);
      await tester.tap(find.byType(CloseButton));
      await tester.pumpAndSettle();
      await open();
      expect(earned.containsKey('s365'), isFalse);
    },
  );
}
