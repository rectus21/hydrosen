import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hydrosen/features/thermos/thermos_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrosen/features/home/resin_button.dart';

double _cr(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  final hi = la > lb ? la : lb, lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  test('Her temada İç düğmesinin her iki ucunda en az 4,5:1 kontrast', () {
    for (final scene in ThermosTheme.all) {
      final c = ResinColors.derive(
        tone: ResinTone.primary,
        band: scene.band,
        water: scene.water,
        glass: scene.glass,
        deep: scene.deepWater,
        backdrop: Colors.white,
      );
      for (final fill in [c.top, c.bottom]) {
        expect(_cr(c.text, fill), greaterThanOrEqualTo(4.5), reason: scene.id);
      }
    }
  });

  testWidgets(
    'Hızlı dokunuş başına tek kayıt ve titreşim, pasifken ikisi de yok',
    (tester) async {
      var taps = 0, haptics = 0;
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'HapticFeedback.vibrate') haptics++;
        return null;
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
      );
      Widget build({bool enabled = true, bool reduced = false}) => MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: reduced),
          child: Center(
            child: ResinButton(
              tone: ResinTone.primary,
              label: '200 ml',
              width: 96,
              height: 96,
              foreground: Colors.black,
              onPressed: enabled ? () => taps++ : null,
              builder: (_, color) => Text('İç', style: TextStyle(color: color)),
            ),
          ),
        ),
      );
      final button = find.byType(ResinButton);
      await tester.pumpWidget(build(enabled: false));
      await tester.tap(button);
      await tester.pump();
      expect((taps, haptics), (0, 0));
      await tester.pumpWidget(build());
      for (var i = 0; i < 3; i++) {
        await tester.tap(button);
        await tester.pump(const Duration(milliseconds: 70));
      }
      expect((taps, haptics), (3, 3));
      final ripple = find
          .descendant(of: button, matching: find.byType(CustomPaint))
          .first;
      expect(tester.widget<CustomPaint>(ripple).painter, isNotNull);
      await tester.pumpWidget(build(reduced: true));
      expect(tester.widget<CustomPaint>(ripple).painter, isNull);
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect((taps, haptics), (4, 4));
    },
  );

  test('ResinColors picks readable text for light and dark colors', () {
    for (final c in [
      const Color(0xFFF4E27A),
      const Color(0xFF0C2A4A),
      const Color(0xFFD4537E),
    ]) {
      final t = ResinColors.readableOn(c);
      expect(_cr(t, c), greaterThanOrEqualTo(4.5));
    }
  });

  test('derive keeps text readable on glass over light and dark scenes', () {
    for (final bg in [const Color(0xFFF2F8FF), const Color(0xFF0B1A2A)]) {
      for (final tone in ResinTone.values) {
        final r = ResinColors.derive(
          tone: tone,
          band: const Color(0xFFD4537E),
          water: const Color(0xFFE24B4A),
          glass: const Color(0xFFF4C0D1),
          deep: const Color(0xFF791F1F),
          backdrop: bg,
        );
        final mid = Color.alphaBlend(Color.lerp(r.top, r.bottom, 0.5)!, bg);
        expect(_cr(r.text, mid), greaterThanOrEqualTo(4.5));
      }
    }
  });
}
