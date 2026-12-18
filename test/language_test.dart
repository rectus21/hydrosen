import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrosen/app/app.dart';
import 'package:hydrosen/data/settings_repository.dart';
import 'package:hydrosen/data/water_repository.dart';
import 'package:hydrosen/domain/app_language.dart';
import 'package:hydrosen/domain/app_settings.dart';
import 'package:hydrosen/domain/backup.dart';
import 'package:hydrosen/features/settings/settings_controller.dart';
import 'package:hydrosen/l10n/l10n.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Dil çözümleme (sistem dili)', () {
    test('Türkçe -> Türkçe, diğer her şey -> İngilizce', () {
      expect(resolveAppLocale(const [Locale('tr', 'TR')]), const Locale('tr'));
      expect(resolveAppLocale(const [Locale('en', 'US')]), const Locale('en'));
      expect(resolveAppLocale(const [Locale('de', 'DE')]), const Locale('en'));
      expect(resolveAppLocale(const [Locale('ar')]), const Locale('en'));
    });

    test('listede ilk desteklenen dil kazanır; boş/null -> İngilizce', () {
      expect(
        resolveAppLocale(const [Locale('de'), Locale('tr')]),
        const Locale('tr'),
      );
      expect(
        resolveAppLocale(const [Locale('fr'), Locale('en'), Locale('tr')]),
        const Locale('en'),
      );
      expect(resolveAppLocale(const []), const Locale('en'));
      expect(resolveAppLocale(null), const Locale('en'));
    });

    test('fromCode: bilinmeyen/eksik değer sistem dili sayılır', () {
      expect(AppLanguage.fromCode('tr'), AppLanguage.tr);
      expect(AppLanguage.fromCode('en'), AppLanguage.en);
      expect(AppLanguage.fromCode('system'), AppLanguage.system);
      expect(AppLanguage.fromCode('xx'), AppLanguage.system);
      expect(AppLanguage.fromCode(null), AppLanguage.system);
      expect(AppLanguage.system.locale, isNull);
    });
  });

  group('Dil ayarı kalıcılığı', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('varsayılan sistem dili', () async {
      expect(const AppSettings().language, AppLanguage.system);
      expect(
        (await SharedPrefsSettingsRepository().load()).language,
        AppLanguage.system,
      );
    });

    test('seçilen dil settings_locale_v1 altında saklanır ve okunur', () async {
      final c = SettingsController(repository: SharedPrefsSettingsRepository());
      await c.load();
      await c.setLanguage(AppLanguage.en);
      expect(c.language, AppLanguage.en);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('settings_locale_v1'), 'en');
      expect(
        (await SharedPrefsSettingsRepository().load()).language,
        AppLanguage.en,
      );
      await c.setLanguage(AppLanguage.system);
      expect(
        (await SharedPrefsSettingsRepository().load()).language,
        AppLanguage.system,
      );
    });
  });

  group('Dil ayarı yedeği', () {
    test('gidiş-dönüş dili korur', () {
      final back = BackupCodec.decode(
        BackupCodec.encode(
          const BackupData(
            entries: [],
            settings: AppSettings(language: AppLanguage.en),
          ),
        ),
      );
      expect(back.settings!.language, AppLanguage.en);
      expect(back.languageMissing, isFalse);
    });

    test(
      'eski yedekte dil yok: geri yüklenir, languageMissing işaretlenir',
      () {
        final m = jsonDecode(
          BackupCodec.encode(
            const BackupData(entries: [], settings: AppSettings()),
          ),
        ) as Map<String, dynamic>;
        (m['settings'] as Map).remove('language');
        final back = BackupCodec.decode(jsonEncode(m));
        expect(back.settings!.language, AppLanguage.system);
        expect(back.languageMissing, isTrue);
      },
    );
  });

  group('Dil değişince arayüz anında değişir', () {
    testWidgets('Türkçe -> English -> sistem', (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      tester.view.physicalSize = const Size(400, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(() {
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
        tester.view.reset();
      });
      final repo = InMemorySettingsRepository();
      await tester.pumpWidget(
        HydroSenApp(
          repository: InMemoryWaterRepository(),
          settingsRepository: repo,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Profil'), findsOneWidget);
      expect(find.text('Profile'), findsNothing);

      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('language-tile')).hitTestable(),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('language-tile')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('language-en')));
      await tester.pumpAndSettle();

      expect(find.text('Profile'), findsOneWidget);
      expect(find.text('Profil'), findsNothing);
      expect((await repo.load()).language, AppLanguage.en);
      final ctx = tester.element(find.text('Profile'));
      expect(ctx.l10n.localeName, 'en');

      // Sistem diline dönünce cihaz dili (test ortamında tr) kullanılır.
      await tester.tap(find.byKey(const ValueKey('language-tile')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('language-system')));
      await tester.pumpAndSettle();
      expect(find.text('Profil'), findsOneWidget);
      expect((await repo.load()).language, AppLanguage.system);
    });
  });
}
