import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrosen/data/settings_repository.dart';
import 'package:hydrosen/data/water_repository.dart';
import 'package:hydrosen/domain/accessory.dart';
import 'package:hydrosen/domain/app_settings.dart';
import 'package:hydrosen/domain/backup.dart';
import 'package:hydrosen/domain/badges.dart';
import 'package:hydrosen/features/home/accessory_wardrobe.dart';
import 'package:hydrosen/features/badges/badge_popup.dart';
import 'package:hydrosen/features/home/water_controller.dart';
import 'package:hydrosen/features/settings/settings_controller.dart';
import 'package:hydrosen/features/thermos/thermos_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FailingRepository extends InMemorySettingsRepository {
  @override
  Future<void> save(AppSettings settings) async => throw StateError('offline');
}

void main() {
  test('Kayıt hatasında önceki görünüm korunur', () async {
    final c = SettingsController(repository: _FailingRepository());
    await c.load();
    expect(
      await c.equip(Accessory.bow, {Badges.firstEntryId: DateTime(2026)}),
      isFalse,
    );
    expect(c.settings.accessories, isEmpty);
    expect(c.saveFailed, isTrue);
  });

  testWidgets('Kutlamada yalnızca ilgili aksesuar duyurulur', (tester) async {
    for (final item in Accessory.values) {
      await tester.pumpWidget(
        MaterialApp(
          home: NewBadgeCelebration(
            progress: .6,
            badge: Badges.byId(item.badgeId)!,
          ),
        ),
      );
      expect(find.text('${item.tr} açıldı!'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  test('Rozetler doğru aksesuarı açar ve kilitli seçim geri yüklenmez', () {
    expect(Accessory.values.map((a) => a.badgeId), [
      Badges.firstEntryId,
      Badges.firstGoalId,
      's3',
      's7',
      's15',
    ]);
    for (final item in Accessory.values) {
      expect(Badges.byId(item.badgeId), isNotNull);
      final settings = AppSettings(accessories: {'panda': item.name});
      expect(settings.accessoryFor('panda', {}), isNull);
      expect(
        settings.accessoryFor('panda', {item.badgeId: DateTime(2026)}),
        item,
      );
    }
    expect(
      AppSettings.sanitizeAccessories({
        'panda': 'unknown',
        'xxx': 'bow',
        'kedi': 1,
      }),
      isEmpty,
    );
  });
  test('Seçimler tema bazında kaydedilir, yedeklenir ve çıkarılır', () async {
    SharedPreferences.setMockInitialValues({});
    final repo = SharedPrefsSettingsRepository();
    final c = SettingsController(repository: repo);
    await c.load();
    expect(c.settings.accessories, isEmpty);
    final earned = {Badges.firstEntryId: DateTime(2026), 's3': DateTime(2026)};
    await c.setTheme(ThermosTheme.byId('panda'));
    expect(await c.equip(Accessory.bow, earned), isTrue);
    expect(await c.equip(Accessory.gem, earned), isFalse);
    await c.setTheme(ThermosTheme.byId('kedi'));
    await c.equip(Accessory.leaf, earned);
    final loaded = await repo.load();
    expect(loaded.accessories, {'panda': 'bow', 'kedi': 'leaf'});
    final backup = BackupCodec.encode(
      BackupData(entries: const [], settings: loaded),
    );
    expect(
      BackupCodec.decode(backup).settings!.accessories,
      loaded.accessories,
    );
    await c.equip(null, earned);
    expect((await repo.load()).accessories, {'panda': 'bow'});
  });
  testWidgets('İlk kayıtla papyon takılır, kilitli kristal sadece denenir', (
    tester,
  ) async {
    final c = SettingsController(repository: InMemorySettingsRepository());
    await c.load();
    final w = WaterController(repository: InMemoryWaterRepository());
    await w.load();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AccessoryTile(settings: c, water: w),
        ),
      ),
    );
    expect(find.text('0 / 5 açıldı'), findsOneWidget);
    await w.add(200);
    await tester.pump();
    expect(find.text('1 / 5 açıldı'), findsOneWidget);
    Future<void> tap(Finder f) async {
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    await tap(find.text('Aksesuarlar'));
    await tap(find.bySemanticsLabel('Buz kristali'));
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Kilitli'))
          .onPressed,
      isNull,
    );
    await tap(find.bySemanticsLabel('Mercan papyon'));
    await tap(find.text('Tak'));
    expect(c.settings.accessories[c.theme.id], 'bow');
    await tap(find.text('Aksesuarlar'));
    await tap(find.byIcon(Icons.block_rounded));
    await tap(find.text('Çıkar'));
    expect(c.settings.accessories, isEmpty);
  });
}
