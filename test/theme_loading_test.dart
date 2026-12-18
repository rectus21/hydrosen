import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:hydrosen/data/settings_repository.dart';
import 'package:hydrosen/domain/app_settings.dart';
import 'package:hydrosen/features/settings/settings_controller.dart';
import 'package:hydrosen/features/thermos/celebrations/fx_sprites.dart';
import 'package:hydrosen/features/thermos/illustrated_artwork.dart';
import 'package:hydrosen/features/thermos/thermos_theme.dart';

void main() {
  test('Eşzamanlı isteklerde tek sahne hazırlanır', () async {
    final first = IllustratedArtwork.loadTheme('klasik');
    final second = IllustratedArtwork.loadTheme('klasik');
    expect(identical(first, second), isTrue);
    await Future.wait([first, second]).timeout(const Duration(seconds: 10));
    expect(IllustratedArtwork.byId.keys, ['klasik']);
    expect(IllustratedArtwork.byId['klasik']!.scene, isNotNull);
  });

  test('Civciv için ortak nota yüklenir, ilgisiz efektler yüklenmez', () async {
    await FxSprites.loadTheme('civciv');
    expect(FxSprites.get('civciv_mic'), isNotNull);
    expect(FxSprites.get('avokado_note'), isNotNull);
    expect(FxSprites.get('avokado_disco_ball'), isNull);
  });

  test(
    'Açılış ve yedek geri yükleme yalnızca seçili temayı hazırlar',
    () async {
      final requests = <String>[];
      final controller = SettingsController(
        repository: InMemorySettingsRepository(
          const AppSettings(theme: ThermosTheme.panda),
        ),
        prepareTheme: (id) async => requests.add(id),
      );
      addTearDown(controller.dispose);
      await controller.load();
      expect(requests, ['panda']);
      await controller.restore(const AppSettings(theme: ThermosTheme.tiger));
      expect(requests, ['panda', 'kaplan']);
      expect(controller.theme, ThermosTheme.tiger);
    },
  );

  test('Geç yüklenen tema son seçimi ve bardak ayarını değiştirmez', () async {
    final slow = Completer<void>();
    final repo = InMemorySettingsRepository();
    final controller = SettingsController(
      repository: repo,
      prepareTheme: (id) async {
        if (id == 'panda') await slow.future;
      },
    );
    addTearDown(controller.dispose);
    await controller.load();
    final first = controller.setTheme(ThermosTheme.panda);
    await controller.setGlassMl(250);
    await controller.setTheme(ThermosTheme.tiger);
    slow.complete();
    await first;
    expect(controller.theme, ThermosTheme.tiger);
    expect((await repo.load()).theme, ThermosTheme.tiger);
    expect(controller.glassMl, 250);
  });
}
