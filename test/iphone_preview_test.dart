import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrosen/app/scene_light.dart';
import 'package:hydrosen/features/badges/badge_medallion.dart';
import 'package:hydrosen/features/home/home_screen.dart';
import 'package:hydrosen/features/thermos/celebrations/fx_sprites.dart';
import 'package:hydrosen/features/thermos/illustrated_artwork.dart';
import 'package:hydrosen/features/thermos/thermos_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../tool/iphone_preview.dart';

void main() {
  testWidgets('Tema sekmesindeki seçim saati değiştirince korunur', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1100, 850);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      await BadgeArt.load();
      for (final id in ['kedi', 'kaplan']) {
        await IllustratedArtwork.loadTheme(id);
        await FxSprites.loadTheme(id);
      }
    });

    Future<void> frames() async {
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    final home = find.byType(HomeScreen);
    final menu = find.byType(DropdownButtonFormField<ThermosTheme>);
    void checkTheme(String id) {
      expect(tester.widget<HomeScreen>(home).settings.theme.id, id);
      expect(tester.state<FormFieldState<ThermosTheme>>(menu).value?.id, id);
    }

    await tester.pumpWidget(
      const MaterialApp(home: Preview(query: {'theme': 'kedi'})),
    );
    await frames();
    checkTheme('kedi');
    await tester
        .widget<HomeScreen>(home)
        .settings
        .setTheme(ThermosTheme.byId('kaplan'));
    await frames();
    checkTheme('kaplan');

    for (final (label, hour) in [('Gece', 23), ('Akşam', 19), ('Gündüz', 13)]) {
      await tester.tap(find.text(label).hitTestable());
      await frames();
      expect(SceneLight.of(tester.element(home))?.hour, hour);
      checkTheme('kaplan');
    }
    await tester.tap(find.text('1800 ml ile yeniden başla'));
    await frames();
    checkTheme('kaplan');
    await tester.pumpWidget(const SizedBox());
  });
}
