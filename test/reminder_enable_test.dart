import 'package:flutter_test/flutter_test.dart';
import 'package:hydrosen/domain/backup.dart';
import 'package:hydrosen/features/home/reminder_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hydrosen/domain/reminder_planner.dart';
import 'package:hydrosen/domain/reminder_schedule.dart';

DateTime t(int h, int m, [int dayOffset = 0]) =>
    DateTime(2026, 12, 4 + dayOffset, h, m);

ReminderPlanner planner(DateTime enabledAt, {int interval = 60}) =>
    ReminderPlanner(intervalMinutes: interval, enabledAt: enabledAt);

void main() {
  group('Hatırlatıcı açıldığı andan sayar', () {
    test('10:20 açılır, 60 dk -> ilk hatırlatma 11:20 (hemen değil)', () {
      final now = t(10, 20);
      final plan = planner(now).plan(now: now);
      expect(plan.at, t(11, 20));
      expect(plan.isDue(now), isFalse);
      expect(plan.quiet, isNull);
    });

    test('10:20 açılır, 90 dk aralık -> 11:50', () {
      final now = t(10, 20);
      expect(planner(now, interval: 90).plan(now: now).at, t(11, 50));
    });

    test('21:50 açılır -> ilk hatırlatma bugün 22:50 (bitişten sonra ama 23:00 öncesi)', () {
      final now = t(21, 50);
      final plan = planner(now).plan(now: now);
      expect(plan.at, t(22, 50));
      expect(plan.quiet, isNull);
    });

    test('22:30 açılır -> 23:30 uyku saatine denk gelir, yarın 09:00', () {
      final now = t(22, 30);
      final plan = planner(now).plan(now: now);
      expect(plan.at, t(9, 0, 1));
      expect(plan.quiet, ReminderQuiet.endOfDay);
    });

    test('23:30 açılır -> yarın sabah başlangıç + aralık (09:00)', () {
      final now = t(23, 30);
      final plan = planner(now).plan(now: now);
      expect(plan.at, t(9, 0, 1));
      expect(plan.quiet, ReminderQuiet.endOfDay);
    });

    test('06:00 açılır -> bugün 09:00 (başlangıç + aralık)', () {
      final now = t(6, 0);
      final plan = planner(now).plan(now: now);
      expect(plan.at, t(9, 0));
      expect(plan.quiet, isNull);
    });

    test('önceki günde açılmışsa eski kural (başlangıçtan sayar)', () {
      final p = ReminderPlanner(enabledAt: t(10, 0, -1));
      final now = t(10, 20);
      expect(p.plan(now: now).at, t(9, 0));
    });

    test('açıldıktan sonra su içilirse anchor son içme olur', () {
      final p = planner(t(10, 20));
      final plan = p.plan(now: t(10, 40), lastDrink: t(10, 40));
      expect(plan.at, t(11, 40));
    });

    test('ilk hatırlatmadan sonra uzatma yok: bitiş 22:00 geçerli', () {
      final p = planner(t(21, 50));
      final state = ReminderDayState(
        day: t(0, 0),
        sent: 1,
        lastNormalAt: t(22, 50),
      );
      final plan = p.plan(now: t(22, 51), state: state);
      expect(plan.at, t(9, 0, 1));
    });

    test('zamanlayıcı listesi: açılışta anında "due" kurulmaz', () {
      final now = t(21, 30);
      final items = ReminderScheduleBuilder.build(
        planner: planner(now),
        now: now,
      );
      expect(items.first.at, t(22, 30));
      expect(
        items.first.at.isAfter(now.add(const Duration(minutes: 30))),
        isTrue,
      );
      // 22:30'dan sonra bir sonraki yarın sabah.
      expect(items[1].at.day, 5);
    });
  });

  group('ReminderController açılış anı', () {
    test('21:30 açılır: banner hemen çıkmaz, sonraki 22:30; kalıcı', () async {
      SharedPreferences.setMockInitialValues({});
      var now = DateTime(2026, 12, 4, 21, 30);
      var banners = 0;
      final c = ReminderController(onDue: () => banners++, now: () => now);
      await c.load();
      await c.configure(active: true);
      c.checkDue();
      expect(banners, 0);
      expect(c.enabledAt, now);
      expect(c.plan.at, DateTime(2026, 12, 4, 22, 30));
      c.dispose();

      final again = ReminderController(onDue: () {}, now: () => now);
      await again.load();
      expect(again.enabledAt, now);
      await again.configure(active: false);
      expect(again.enabledAt, isNull);
      again.dispose();
    });

    test('yedek: enabledAt gidiş dönüş, eski yedekte yok', () {
      final r = ReminderSettings(
        enabled: true,
        enabledAt: DateTime(2026, 12, 4, 10, 20),
      );
      final decoded = BackupCodec.decode(
        BackupCodec.encode(BackupData(entries: const [], reminder: r)),
      );
      expect(decoded.reminder!.enabledAt, DateTime(2026, 12, 4, 10, 20));
      final old = BackupCodec.encode(
        const BackupData(
          entries: [],
          reminder: ReminderSettings(enabled: true),
        ),
      );
      expect(BackupCodec.decode(old).reminder!.enabledAt, isNull);
    });
  });
}
