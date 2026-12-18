import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrosen/features/thermos/illustrated_artwork.dart';
import 'package:hydrosen/features/thermos/character_reaction.dart';
import 'package:hydrosen/features/thermos/thermos_theme.dart';
import 'package:hydrosen/features/thermos/panda_mood.dart';
import 'package:hydrosen/features/thermos/thermos_view.dart';

import 'thermos_slosh_test.dart' show painterOf, frames;

void main() {
  Widget bottle({
    int ml = 400,
    bool reduce = false,
    ValueNotifier<double?>? intro,
  }) => MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: reduce),
      child: Center(
        child: ThermosView(
          theme: ThermosTheme.byId('panda'),
          progress: ml / 2000,
          totalMl: ml,
          happy: ml >= 2000,
          goalMl: 2000,
          celebrationT: intro,
        ),
      ),
    ),
  );
  Future<void> loadPanda(WidgetTester tester) async {
    await tester.runAsync(() async {
      await IllustratedArtwork.loadTheme('panda');
      expect(await BlinkArtwork.acquire('panda'), isNotNull);
    });
    addTearDown(() => BlinkArtwork.release('panda'));
  }

  testWidgets('Panda eşikleri, ardışık yudumlar ve hedef önceliği', (
    tester,
  ) async {
    await loadPanda(tester);
    PandaSip? previous;
    for (final (ml, mood) in [
      (0, PandaMood.thirsty),
      (499, PandaMood.thirsty),
      (500, PandaMood.curious),
      (999, PandaMood.curious),
      (1000, PandaMood.cheerful),
      (1499, PandaMood.cheerful),
      (1500, PandaMood.excited),
      (1999, PandaMood.excited),
      (2000, PandaMood.goal),
      (2200, PandaMood.goal),
    ]) {
      await tester.pumpWidget(bottle(ml: ml));
      await frames(tester, 4);
      final p = painterOf(tester);
      expect(p.pandaMood, mood);
      if (ml == 0 || ml == 2000) {
        expect(p.reaction.sip, isNull);
      } else {
        expect(p.reaction.sip, isNotNull);
        expect(p.reaction.pandaSip, isNotNull);
        expect(p.reaction.pandaSip, isNot(previous));
        previous = p.reaction.pandaSip;
      }
    }
    await tester.pumpWidget(bottle(ml: 800));
    expect(painterOf(tester).reaction.sip, isNull);
    expect(painterOf(tester).pandaMood, PandaMood.curious);
    await tester.pumpWidget(bottle(ml: 1600, reduce: true));
    expect(painterOf(tester).reaction.sip, isNull);
    expect(painterOf(tester).pandaMood, PandaMood.excited);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Panda beklerken, dokununca ve hedeften sonra göz kırpar', (
    tester,
  ) async {
    await loadPanda(tester);
    await tester.pumpWidget(bottle());
    var closed = 0;
    for (var i = 0; i < 90; i++) {
      await frames(tester, 1);
      if (painterOf(tester).blink) closed++;
    }
    expect(closed, greaterThan(12));
    for (final ml in [400, 2000]) {
      await tester.pumpWidget(bottle(ml: ml));
      await tester.tap(find.byType(ThermosView));
      await tester.pump(const Duration(milliseconds: 320));
      expect(painterOf(tester).blink, isTrue);
      await frames(tester, 15);
      expect(painterOf(tester).blink, isFalse);
      expect(painterOf(tester).reaction.smiling, isTrue);
    }
    await tester.pumpWidget(bottle(reduce: true));
    await tester.tap(find.byType(ThermosView));
    await frames(tester, 5);
    expect(painterOf(tester).blink, isFalse);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'Etiket son artışı gösterir, geri alınınca veya süre dolunca kaybolur',
    (tester) async {
      await tester.pumpWidget(bottle());
      expect(painterOf(tester).addedMl, 0);
      for (final pair in [(600, 200), (950, 350), (600, 0), (800, 200)]) {
        await tester.pumpWidget(bottle(ml: pair.$1));
        await frames(tester, 15);
        expect(painterOf(tester).addedMl, pair.$2);
      }
      await frames(tester, 90);
      expect(painterOf(tester).addedMl, 0);
      await tester.pumpWidget(bottle(ml: 1000, reduce: true));
      expect(painterOf(tester).addedMl, 0);
      final intro = ValueNotifier<double?>(.35);
      addTearDown(intro.dispose);
      await tester.pumpWidget(bottle(ml: 2000, intro: intro));
      expect(painterOf(tester).addedMl, 0);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('Dokunma ve yudum ayrı tepkilerdir, hedef durumunu değiştirmez', (
    tester,
  ) async {
    await tester.pumpWidget(bottle());
    await tester.tap(find.byType(ThermosView));
    await frames(tester, 10);
    expect(painterOf(tester).reaction.tap, isNotNull);
    expect(painterOf(tester).capPose.isIdentity, isFalse);
    await tester.pumpWidget(bottle(ml: 600));
    await frames(tester, 16);
    final p = painterOf(tester);
    expect(p.reaction.tap, isNull);
    expect(p.reaction.smiling, isTrue);
    expect(p.happy, isFalse);
    await frames(tester, 65);
    expect(painterOf(tester).reaction.smiling, isFalse);
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets('Parmağı izler ve bırakıldığında durulur', (tester) async {
    await tester.pumpWidget(bottle());
    final g = await tester.startGesture(
      tester.getCenter(find.byType(ThermosView)),
    );
    await g.moveBy(const Offset(30, 0));
    await g.moveBy(const Offset(80, 0));
    await frames(tester, 18);
    expect(painterOf(tester).capPose.rotation, greaterThan(.01));
    await g.up();
    await frames(tester, 300);
    expect(painterOf(tester).capPose.isIdentity, isTrue);
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets('Azaltılmış harekette ve hedef kutlamasında tepki bastırılır', (
    tester,
  ) async {
    final intro = ValueNotifier<double?>(null);
    addTearDown(intro.dispose);
    for (final reduced in [true, false]) {
      intro.value = reduced ? null : .4;
      await tester.pumpWidget(bottle(reduce: reduced, intro: intro));
      await tester.tap(find.byType(ThermosView));
      await frames(tester, 6);
      expect(painterOf(tester).reaction, same(CharacterReaction.still));
      await tester.pumpWidget(const SizedBox());
    }
  });
  test('Hızlı ve sakin temaların hareketi farklıdır, kurt bandı sabittir', () {
    const tap = CharacterReaction(tap: .3);
    expect(tap.pose('tavsan').rotation, greaterThan(tap.pose('gece').rotation));
    expect(tap.pose('kurt').isIdentity, isTrue);
  });
}
