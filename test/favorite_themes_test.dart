import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrosen/app/hydro_toast.dart';
import 'package:hydrosen/data/settings_repository.dart';
import 'package:hydrosen/domain/app_settings.dart';
import 'package:hydrosen/domain/backup.dart';
import 'package:hydrosen/features/home/theme_catalog.dart';
import 'package:hydrosen/features/settings/settings_controller.dart';
import 'package:hydrosen/features/thermos/thermos_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

ThermosTheme _t(String id) => ThermosTheme.byId(id);

Future<SettingsController> _controller([SettingsRepository? repo]) async {
  final c = SettingsController(
    repository: repo ?? InMemorySettingsRepository(),
  );
  await c.load();
  return c;
}

Future<void> _pump(WidgetTester tester, SettingsController c) async {
  tester.view.physicalSize = const Size(780, 1688);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(body: ThemeCatalog(settings: c)),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets(
    'Live preview follows selection and reacts without changing favorites',
    (tester) async {
      final c = await _controller();
      await _pump(tester, c);
      await tester.tap(find.byKey(const ValueKey('theme-card-panda')));
      await tester.pumpAndSettle();
      final hero = find.byKey(const ValueKey('preview-panda'));
      expect(hero, findsOneWidget);
      final before = tester.getRect(hero);
      await tester.tap(hero);
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        find.descendant(
          of: hero,
          matching: find.byWidgetPredicate(
            (w) =>
                w is Image &&
                w.image is ResizeImage &&
                ((w.image as ResizeImage).imageProvider as AssetImage).assetName
                    .endsWith('panda_happy.png'),
          ),
        ),
        findsOneWidget,
      );
      await tester.pumpAndSettle();
      expect(c.favoriteThemes, isEmpty);
      await tester.drag(
        find.byKey(const ValueKey('theme-card-kedi')),
        const Offset(0, -190),
      );
      await tester.pumpAndSettle();
      expect(tester.getRect(hero), before);
      expect(c.theme.id, 'panda');
    },
  );

  testWidgets(
    'Reduced motion switches expressions manually on a short screen',
    (tester) async {
      final c = await _controller();
      await c.setTheme(_t('kedi'));
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: Scaffold(
              body: SizedBox(height: 350, child: ThemeCatalog(settings: c)),
            ),
          ),
        ),
      );
      final preview = find.byKey(const ValueKey('preview-kedi'));
      await tester.tap(preview);
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 4));
      expect(tester.takeException(), isNull);
      expect(c.theme.id, 'kedi');
      expect(c.favoriteThemes, isEmpty);
    },
  );

  group('Favori temalar: durum ve saklama', () {
    test('toggle ekler, çıkarır ve sırayı korur', () async {
      final c = await _controller();
      expect(await c.toggleFavorite(_t('panda')), isTrue);
      expect(await c.toggleFavorite(_t('kedi')), isTrue);
      expect(await c.toggleFavorite(_t('aslan')), isTrue);
      expect(c.favoriteThemes, ['panda', 'kedi', 'aslan']);
      expect(await c.toggleFavorite(_t('kedi')), isFalse);
      expect(c.favoriteThemes, ['panda', 'aslan']);
      expect(c.isFavorite(_t('panda')), isTrue);
      expect(c.isFavorite(_t('kedi')), isFalse);
    });

    test('SharedPreferences ile kalıcı; bilinmeyen kimlikler atılır', () async {
      SharedPreferences.setMockInitialValues({});
      final repo = SharedPrefsSettingsRepository();
      final c = await _controller(repo);
      await c.toggleFavorite(_t('panda'));
      await c.toggleFavorite(_t('kedi'));
      expect((await repo.load()).favoriteThemes, ['panda', 'kedi']);

      SharedPreferences.setMockInitialValues({
        SharedPrefsSettingsRepository.favoriteThemesKey: jsonEncode([
          'kurbaga',
          'panda',
          'sonbahar',
          'panda',
          7,
          'kedi',
        ]),
      });
      expect((await repo.load()).favoriteThemes, ['panda', 'kedi']);
    });

    test('alan yok ya da bozuk: boş liste', () async {
      SharedPreferences.setMockInitialValues({});
      expect(
        (await SharedPrefsSettingsRepository().load()).favoriteThemes,
        isEmpty,
      );
      SharedPreferences.setMockInitialValues({
        SharedPrefsSettingsRepository.favoriteThemesKey: '{bozuk',
      });
      expect(
        (await SharedPrefsSettingsRepository().load()).favoriteThemes,
        isEmpty,
      );
    });
  });

  group('Favori temalar: yedek', () {
    String enc(AppSettings s) =>
        BackupCodec.encode(BackupData(entries: const [], settings: s));

    test('gidiş-dönüş sırayı korur', () {
      final back = BackupCodec.decode(
        enc(const AppSettings(favoriteThemes: ['aslan', 'panda', 'kedi'])),
      );
      expect(back.settings!.favoriteThemes, ['aslan', 'panda', 'kedi']);
    });

    test('eski yedek (alan yok) geri yüklenir', () {
      final m = jsonDecode(
        enc(const AppSettings(favoriteThemes: ['kedi'])),
      ) as Map<String, Object?>;
      (m['settings'] as Map).remove('favoriteThemes');
      final back = BackupCodec.decode(jsonEncode(m));
      expect(back.settings!.favoriteThemes, isEmpty);
    });

    test('bilinmeyen kimlik yok sayılır, liste olmayan alan reddedilir', () {
      final m = jsonDecode(enc(const AppSettings())) as Map<String, Object?>;
      (m['settings'] as Map)['favoriteThemes'] = ['kurbaga', 'panda', 3];
      expect(BackupCodec.decode(jsonEncode(m)).settings!.favoriteThemes, [
        'panda',
      ]);
      (m['settings'] as Map)['favoriteThemes'] = 'panda';
      expect(
        () => BackupCodec.decode(jsonEncode(m)),
        throwsA(isA<BackupException>()),
      );
    });
  });

  group('Favori temalar: Tema ekranı', () {
    testWidgets('uzun basış favoriye ekler, toast + dokunsal geri bildirim', (
      tester,
    ) async {
      final haptics = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'HapticFeedback.vibrate') {
            haptics.add(call.arguments as String);
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      final c = await _controller();
      await _pump(tester, c);
      expect(find.text('Uzun bas: favorilere ekle'), findsOneWidget);
      expect(find.byKey(const ValueKey('theme-chip-Favoriler')), findsNothing);

      await tester.longPress(find.byKey(const ValueKey('theme-card-kedi')));
      await tester.pump();
      expect(c.favoriteThemes, ['kedi']);
      expect(c.theme, ThermosTheme.classic, reason: 'uzun basış seçmez');
      expect(find.text('Favorilere eklendi'), findsOneWidget);
      expect(haptics, contains('HapticFeedbackType.lightImpact'));
      // İpucu ilk favoriden sonra kalkar; Favoriler çipi ilk sırada.
      expect(find.text('Uzun bas: favorilere ekle'), findsNothing);
      final chips = tester
          .widgetList<ChoiceChip>(find.byType(ChoiceChip))
          .map((w) => (w.label as Text).data)
          .toList();
      expect(chips.first, 'Favoriler');

      await tester.longPress(find.byKey(const ValueKey('theme-card-kedi')));
      await tester.pump();
      expect(c.favoriteThemes, isEmpty);
      expect(find.text('Favorilerden çıkarıldı'), findsOneWidget);
      HydroToast.dismiss();
      await tester.pumpAndSettle();
    });

    testWidgets('kalp rozeti favoriyi değiştirir, temayı SEÇMEZ', (
      tester,
    ) async {
      final c = await _controller();
      await _pump(tester, c);
      final heart = find.byKey(const ValueKey('theme-fav-panda'));
      final size = tester.getSize(heart);
      expect(size.width, greaterThanOrEqualTo(44));
      expect(size.height, greaterThanOrEqualTo(44));

      await tester.tap(heart);
      await tester.pump();
      expect(c.favoriteThemes, ['panda']);
      expect(c.theme, ThermosTheme.classic);
      expect(find.byIcon(Icons.favorite), findsWidgets);

      // Kartın kendisine dokunmak yine seçer.
      await tester.tap(find.byKey(const ValueKey('theme-card-panda')));
      await tester.pump();
      expect(c.theme.id, 'panda');
      expect(c.favoriteThemes, ['panda']);
      HydroToast.dismiss();
      await tester.pumpAndSettle();
    });

    testWidgets('Favoriler süzgeci kayıtlı sırayla; sonuncu çıkınca Tümü', (
      tester,
    ) async {
      final c = await _controller(
        InMemorySettingsRepository(
          const AppSettings(favoriteThemes: ['panda', 'aslan', 'kedi']),
        ),
      );
      await _pump(tester, c);
      await tester.tap(find.byKey(const ValueKey('theme-chip-Favoriler')));
      await tester.pumpAndSettle();
      final ids = tester
          .widgetList<GestureDetector>(
            find.byWidgetPredicate(
              (w) =>
                  w is GestureDetector &&
                  w.key is ValueKey<String> &&
                  (w.key as ValueKey<String>).value.startsWith('theme-card-'),
            ),
          )
          .map((w) => (w.key as ValueKey<String>).value.substring(11))
          .toList();
      expect(ids, ['panda', 'aslan', 'kedi']);

      for (final id in ['panda', 'aslan', 'kedi']) {
        await tester.longPress(find.byKey(ValueKey('theme-card-$id')));
        await tester.pump();
      }
      await tester.pumpAndSettle(const Duration(seconds: 4));
      expect(c.favoriteThemes, isEmpty);
      expect(find.byKey(const ValueKey('theme-chip-Favoriler')), findsNothing);
      // Tümü: tüm kategoriler yeniden görünür.
      expect(find.byKey(const ValueKey('theme-card-kedi')), findsOneWidget);
      final all = tester.widget<ChoiceChip>(
        find.byKey(const ValueKey('theme-chip-Tümü')),
      );
      expect(all.selected, isTrue);
    });

    testWidgets(
      'erişilebilirlik yönergeleri (kalp 48 dp, etiketli, kontrast)',
      (tester) async {
        final handle = tester.ensureSemantics();
        final c = await _controller(
          InMemorySettingsRepository(
            const AppSettings(favoriteThemes: ['kedi', 'panda']),
          ),
        );
        await _pump(tester, c);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      },
    );

    testWidgets('anlamsal etiketler: favori durumu ve kalp eylemi', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final c = await _controller(
        InMemorySettingsRepository(const AppSettings(favoriteThemes: ['kedi'])),
      );
      await _pump(tester, c);
      expect(
        tester
            .getSemantics(find.byKey(const ValueKey('theme-card-kedi')))
            .value,
        'favori',
      );
      expect(
        tester
            .getSemantics(find.byKey(const ValueKey('theme-card-panda')))
            .value,
        isEmpty,
      );
      expect(find.bySemanticsLabel('Kedi favorilerden çıkar'), findsOneWidget);
      expect(find.bySemanticsLabel('Panda favorilere ekle'), findsOneWidget);
      handle.dispose();
    });
  });
}
