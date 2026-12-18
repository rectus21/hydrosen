import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrosen/features/thermos/character_reaction.dart';
import 'package:hydrosen/features/thermos/thermos_theme.dart';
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
          goalMl: 2000,
          celebrationT: intro,
        ),
      ),
    ),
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
