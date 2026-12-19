import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrosen/features/thermos/illustrated_artwork.dart';
import 'package:hydrosen/features/thermos/character_reaction.dart';
import 'package:hydrosen/features/thermos/thermos_theme.dart';
import 'package:hydrosen/features/thermos/hydration_mood.dart';
import 'package:hydrosen/features/thermos/thermos_view.dart';

import 'package:hydrosen/features/thermos/character_stroke.dart';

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

  test('Yavaş sürükleme ve küçük titreşimler gıdıklamaz', () {
    for (final slow in [true, false]) {
      final stroke = CharacterStroke(
        const Offset(340, 300),
        208,
        Duration.zero,
      );
      for (var i = 0; i < 6; i++) {
        expect(
          stroke.move(
            Offset(340 + (i.isEven ? 1 : -1) * (slow ? 40.0 : 6.0), 300),
            Duration(milliseconds: i * (slow ? 520 : 80)),
          ),
          isNull,
        );
      }
    }
  });

  testWidgets('Başı okşayınca gözler kapanır ve su sallanmaz', (tester) async {
    await loadPanda(tester);
    await tester.pumpWidget(bottle());
    final r = tester.getRect(find.byType(ThermosView));
    final start = r.topCenter + Offset(-30, r.height * .21);
    await tester.dragFrom(start, const Offset(70, 0));
    await frames(tester, 25);
    final p = painterOf(tester);
    expect(p.reaction.touch, TouchStyle.pet);
    expect(p.reaction.tap, isNotNull);
    expect(p.blink, isTrue);
    expect(p.capPose.rotation, greaterThan(0));
    expect(p.tilt, 0);
    await frames(tester, 50);
    expect(painterOf(tester).reaction.smiling, isTrue);
    await frames(tester, 25);
    expect(painterOf(tester).reaction.tap, isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Gövdeyi hızlı gıdıklama ve hedef kutlaması önceliği', (
    tester,
  ) async {
    await loadPanda(tester);
    final intro = ValueNotifier<double?>(null);
    addTearDown(intro.dispose);
    for (final mode in ['normal', 'reduce', 'intro']) {
      intro.value = mode == 'intro' ? .3 : null;
      await tester.pumpWidget(bottle(intro: intro, reduce: mode == 'reduce'));
      final g = await tester.startGesture(
        tester.getCenter(find.byType(ThermosView)),
      );
      for (final dx in [50.0, -85.0, 75.0]) {
        await g.moveBy(Offset(dx, 0));
        await frames(tester, 4);
        if (dx != 75) expect(painterOf(tester).reaction.tap, isNull);
      }
      await g.up();
      await frames(tester, 5);
      final p = painterOf(tester);
      if (mode == 'normal') {
        expect(p.reaction.touch, TouchStyle.tickle);
        expect(p.reaction.tap, isNotNull);
        expect(p.reaction.smiling, isTrue);
        expect(p.happy, isFalse);
        expect(p.capPose.dy, lessThan(0));
      } else {
        expect(p.reaction.tap, isNull);
      }
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets(
    'İfade yalnızca su eklenince gelir, son yudumdan sonra söner ve hedefte kalır',
    (tester) async {
      await loadPanda(tester);
      await tester.pumpWidget(bottle(ml: 1000));
      expect(painterOf(tester).mood, isNull);
      await tester.pumpWidget(bottle(ml: 1200));
      await frames(tester, 100);
      expect(painterOf(tester).reaction.sip, isNull);
      expect(painterOf(tester).mood, HydrationMood.cheerful);
      await tester.pumpWidget(bottle(ml: 1600));
      await frames(tester, 160);
      expect(painterOf(tester).mood, HydrationMood.excited);
      await frames(tester, 65);
      expect(painterOf(tester).mood, isNull);
      expect(painterOf(tester).happy, isFalse);
      await tester.pumpWidget(bottle(ml: 2000));
      await tester.pump(const Duration(seconds: 10));
      expect(painterOf(tester).mood, HydrationMood.goal);
      expect(painterOf(tester).happy, isTrue);
      await tester.pumpWidget(bottle(ml: 1800));
      expect(painterOf(tester).mood, isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('Panda eşikleri, ardışık yudumlar ve hedef önceliği', (
    tester,
  ) async {
    await loadPanda(tester);
    SipStyle? previous;
    for (final (ml, mood) in [
      (0, null),
      (499, HydrationMood.thirsty),
      (500, HydrationMood.curious),
      (999, HydrationMood.curious),
      (1000, HydrationMood.cheerful),
      (1499, HydrationMood.cheerful),
      (1500, HydrationMood.excited),
      (1999, HydrationMood.excited),
      (2000, HydrationMood.goal),
      (2200, HydrationMood.goal),
    ]) {
      await tester.pumpWidget(bottle(ml: ml));
      await frames(tester, 4);
      final p = painterOf(tester);
      expect(p.mood, mood);
      if (ml == 0 || ml == 2000) {
        expect(p.reaction.sip, isNull);
      } else {
        expect(p.reaction.sip, isNotNull);
        expect(p.reaction.sipStyle, isNotNull);
        expect(p.reaction.sipStyle, isNot(previous));
        previous = p.reaction.sipStyle;
      }
    }
    await tester.pumpWidget(bottle(ml: 800));
    expect(painterOf(tester).reaction.sip, isNull);
    expect(painterOf(tester).mood, isNull);
    await tester.pumpWidget(bottle(ml: 1600, reduce: true));
    expect(painterOf(tester).reaction.sip, isNull);
    expect(painterOf(tester).mood, HydrationMood.excited);
    await tester.pump(const Duration(seconds: 4));
    expect(painterOf(tester).mood, isNull);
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
