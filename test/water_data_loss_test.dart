import 'package:flutter_test/flutter_test.dart';
import 'package:hydrosen/data/settings_repository.dart';
import 'package:hydrosen/data/streak_repository.dart';
import 'package:hydrosen/data/water_repository.dart';
import 'package:hydrosen/domain/backup.dart';
import 'package:hydrosen/domain/badges.dart';
import 'package:hydrosen/domain/streak.dart';
import 'package:hydrosen/domain/water_entry.dart';
import 'package:hydrosen/domain/widget_snapshot.dart';
import 'package:hydrosen/services/widget_bridge.dart';
import 'package:hydrosen/features/backup/backup_service.dart';
import 'package:hydrosen/features/home/water_controller.dart';
import 'package:hydrosen/features/settings/settings_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Okuma/yazma istenince hata veren depo.
class _Flaky implements WaterRepository {
  _Flaky(List<WaterEntry> initial) : inner = InMemoryWaterRepository(initial);
  final InMemoryWaterRepository inner;
  bool failLoad = true;
  bool failSave = false;
  int saves = 0;

  @override
  Future<List<WaterEntry>> load() async {
    if (failLoad) throw StateError('okunamadı');
    return inner.load();
  }

  @override
  Future<void> save(List<WaterEntry> entries) async {
    if (failSave) throw StateError('yazılamadı');
    saves++;
    await inner.save(entries);
  }
}

class _Bridge implements WidgetBridge {
  final sent = <WidgetSnapshot>[];

  @override
  Future<void> update(WidgetSnapshot snapshot) async => sent.add(snapshot);
}

class _FlakyStreak extends InMemoryStreakRepository {
  _FlakyStreak(super.data);
  bool failLoad = true;

  @override
  Future<StreakData?> load() async {
    if (failLoad) throw StateError('okunamadı');
    return data;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final today = DateTime(2026, 11, 10, 14);
  List<WaterEntry> history([int n = 50]) => [
    for (var i = 1; i <= n; i++)
      WaterEntry(id: i, amountMl: 250, time: DateTime(2026, 11, 9, 8, i % 60)),
  ];
  WaterController make(
    WaterRepository repo, {
    StreakRepository? streak,
    int goal = 2000,
  }) => WaterController(
    repository: repo,
    goalMl: goal,
    now: () => today,
    streakRepository: streak,
  );

  test('okuma hatasından sonra ekleme geçmişi ezmez', () async {
    final repo = _Flaky(history());
    final c = make(repo);
    await c.load();
    expect(c.saveFailed, isTrue);
    expect(c.canRetrySave, isTrue);
    await c.add(200);
    expect((await repo.inner.load()).length, 50);
    expect(c.totalMl, 200);
    expect(c.saveFailed, isTrue);
    expect(c.canRetrySave, isTrue);
  });

  test('okuma düzelince geçmişle yeni kayıtlar birleşir', () async {
    final repo = _Flaky(history());
    final c = make(repo);
    await c.load();
    await c.add(200);
    repo.failLoad = false;
    await c.add(300);
    final stored = await repo.inner.load();
    expect(stored.length, 52);
    expect(stored.map((e) => e.id).toSet().length, 52);
    expect(c.allEntries.length, 52);
    expect(c.saveFailed, isFalse);
    expect(c.canRetrySave, isFalse);
  });

  test('Tekrar dene okuyup birleştirir, ikinci kez kopyalamaz', () async {
    final repo = _Flaky(history());
    final c = make(repo);
    await c.load();
    await c.add(200);
    await c.retrySave();
    expect((await repo.inner.load()).length, 50);
    repo.failLoad = false;
    await c.retrySave();
    await c.retrySave();
    expect((await repo.inner.load()).length, 51);
    expect(c.allEntries.length, 51);
    expect(c.saveFailed, isFalse);
  });

  test('okunamazken yapılan silme ve düzenleme korunur, geri al geçmişi silmez',
      () async {
    final repo = _Flaky(history());
    final c = make(repo);
    await c.load();
    await c.add(100);
    await c.add(200);
    final first = c.todayEntries.last.id;
    await c.update(first, amountMl: 150);
    await c.remove(c.todayEntries.first.id);
    repo.failLoad = false;
    await c.retrySave();
    var stored = await repo.inner.load();
    expect(stored.length, 51);
    expect(stored.last.amountMl, 150);
    // Geri al: yalnız son değişiklik (silme) döner.
    expect(await c.undo(), isTrue);
    stored = await repo.inner.load();
    expect(stored.length, 52);
  });

  test('yazma da başarısızsa kayıtlar bellekte birleşik kalır', () async {
    final repo = _Flaky(history());
    final c = make(repo);
    await c.load();
    await c.add(200);
    repo
      ..failLoad = false
      ..failSave = true;
    await c.retrySave();
    expect(c.allEntries.length, 51);
    expect(c.saveFailed, isTrue);
    expect(c.canRetrySave, isTrue);
  });

  test('yükleme bitmeden eklenen kayıt geçmişi ezmez', () async {
    final repo = _Flaky(history())..failLoad = false;
    final c = make(repo);
    final loading = c.load();
    final adding = c.add(200);
    await Future.wait([loading, adding]);
    expect((await repo.inner.load()).length, 51);
    expect(c.allEntries.length, 51);
  });

  test('sonradan okunan geçmiş kutlama oynatmaz', () async {
    final repo = _Flaky([WaterEntry(id: 1, amountMl: 2500, time: today)]);
    final c = make(repo);
    await c.load();
    await c.add(100);
    repo.failLoad = false;
    await c.retrySave();
    expect(c.totalMl, 2600);
    expect(c.celebrations, 0);
  });

  StreakData saved() => StreakData(
    start: DateTime(2026, 11, 1),
    through: DateTime(2026, 11, 7),
    goalDays: {for (var d = 1; d <= 7; d++) DateTime(2026, 11, d)},
    throughGoalMl: 2000,
    lastGoalMl: 2000,
    best: 7,
    badges: {Badges.firstEntryId: DateTime(2026, 11, 1)},
  );

  test('kayıtlar okunamazken seri boş listeyle yeniden yazılmaz', () async {
    final repo = _Flaky(history());
    final data = saved();
    final streak = InMemoryStreakRepository(data);
    final c = make(repo, streak: streak);
    await c.load();
    await c.add(200);
    await c.refresh();
    c.goalMl = 1500;
    await c.refresh();
    expect(streak.data, same(data));
    repo.failLoad = false;
    await c.retrySave();
    // 9 Kasım'ın 12500 ml'si artık görülüyor.
    expect(streak.data!.goalDays, contains(DateTime(2026, 11, 9)));
  });

  test('seri okunamazsa kayıtlı serinin üstüne yazılmaz', () async {
    final data = saved();
    final streak = _FlakyStreak(data);
    final c = make(InMemoryWaterRepository(), streak: streak);
    await c.load();
    await c.add(200);
    expect(streak.data, same(data));
    streak.failLoad = false;
    await c.add(100);
    expect(streak.data!.best, 7);
    expect(streak.data!.goalDays.length, 7);
  });

  Future<SettingsController> loadedSettings() async {
    SharedPreferences.setMockInitialValues({});
    final settings = SettingsController(
      repository: SharedPrefsSettingsRepository(),
    );
    await settings.load();
    return settings;
  }

  test('okunamazken yedek alınmaz; okuma düzelince tam yedek alınır', () async {
    final repo = _Flaky(history());
    final c = make(repo);
    await c.load();
    await c.add(200);
    final service = BackupService(water: c, settings: await loadedSettings());
    expect(() => service.export(), throwsStateError);
    await expectLater(service.exportAfterRead(), throwsStateError);
    repo.failLoad = false;
    final text = await service.exportAfterRead();
    expect(BackupCodec.decode(text).entries.length, 51);
    expect((await repo.inner.load()).length, 51);
    expect(c.saveFailed, isFalse);
  });

  test('seri okunamazken eksik serili yedek alınmaz', () async {
    final streak = _FlakyStreak(saved());
    final c = make(InMemoryWaterRepository(history()), streak: streak);
    await c.load();
    final service = BackupService(water: c, settings: await loadedSettings());
    await expectLater(service.exportAfterRead(), throwsStateError);
    streak.failLoad = false;
    final text = await service.exportAfterRead();
    expect(BackupCodec.decode(text).streak!.best, greaterThanOrEqualTo(7));
  });

  test('okunamazken telefon widgetına 0 yayınlanmaz', () async {
    final repo = _Flaky([WaterEntry(id: 1, amountMl: 750, time: today)]);
    final c = make(repo);
    final settings = await loadedSettings();
    final bridge = _Bridge();
    final publisher = WidgetSnapshotPublisher(
      water: c,
      settings: settings,
      bridge: bridge,
    );
    addTearDown(publisher.dispose);
    await c.load();
    await c.add(200);
    publisher.refresh();
    expect(bridge.sent, isEmpty);
    repo.failLoad = false;
    await c.retrySave();
    expect(bridge.sent.map((s) => s.todayMl), [950]);
  });

  test('okunamazken geri yükleme hiçbir şeyi değiştirmez', () async {
    SharedPreferences.setMockInitialValues({});
    final settings = SettingsController(
      repository: SharedPrefsSettingsRepository(),
    );
    await settings.load();
    final repo = _Flaky(history());
    final c = make(repo);
    await c.load();
    final service = BackupService(water: c, settings: settings);
    final backup = BackupData(entries: history(3));
    await expectLater(service.restore(backup), throwsException);
    expect((await repo.inner.load()).length, 50);
    repo.failLoad = false;
    await service.restore(backup);
    expect((await repo.inner.load()).length, 3);
  });
}
