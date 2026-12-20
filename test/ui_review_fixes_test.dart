import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrosen/app/app.dart';
import 'package:hydrosen/app/app_look.dart';
import 'package:hydrosen/app/hydro_toast.dart';
import 'package:hydrosen/data/settings_repository.dart';
import 'package:hydrosen/data/water_repository.dart';
import 'package:hydrosen/domain/app_settings.dart';
import 'package:hydrosen/domain/drink_type.dart';
import 'package:hydrosen/domain/water_entry.dart';
import 'package:hydrosen/features/home/records_section.dart' show pastBarColor;
import 'package:hydrosen/features/home/reminder_controller.dart';
import 'package:hydrosen/features/home/water_controller.dart';
import 'package:hydrosen/features/reminder/reminder_section.dart';
import 'package:hydrosen/features/thermos/thermos_painter.dart';
import 'package:hydrosen/features/thermos/thermos_theme.dart';
import 'package:hydrosen/l10n/l10n.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Son kaydedilen listeyi tutan depo (geri alma sonrası kalıcı durumu sınar).
class _SpyRepo implements WaterRepository {
  _SpyRepo(this.saved);
  List<WaterEntry> saved;

  @override
  Future<List<WaterEntry>> load() async => [...saved];

  @override
  Future<void> save(List<WaterEntry> entries) async => saved = [...entries];
}

Color _lightest(Color panel) => AppLook.lightestPanel(panel);
Color _darkest(Color panel) => Color.lerp(panel, Colors.black, 0.06)!;

void main() {
  group('1) kil panel metin kontrastı (tüm temalar)', () {
    test(
      'ana metin >= 7, ikincil >= 4.5 panelin en açık ve en koyu yerinde',
      () {
        for (final t in ThermosTheme.all) {
          final s = AppLook.of(t).panelScheme;
          for (final g in [
            s.surface,
            _lightest(s.surface),
            _darkest(s.surface),
          ]) {
            expect(
              AppLook.contrast(s.onSurface, g),
              greaterThanOrEqualTo(AppLook.bodyContrast - 0.001),
              reason: '${t.id} ana metin',
            );
            expect(
              AppLook.contrast(s.onSurfaceVariant, g),
              greaterThanOrEqualTo(AppLook.minContrast),
              reason: '${t.id} ikincil metin',
            );
          }
        }
      },
    );
  });

  group('5) anahtar kapalı hâli görünür (tüm temalar)', () {
    test('çerçeve panele göre >= 3:1, yuvarlak izden ayrışır', () {
      for (final t in ThermosTheme.all) {
        final look = AppLook.of(t);
        for (final s in [look.panelScheme, look.scheme]) {
          final data =
              (identical(s, look.panelScheme)
                      ? look.themeData
                      : look.inkThemeData)
                  .switchTheme;
          const off = <WidgetState>{};
          final outline = data.trackOutlineColor!.resolve(off)!;
          final track = data.trackColor!.resolve(off)!;
          final thumb = data.thumbColor!.resolve(off)!;
          final grounds = identical(s, look.panelScheme)
              ? [s.surface, _lightest(s.surface)]
              : [s.surface, ...look.backdrop.surfaces];
          for (final g in grounds) {
            expect(
              AppLook.contrast(outline, g),
              greaterThanOrEqualTo(AppLook.graphicContrast),
              reason: '${t.id} çerçeve',
            );
          }
          expect(
            AppLook.contrast(thumb, track),
            greaterThanOrEqualTo(AppLook.graphicContrast),
            reason: '${t.id} yuvarlak/iz',
          );
          expect(data.trackOutlineWidth!.resolve(off), greaterThanOrEqualTo(2));
        }
      }
    });
  });

  group('6) termos cetvel yazısı (tüm temalar)', () {
    test('yazı, hale üstünde her zeminde >= 3:1', () {
      for (final t in ThermosTheme.all) {
        for (final luma in [0.1, 0.8, null]) {
          final c = ThermosPainter.rulerColors(t, luma);
          final grounds = [
            Colors.white,
            Colors.black,
            const Color(0xFFFF7A1A), // lav turuncusu
            t.water,
            t.deepWater,
            t.glass,
          ];
          for (final g in grounds) {
            expect(
              AppLook.contrast(c.text, Color.alphaBlend(c.halo, g)),
              greaterThanOrEqualTo(ThermosPainter.rulerMinContrast),
              reason: '${t.id} luma=$luma zemin=$g',
            );
          }
        }
      }
    });
  });

  group('8) haftalık grafik geçmiş çubukları', () {
    test('geçmiş çubuk panele göre >= 3:1; seçili çubuktan ayrışır', () {
      for (final t in ThermosTheme.all) {
        final s = AppLook.of(t).panelScheme;
        final past = pastBarColor(s);
        for (final g in [
          s.surface,
          _lightest(s.surface),
          _darkest(s.surface),
        ]) {
          expect(
            AppLook.contrast(past, g),
            greaterThanOrEqualTo(3.0),
            reason: '${t.id} geçmiş çubuk',
          );
        }
        expect(past, isNot(s.primary), reason: '${t.id} seçili ayrışır');
      }
    });
  });

  group('2) geri al: denetleyici', () {
    test(
      'removeTracked + restoreEntries aynı kaydı aynen geri koyar',
      () async {
        final now = DateTime(2026, 12, 4, 12);
        final e1 = WaterEntry(id: 1, amountMl: 250, time: now);
        final e2 = WaterEntry(
          id: 2,
          amountMl: 330,
          time: now.add(const Duration(minutes: 5)),
          drink: DrinkType.tea,
        );
        final repo = _SpyRepo([e1, e2]);
        final c = WaterController(repository: repo, now: () => now);
        await c.load();
        final removed = await c.removeTracked(2);
        expect(removed, isNotNull);
        expect(c.allEntries.map((e) => e.id), [1]);
        // Aradan başka kayıt eklense de geri alma yalnız silineni getirir.
        await c.add(100);
        await c.restoreEntries([removed!]);
        final back = c.allEntries.firstWhere((e) => e.id == 2);
        expect(back.amountMl, 330);
        expect(back.time, e2.time);
        expect(back.drink, DrinkType.tea);
        expect(c.allEntries.length, 3);
        expect(repo.saved.length, 3);
        c.dispose();
      },
    );

    test(
      'removeAmountTracked kısmi küçültmeyi özgün miktara döndürür',
      () async {
        final now = DateTime(2026, 12, 4, 12);
        final e = WaterEntry(id: 1, amountMl: 500, time: now);
        final c = WaterController(repository: _SpyRepo([e]), now: () => now);
        await c.load();
        final r = await c.removeAmountTracked(200);
        expect(r.removed, 200);
        expect(c.totalMl, 300);
        await c.restoreEntries(r.originals);
        expect(c.totalMl, 500);
        expect(c.allEntries.single.amountMl, 500);
        expect(c.allEntries.single.id, 1);
        c.dispose();
      },
    );
  });

  group('2) geri al: ekran', () {
    late _SpyRepo repo;
    late DateTime base;

    Future<void> pumpApp(WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      tester.view.physicalSize = const Size(780, 1688);
      tester.view.devicePixelRatio = 2;
      addTearDown(() {
        HydroToast.dismiss();
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
        tester.view.reset();
      });
      final now = DateTime.now();
      base = DateTime(now.year, now.month, now.day, 0, 1);
      repo = _SpyRepo([
        WaterEntry(id: 1, amountMl: 400, time: base),
        WaterEntry(
          id: 2,
          amountMl: 200,
          time: base.add(const Duration(minutes: 1)),
        ),
      ]);
      await tester.pumpWidget(
        HydroSenApp(
          repository: repo,
          settingsRepository: InMemorySettingsRepository(const AppSettings()),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('-1 bardak: Geri al toast + geri alma', (tester) async {
      await pumpApp(tester);
      await tester.tap(find.byKey(const ValueKey('quick-remove-1')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Bir bardak çıkarıldı'), findsOneWidget);
      expect(find.text('Geri al'), findsOneWidget);
      // En yeni kayıt (200 ml) çıkarıldı.
      expect(repo.saved.map((e) => e.id), [1]);
      await tester.tap(find.byKey(const ValueKey('toast-action')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(repo.saved.length, 2);
      final back = repo.saved.firstWhere((e) => e.id == 2);
      expect(back.amountMl, 200);
      expect(back.time, base.add(const Duration(minutes: 1)));
      expect(HydroToast.isVisible, isFalse);
    });

    testWidgets('toast ~4 sn sonra kapanır, geri alma kaybolur', (
      tester,
    ) async {
      await pumpApp(tester);
      await tester.tap(find.byKey(const ValueKey('quick-remove-1')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 3500));
      expect(HydroToast.isVisible, isTrue);
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pump(const Duration(milliseconds: 300));
      expect(HydroToast.isVisible, isFalse);
      expect(find.text('Geri al'), findsNothing);
    });

    testWidgets('Kayıtlar: silince Geri al, aynı kayıt döner', (tester) async {
      await pumpApp(tester);
      await tester.tap(find.text('Kayıtlar'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byTooltip('Kaydı sil').first);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Kaydı sil').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Kayıt silindi'), findsOneWidget);
      expect(repo.saved.map((e) => e.id), [1]);
      await tester.tap(find.byKey(const ValueKey('toast-action')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(repo.saved.length, 2);
      final back = repo.saved.firstWhere((e) => e.id == 2);
      expect(back.amountMl, 200);
      expect(back.time, base.add(const Duration(minutes: 1)));
    });
  });

  group('4) hatırlatıcı başlığı gerçek durumu söyler', () {
    Future<ReminderController> pumpReminder(
      WidgetTester tester,
      Locale locale,
    ) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(360, 1500);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final c = ReminderController(
        onDue: () {},
        now: () => DateTime(2026, 11, 16, 8, 10),
      );
      await c.load();
      addTearDown(c.dispose);
      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: ListenableBuilder(
              listenable: c,
              builder: (_, _) => ReminderSection(controller: c),
            ),
          ),
        ),
      );
      return c;
    }

    for (final (locale, on, off) in const [
      (Locale('tr'), 'Hatırlatıcı açık', 'Hatırlatıcı kapalı'),
      (Locale('en'), 'Reminders on', 'Reminders off'),
    ]) {
      testWidgets('${locale.languageCode}: anahtar kapalı -> "$off"', (
        tester,
      ) async {
        final c = await pumpReminder(tester, locale);
        const key = ValueKey('reminder-switch-title');
        expect(c.enabled, isFalse);
        expect(tester.widget<Text>(find.byKey(key)).data, off);
        expect(find.text(on), findsNothing);
        await c.configure(active: true);
        await tester.pump();
        expect(tester.widget<Text>(find.byKey(key)).data, on);
        expect(find.text(off), findsNothing);
        await c.configure(active: false);
        await tester.pump();
        expect(tester.widget<Text>(find.byKey(key)).data, off);
      });
    }
  });

  group('3) büyük sistem yazısında taşma yok (360 px)', () {
    for (final scale in const [1.3, 1.6]) {
      testWidgets('ana ekran, Profil, Hatırlatıcı x$scale', (tester) async {
        SharedPreferences.setMockInitialValues({});
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(disableAnimations: true);
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        tester.view.physicalSize = const Size(360, 740);
        tester.view.devicePixelRatio = 1;
        addTearDown(() {
          HydroToast.dismiss();
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
          tester.platformDispatcher.clearTextScaleFactorTestValue();
          tester.view.reset();
        });
        final now = DateTime.now();
        await tester.pumpWidget(
          HydroSenApp(
            repository: InMemoryWaterRepository([
              WaterEntry(
                id: 1,
                amountMl: 600,
                time: DateTime(now.year, now.month, now.day, 0, 1),
              ),
            ]),
            settingsRepository: InMemorySettingsRepository(const AppSettings()),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'ana ekran');
        expect(
          MediaQuery.textScalerOf(tester.element(find.byType(Scaffold).first))
              .scale(10),
          closeTo(10 * scale, 0.001),
        );
        // Düğmeler: dokunma hedefi >= 48 ve ekrana sığar.
        for (final k in const [
          'quick-remove-1',
          'quick-add-1',
          'quick-add-2',
        ]) {
          final r = tester.getRect(find.byKey(ValueKey(k)));
          expect(r.height, greaterThanOrEqualTo(48), reason: k);
          expect(r.width, greaterThanOrEqualTo(48), reason: k);
          expect(r.left, greaterThanOrEqualTo(0), reason: k);
          expect(r.right, lessThanOrEqualTo(360), reason: k);
        }
        for (final tab in const ['Profil', 'Hatırlatıcı', 'Kayıtlar', 'Tema']) {
          await tester.tap(find.text(tab));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: tab);
        }
        // Kayıtlar aylık görünüm.
        await tester.tap(find.text('Kayıtlar'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Aylık'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'aylık takvim');
      });
    }
  });

  group('3) en küçük yazı boyutu', () {
    test('tema labelSmall >= 12 sp', () {
      for (final t in ThermosTheme.all) {
        final look = AppLook.of(t);
        expect(
          look.themeData.textTheme.labelSmall!.fontSize,
          greaterThanOrEqualTo(12),
          reason: t.id,
        );
        expect(
          look.themeData.textTheme.bodySmall!.fontSize,
          greaterThanOrEqualTo(12),
          reason: t.id,
        );
      }
    });
  });
}
