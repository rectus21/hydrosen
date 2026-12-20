import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrosen/data/settings_repository.dart';
import 'package:hydrosen/domain/occasion.dart';
import 'package:hydrosen/domain/backup.dart';
import 'package:hydrosen/features/home/occasion_picker.dart';
import 'package:hydrosen/features/home/occasion_scene.dart';
import 'package:hydrosen/features/settings/settings_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('Takvim, geçişler ve doğum günü önceliği', () {
    const settings = OccasionSettings();
    for (final pair in {
      101: Occasion.newYear,
      1231: Occasion.newYear,
      301: Occasion.spring,
      601: Occasion.summer,
      901: Occasion.autumn,
      1201: Occasion.winter,
    }.entries) {
      expect(
        settings.on(DateTime(2026, pair.key ~/ 100, pair.key % 100)),
        pair.value,
      );
    }
    expect(settings.on(DateTime(2027, 1, 2)), isNull);
    expect(
      const OccasionSettings(birthday: 101).on(DateTime(2027, 1, 1)),
      Occasion.birthday,
    );
    expect(
      const OccasionSettings(
        mode: Occasion.off,
        birthday: 101,
      ).on(DateTime(2027, 1, 1)),
      isNull,
    );
    const leap = OccasionSettings(birthday: 229);
    expect(leap.on(DateTime(2027, 2, 28)), Occasion.birthday);
    expect(leap.on(DateTime(2028, 2, 28)), isNull);
    expect(leap.on(DateTime(2028, 2, 29)), Occasion.birthday);
    expect(OccasionSettings.decode({'birthday': 230, 'mode': 'x'}).birthday, 0);
  });
  test('Mevcut ayarlar ve yedek korunur', () async {
    SharedPreferences.setMockInitialValues({});
    final repo = SharedPrefsSettingsRepository();
    final c = SettingsController(repository: repo);
    addTearDown(c.dispose);
    await c.load();
    final theme = c.theme;
    expect(c.settings.occasions.mode, Occasion.auto);
    await c.setOccasions(
      const OccasionSettings(mode: Occasion.spring, birthday: 319),
    );
    final loaded = await repo.load();
    expect(loaded.theme, theme);
    expect(loaded.occasions.mode, Occasion.spring);
    final back = BackupCodec.decode(
      BackupCodec.encode(BackupData(entries: const [], settings: loaded)),
    );
    expect(back.settings!.occasions.birthday, 319);
    await c.setOccasions(const OccasionSettings());
    expect((await repo.load()).occasions.birthday, 0);
  });
  testWidgets('Önizleme, iptal ve kaydetme', (tester) async {
    final c = SettingsController(repository: InMemorySettingsRepository());
    addTearDown(c.dispose);
    await c.load();
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: OccasionTile(settings: c)),
      ),
    );
    Future<void> tap(Finder f) async {
      await tester.ensureVisible(f);
      await tester.pump();
      await tester.tap(f);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }

    await tap(find.text('Özel günler'));
    for (final event in Occasion.values.skip(2)) {
      await tap(find.byKey(ValueKey(event)));
      expect(
        tester.widget<OccasionScene>(find.byType(OccasionScene)).event,
        event,
      );
      expect(tester.takeException(), isNull);
    }
    await tap(find.byIcon(Icons.close_rounded));
    expect(c.settings.occasions.mode, Occasion.auto);
    await tap(find.text('Özel günler'));
    await tap(find.text('Doğum günümü ekle'));
    await tap(find.text('Kaydet'));
    expect(c.settings.occasions.birthday, greaterThan(0));
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets('Hareketi azalt ayarında efekt sabittir', (tester) async {
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: OccasionScene(Occasion.winter),
      ),
    );
    await tester.pump();
    expect(tester.binding.transientCallbackCount, 0);
  });
}
