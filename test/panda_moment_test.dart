import 'package:flutter_test/flutter_test.dart';
import 'package:hydrosen/features/thermos/celebrations/panda_moment.dart';

void main() {
  test('Panda bambuyu ısırırken veya kelebek konunca gözlerini kapatır', () {
    final original = PandaMoment.fireflies;
    addTearDown(() => PandaMoment.fireflies = original);
    PandaMoment.fireflies = false;
    expect(PandaMoment.blink(.37), isTrue);
    expect(PandaMoment.blink(.54), isFalse);
    expect(PandaMoment.blink(.66), isTrue);
    PandaMoment.fireflies = true;
    expect(PandaMoment.blink(.37), isFalse);
    expect(PandaMoment.blink(.54), isTrue);
    expect(PandaMoment.blink(.66), isFalse);
  });

  test('Panda inişte yüzey dalgasını başlatır ve durulur', () {
    expect(PandaMoment.lift(0), 0);
    expect(PandaMoment.lift(.205), closeTo(16, .001));
    expect(PandaMoment.lift(PandaMoment.landing), 0);
    expect(PandaMoment.lift(.385), closeTo(7, .001));
    expect(PandaMoment.ripple(.2, 0), 0);
    expect(PandaMoment.ripple(PandaMoment.landing, 0), 0);
    expect(PandaMoment.ripple(.35, 0), greaterThan(5));
    expect(PandaMoment.ripple(.35, 1), lessThan(-5));
    expect(PandaMoment.ripple(1, 0), 0);
    expect(PandaMoment.lift(1), 0);
  });
}
