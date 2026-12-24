import 'package:flutter_test/flutter_test.dart';
import 'package:hydrosen/l10n/l10n.dart';
import 'package:hydrosen/features/home/reminder_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hydrosen/domain/reminder_messages.dart';
import 'package:hydrosen/domain/reminder_planner.dart';
import 'package:hydrosen/domain/reminder_schedule.dart';
import 'package:hydrosen/features/reminder/reminder_notifier.dart'
    show ReminderPermission;
import 'package:hydrosen/services/notification_backend.dart';
import 'package:hydrosen/services/reminder_scheduler.dart';

/// Eklenti yerine geçen sahte arka uç: yapılan çağrıları kaydeder.
class FakeBackend implements NotificationBackend {
  FakeBackend({this.granted = true, this.isSupported = true});

  bool granted;
  final bool isSupported;
  final calls = <String>[];
  final scheduled = <({int id, DateTime at, String title, String body})>[];
  int permissionRequests = 0;

  @override
  bool get supported => isSupported;

  @override
  Future<ReminderPermission> permission() async =>
      granted ? ReminderPermission.granted : ReminderPermission.denied;

  @override
  Future<ReminderPermission> requestPermission() async {
    permissionRequests++;
    return permission();
  }

  @override
  Future<void> cancelAll() async {
    calls.add('cancelAll');
    scheduled.clear();
  }

  @override
  Future<void> schedule({
    required int id,
    required DateTime at,
    required String title,
    required String body,
    String? channelName,
    String? channelDescription,
  }) async {
    calls.add('schedule');
    scheduled.add((id: id, at: at, title: title, body: body));
  }
}

String _hm(DateTime t) =>
    '${t.day}.${t.hour.toString().padLeft(2, '0')}:'
    '${t.minute.toString().padLeft(2, '0')}';

List<String> _times(List<PlannedReminder> l) => [for (final r in l) _hm(r.at)];

void main() {
  // 1 Ocak 2027 (cuma), saat dilimsiz yerel zaman.
  DateTime at(int hour, [int minute = 0, int day = 1]) =>
      DateTime(2027, 1, day, hour, minute);

  group('ReminderScheduleBuilder', () {
    test('varsayılan ayar: 7 gün, günde 8, güne yayılmış', () {
      final list = ReminderScheduleBuilder.build(
        planner: const ReminderPlanner(),
        now: at(7),
      );
      // 13 normal zaman üst sınıra sığmaz: 8'i pencereye yayılır.
      expect(_times(list).take(8), [
        '1.09:00',
        '1.11:00',
        '1.13:00',
        '1.15:00',
        '1.17:00',
        '1.18:00',
        '1.20:00',
        '1.21:00',
      ]);
      expect(list.length, 56);
      expect(_times(list)[8], '2.09:00');
      for (var d = 1; d <= 7; d++) {
        expect(list.where((r) => r.at.day == d).length, 8);
      }
      expect([for (final r in list) r.id], List.generate(56, (i) => i + 1));
    });

    test('tür ve gün içi sıra: hak artıyorsa normal, yumuşak, normal', () {
      final list = ReminderScheduleBuilder.build(
        planner: const ReminderPlanner(intervalMinutes: 120),
        now: at(7),
      );
      expect(list[0].kind, ReminderKind.normal);
      expect(list[1].kind, ReminderKind.retry);
      expect(list[2].kind, ReminderKind.normal);
      expect([for (final r in list.take(4)) r.index], [0, 1, 2, 3]);
      // Yarın sıra yeniden 0'dan başlar.
      expect(list[8].index, 0);
    });

    test(
      'uyanık saatlere uyar: hiçbiri başlangıçtan önce/bitişten sonra değil',
      () {
        const planner = ReminderPlanner(
          startMinute: 9 * 60,
          endMinute: 18 * 60,
          intervalMinutes: 120,
          dailyCap: 12,
        );
        final list = ReminderScheduleBuilder.build(
          planner: planner,
          now: at(6),
        );
        expect(list, isNotEmpty);
        for (final r in list) {
          final minute = r.at.hour * 60 + r.at.minute;
          expect(minute, greaterThanOrEqualTo(9 * 60), reason: '$r');
          expect(minute, lessThan(18 * 60), reason: '$r');
        }
        expect(_times(list).first, '1.11:00');
      },
    );

    test('sıklık: 3 saatte bir, yumuşak tekrar sıklıktan kısa', () {
      final list = ReminderScheduleBuilder.build(
        planner: const ReminderPlanner(
          intervalMinutes: 180,
          dailyCap: ReminderPlanner.maxDailyCap,
        ),
        now: at(7),
      );
      final today = _times(list).where((t) => t.startsWith('1.')).toList();
      expect(today, [
        '1.11:00',
        '1.11:30',
        '1.14:00',
        '1.14:30',
        '1.17:00',
        '1.17:30',
        '1.20:00',
        '1.20:30',
      ]);
    });

    test('son içme aralığı sıfırlar: sayaç içme anından başlar', () {
      final list = ReminderScheduleBuilder.build(
        planner: const ReminderPlanner(),
        now: at(10, 20),
        lastDrink: at(10, 15),
      );
      expect(_times(list).first, '1.11:15');
      expect(list.first.kind, ReminderKind.normal);
      // İçmeden önceki 11:00 hatırlatması artık yok.
      expect(_times(list).contains('1.11:00'), isFalse);
    });

    test('günlük üst sınır: 3 ise bugün 3, yarın 3', () {
      final list = ReminderScheduleBuilder.build(
        planner: const ReminderPlanner(dailyCap: 3),
        now: at(7),
      );
      expect(list.where((r) => r.at.day == 1).length, 3);
      expect(list.where((r) => r.at.day == 2).length, 3);
    });

    test('bugünkü sayaç hesaba katılır: kalan hak kadar kurulur', () {
      final list = ReminderScheduleBuilder.build(
        planner: const ReminderPlanner(dailyCap: 5),
        now: at(12),
        state: ReminderDayState(day: at(0), sent: 4),
      );
      expect(list.where((r) => r.at.day == 1).length, 1);
    });

    test('hedefe ulaşıldıysa bugün sessiz, yarın normal başlar', () {
      final list = ReminderScheduleBuilder.build(
        planner: const ReminderPlanner(),
        now: at(15),
        goalReached: true,
      );
      expect(list, isNotEmpty);
      expect(list.every((r) => r.at.day >= 2), isTrue);
      expect(_times(list).first, '2.09:00');
    });

    test('hedefe ulaşınca sus kapalıysa hedef bitse de hatırlatır', () {
      final list = ReminderScheduleBuilder.build(
        planner: const ReminderPlanner(stopAtGoal: false),
        now: at(15),
        goalReached: true,
        lastDrink: at(14, 50),
      );
      expect(_times(list).first, '1.15:50');
    });

    test('gün bittiyse (bitişten sonra) yalnız yarın', () {
      final list = ReminderScheduleBuilder.build(
        planner: const ReminderPlanner(),
        now: at(23),
      );
      expect(_times(list).first, '2.09:00');
      expect(list.every((r) => r.at.day >= 2), isTrue);
    });

    test('geçersiz uyanık saat: hiç hatırlatma yok', () {
      final list = ReminderScheduleBuilder.build(
        planner: const ReminderPlanner(startMinute: 600, endMinute: 610),
        now: at(7),
      );
      expect(list, isEmpty);
    });

    test('zamanı gelmiş hatırlatma hemen (5 sn sonra) kurulur', () {
      final now = at(10, 5);
      final list = ReminderScheduleBuilder.build(
        planner: const ReminderPlanner(),
        now: now,
        lastDrink: at(9),
      );
      // Normalde 10:00'da gelecekti; şimdi 10:05.
      expect(list.first.at, now.add(ReminderScheduleBuilder.dueDelay));
      expect(list.first.at.isAfter(now), isTrue);
      // Sonrakiler gecikmiş zamandan değil, kurulan andan sayılır.
      expect(list[1].at.isAfter(list.first.at), isTrue);
    });

    test('hiçbir hatırlatma geçmişte ya da sıra dışı değil', () {
      final now = at(13, 17);
      final list = ReminderScheduleBuilder.build(
        planner: const ReminderPlanner(dailyCap: 12, intervalMinutes: 30),
        now: now,
        lastDrink: at(13, 0),
      );
      for (var i = 0; i < list.length; i++) {
        expect(list[i].at.isAfter(now), isTrue, reason: '${list[i]}');
        if (i > 0) {
          expect(list[i].at.isAfter(list[i - 1].at), isTrue);
        }
      }
      expect(list.length, lessThanOrEqualTo(ReminderScheduleBuilder.maxItems));
    });
  });

  group('ufuk ve güne yayma', () {
    List<String> day(List<PlannedReminder> l, int d) => [
      for (final r in l)
        if (r.at.day == d) _hm(r.at).split('.').last,
    ];

    test('30 dk: 7 gün, günde 8, uyanık saatlerin sonuna kadar', () {
      final list = ReminderScheduleBuilder.build(
        planner: const ReminderPlanner(intervalMinutes: 30),
        now: at(9),
      );
      expect(list.length, 56);
      expect({for (final r in list) r.at.day}, {1, 2, 3, 4, 5, 6, 7});
      expect(day(list, 1), [
        '09:00',
        '11:00',
        '13:00',
        '14:30',
        '16:30',
        '18:00',
        '20:00',
        '21:30',
      ]);
      expect(day(list, 7), [
        '08:30',
        '10:30',
        '12:30',
        '14:30',
        '16:30',
        '18:00',
        '20:00',
        '21:30',
      ]);
    });

    test('2 saat: tüm normaller kalır, boş hak yumuşak tekrara gider', () {
      final list = ReminderScheduleBuilder.build(
        planner: const ReminderPlanner(intervalMinutes: 120),
        now: at(9),
      );
      expect(list.length, 56);
      expect(day(list, 7), [
        '10:00',
        '10:30',
        '12:00',
        '12:30',
        '14:00',
        '16:00',
        '18:00',
        '20:00',
      ]);
    });

    test('her ayarda iOS sınırının altında ve 7 gün dolu', () {
      for (final interval in ReminderPlanner.intervals) {
        for (var cap = 3; cap <= 12; cap++) {
          final list = ReminderScheduleBuilder.build(
            planner: ReminderPlanner(intervalMinutes: interval, dailyCap: cap),
            now: at(6),
          );
          final reason = '$interval dk, sınır $cap';
          expect(list.length, lessThanOrEqualTo(60), reason: reason);
          expect({for (final r in list) r.at.day}.length, 7, reason: reason);
          expect({for (final r in list) r.id}.length, list.length);
        }
      }
    });

    test('gün içinde uygulama açılıp sayılsa da akşam boş kalmaz', () async {
      SharedPreferences.setMockInitialValues({});
      var now = at(7);
      final c = ReminderController(onDue: () {}, now: () => now);
      await c.load();
      await c.configure(active: true, interval: 30);
      now = at(13, 5);
      c.catchUp();
      final list = ReminderScheduleBuilder.build(
        planner: c.planner,
        now: now,
        state: c.dayState,
      );
      expect(day(list, 1).last, '21:30');
      c.dispose();
    });
  });

  _catchUpTests();

  group('ReminderScheduler (sahte eklenti)', () {
    String body(PlannedReminder item) => ReminderMessages.atTime(
      at: item.at,
      l10n: trL10n,
      themeId: 'kurt',
      name: 'Kurt',
      kind: item.kind,
      index: item.index,
    );

    test('açıkken önce siler, sonra planı eklentiye kurar', () async {
      final backend = FakeBackend();
      final s = ReminderScheduler(backend);
      final list = await s.sync(
        enabled: true,
        planner: const ReminderPlanner(dailyCap: 3),
        now: at(7),
        bodyFor: body,
      );
      expect(backend.calls.first, 'cancelAll');
      expect(backend.scheduled.length, 21);
      expect(list.length, 21);
      expect(
        [for (final x in backend.scheduled) x.at],
        [for (final r in list) r.at],
      );
      expect(backend.scheduled.every((x) => x.title == 'HydroSen'), isTrue);
      // Metin, karakterin "susadı" cümlesidir ve mataranın adını taşır.
      expect(backend.scheduled.first.body, body(list.first));
      expect(backend.scheduled.first.body, contains('Kurt'));
      expect(backend.scheduled[1].body, body(list[1]));
    });

    test(
      'su içilince yeniden kurulur: eski liste gider, yenisi gelir',
      () async {
        final backend = FakeBackend();
        final s = ReminderScheduler(backend);
        const planner = ReminderPlanner(dailyCap: 3);
        await s.sync(
          enabled: true,
          planner: planner,
          now: at(7),
          bodyFor: body,
        );
        final before = [for (final x in backend.scheduled) x.at];
        await s.sync(
          enabled: true,
          planner: planner,
          now: at(9, 10),
          lastDrink: at(9, 10),
          bodyFor: body,
        );
        expect(backend.calls.where((c) => c == 'cancelAll').length, 2);
        final after = [for (final x in backend.scheduled) x.at];
        expect(after.first, at(10, 10));
        expect(after, isNot(before));
        expect(
          backend.scheduled.map((x) => x.id),
          List.generate(21, (i) => i + 1),
        );
      },
    );

    test('kapalıysa yalnız siler', () async {
      final backend = FakeBackend();
      final s = ReminderScheduler(backend);
      final list = await s.sync(
        enabled: false,
        planner: const ReminderPlanner(),
        now: at(7),
        bodyFor: body,
      );
      expect(list, isEmpty);
      expect(backend.calls, ['cancelAll']);
      expect(backend.scheduled, isEmpty);
    });

    test('izin yoksa hiçbir şey kurulmaz', () async {
      final backend = FakeBackend(granted: false);
      final s = ReminderScheduler(backend);
      final list = await s.sync(
        enabled: true,
        planner: const ReminderPlanner(),
        now: at(7),
        bodyFor: body,
      );
      expect(list, isEmpty);
      expect(backend.scheduled, isEmpty);
    });

    test('destek yoksa (web/test) eklentiye hiç dokunmaz', () async {
      final backend = FakeBackend(isSupported: false);
      final s = ReminderScheduler(backend);
      expect(s.supported, isFalse);
      await s.sync(
        enabled: true,
        planner: const ReminderPlanner(),
        now: at(7),
        bodyFor: body,
      );
      await s.cancelAll();
      expect(await s.requestPermission(), ReminderPermission.unsupported);
      expect(backend.calls, isEmpty);
      expect(backend.permissionRequests, 0);
      expect(ReminderScheduler.none().supported, isFalse);
    });

    test('izin isteği eklentiye iletilir', () async {
      final backend = FakeBackend(granted: false);
      final s = ReminderScheduler(backend);
      expect(await s.requestPermission(), ReminderPermission.denied);
      backend.granted = true;
      expect(await s.requestPermission(), ReminderPermission.granted);
      expect(backend.permissionRequests, 2);
    });

    test(
      'eklenti hata verse de servis çökmez, sonraki kurulum çalışır',
      () async {
        final backend = _FlakyBackend();
        final s = ReminderScheduler(backend);
        await s.sync(
          enabled: true,
          planner: const ReminderPlanner(dailyCap: 3),
          now: at(7),
          bodyFor: body,
        );
        backend.fail = false;
        final list = await s.sync(
          enabled: true,
          planner: const ReminderPlanner(dailyCap: 3),
          now: at(7),
          bodyFor: body,
        );
        expect(list.length, 21);
      },
    );
  });
}

void _catchUpTests() {
  group('ReminderController.catchUp (arka planda gelen bildirimler)', () {
    test('kaçan hatırlatmalar banner göstermeden sayılır', () async {
      SharedPreferences.setMockInitialValues({});
      var now = DateTime(2027, 1, 1, 8, 30);
      var banners = 0;
      final c = ReminderController(onDue: () => banners++, now: () => now);
      await c.load();
      await c.configure(active: true);
      // Açılış 08:30: 09:30 ve 11:30 sistem bildirimiyle geldi (sayım açılış
      // anından başlar, kalan hak güne yayılır).
      now = DateTime(2027, 1, 1, 11, 35);
      expect(c.catchUp(), 2);
      expect(c.sentToday, 2);
      expect(banners, 0);
      expect(c.plan.at, DateTime(2027, 1, 1, 13, 30));
      expect(c.catchUp(), 0);
      c.dispose();
    });

    test('paused iken zamanlayıcı banner göstermez', () async {
      SharedPreferences.setMockInitialValues({});
      var now = DateTime(2027, 1, 1, 8, 30);
      var banners = 0;
      final c = ReminderController(onDue: () => banners++, now: () => now);
      await c.load();
      await c.configure(active: true);
      now = DateTime(2027, 1, 1, 9, 40);
      c.paused = true;
      c.checkDue();
      expect(banners, 0);
      c.paused = false;
      c.checkDue();
      expect(banners, 1);
      c.dispose();
    });
  });
}

class _FlakyBackend extends FakeBackend {
  bool fail = true;

  @override
  Future<void> cancelAll() async {
    if (fail) throw StateError('eklenti hatası');
    await super.cancelAll();
  }
}
