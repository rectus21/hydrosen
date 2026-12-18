import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrosen/app/scene_light.dart';
import 'package:hydrosen/features/badges/badge_medallion.dart';
import 'package:hydrosen/features/home/home_screen.dart';
import 'package:hydrosen/features/thermos/celebrations/fx_sprites.dart';
import 'package:hydrosen/features/thermos/illustrated_artwork.dart';
import 'package:hydrosen/features/thermos/thermos_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:hydrosen/features/thermos/thermos_view.dart';
import 'package:hydrosen/features/thermos/hydration_mood.dart';

import '../tool/iphone_preview.dart';
import 'thermos_slosh_test.dart' show painterOf;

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

  testWidgets('Yudum önizlemesi geceye geçince temayı ve miktarı korur', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1100, 850);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      await BadgeArt.load();
      await IllustratedArtwork.loadTheme('tavsan');
      await FxSprites.loadTheme('tavsan');
    });
    Future<void> advance() async {
      for (var i = 0; i < 7; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    await tester.pumpWidget(
      const MaterialApp(home: Preview(query: {'theme': 'tavsan', 'mood': '1'})),
    );
    await advance();
    final bottle = find.byType(ThermosView);
    expect(tester.widget<ThermosView>(bottle).totalMl, 0);
    await tester.tap(find.byKey(const ValueKey('quick-add-2')));
    await advance();
    final first = painterOf(tester).reaction.sipStyle;
    expect(first, isNotNull);
    await tester.tap(find.byKey(const ValueKey('quick-add-2')));
    await advance();
    expect(painterOf(tester).reaction.sipStyle, isNot(first));
    await tester.tap(find.text('Gece').hitTestable());
    await advance();
    expect(tester.widget<ThermosView>(bottle).totalMl, 800);
    expect(painterOf(tester).night, isTrue);
    expect(painterOf(tester).theme.id, 'tavsan');
    expect(painterOf(tester).mood, HydrationMood.curious);
    await tester.tap(find.text('0 ml ile yeniden başla'));
    await advance();
    expect(tester.widget<ThermosView>(bottle).totalMl, 0);
    await tester.pumpWidget(const SizedBox());
  });
}
