import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrosen/app/scene_light.dart';
import 'package:hydrosen/app/theme_scene.dart';
import 'package:hydrosen/features/thermos/thermos_theme.dart';

void main() {
  test('Gün ışığı yerel saate uyar, gece yarısında atlama olmaz', () {
    expect(SceneLight.at(DateTime(2026, 1, 1, 6, 30)), 6.5);
    expect(SceneLight.night(0), SceneLight.night(24));
    expect(SceneLight.night(23), 1);
    expect(SceneLight.dawn(7), 1);
    expect(SceneLight.dusk(19), 1);
    for (final fn in [SceneLight.dawn, SceneLight.dusk, SceneLight.night]) {
      expect(fn(13), 0);
      for (int i = 1; i <= 1440; i++) {
        expect((fn(i / 60) - fn((i - 1) / 60)).abs(), lessThan(.014));
      }
    }
  });
  testWidgets('Azaltılmış harekette saat değişikliği yine paneli günceller', (
    tester,
  ) async {
    Widget scene(double hour) => MaterialApp(
      home: MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: SceneLight(
          hour: hour,
          child: ThemeScene(
            theme: ThermosTheme.classic,
            child: Builder(
              builder: (context) =>
                  Text(SceneLight.isNight(context) ? 'gece' : 'gündüz'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpWidget(scene(13));
    await tester.pumpAndSettle();
    expect(find.text('gündüz'), findsOneWidget);
    await tester.pumpWidget(scene(23));
    await tester.pumpAndSettle();
    expect(find.text('gece'), findsOneWidget);
  });
  testWidgets('Arka planda ve sahne kapatılınca saat durur', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ThemeScene(theme: ThermosTheme.classic, child: SizedBox.expand()),
      ),
    );
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump(const Duration(minutes: 2));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(const Duration(minutes: 1));
    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
  });
}
