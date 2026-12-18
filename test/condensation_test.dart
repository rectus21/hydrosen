import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrosen/features/thermos/condensation.dart';

import 'thermos_slosh_test.dart' show painterOf, frames, view;

void main() {
  test('Her saniye en az bir belirgin damla aşağı süzülür', () {
    for (var i = 0; i < 300; i++) {
      final time = i / 10;
      expect(
        GlassDrop.all.any((drop) {
          final a = drop.at(time), b = drop.at(time + 1);
          return a.size > 4 && b.size > 4 && b.distance - a.distance > 30;
        }),
        isTrue,
        reason: 't=$time',
      );
    }
  });

  test('Damla geri sıçramadan kaybolur, izi ve kendisi camda kalır', () {
    for (final drop in GlassDrop.all) {
      final start = drop.period * (1 - drop.phase);
      expect(drop.at(start - .001).size, lessThan(.001));
      expect(drop.at(start + .001).size, lessThan(.001));
      var last = 0.0;
      for (var i = 1; i < 200; i++) {
        final frame = drop.at(start + drop.period * i / 200);
        expect(frame.distance, greaterThanOrEqualTo(last));
        expect(frame.trail, inInclusiveRange(0.0, frame.distance));
        expect(frame.size, inInclusiveRange(0.0, drop.radius));
        expect(drop.y * 228 + frame.distance + frame.size * 1.6, lessThan(228));
        last = frame.distance;
      }
      expect(last, closeTo(drop.travel, .001));
    }
  });

  testWidgets('Boş termosta da damlalar akar, azaltılmış harekette durur', (
    tester,
  ) async {
    for (final reduced in [false, true]) {
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(disableAnimations: reduced),
          child: view(progress: 0, totalMl: 0),
        ),
      );
      final start = painterOf(tester).time;
      await frames(tester, 55);
      final end = painterOf(tester).time;
      expect(end, reduced ? equals(start) : greaterThan(start + .9));
    }
    await tester.pumpWidget(const SizedBox());
  });
}
