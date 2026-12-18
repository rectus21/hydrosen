import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrosen/domain/reminder_messages.dart';
import 'package:hydrosen/domain/reminder_planner.dart';
import 'package:hydrosen/l10n/l10n.dart';

import 'package:hydrosen/features/reminder/message_preview.dart';
import 'package:hydrosen/features/thermos/thermos_theme.dart';

void main() {
  testWidgets('Message samples stay in the phone preview', (tester) async {
    const phone = ValueKey('phone-preview');
    await tester.pumpWidget(
      MaterialApp(
        home: Align(
          alignment: Alignment.centerLeft,
          child: SizedBox(
            key: phone,
            width: 360,
            height: 590,
            child: MaterialApp(
              home: Scaffold(
                body: MessagePreview(
                  theme: ThermosTheme.byId('panda'),
                  name: 'Mimo',
                  now: DateTime(2026, 1, 1, 8),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(trL10n.pandaEarly('Mimo')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('sample-20')));
    await tester.pumpAndSettle();
    expect(find.text(trL10n.pandaLate('Mimo')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('sample-reminder')));
    await tester.pumpAndSettle();
    final banner = find.byKey(const ValueKey('reminder-banner'));
    expect(find.text(trL10n.pandaLate('Mimo')), findsNWidgets(2));
    final bounds = tester.getRect(find.byKey(phone));
    expect(tester.getRect(banner).right, lessThanOrEqualTo(bounds.right));
    await tester.tap(banner);
    await tester.pumpAndSettle();
    expect(banner, findsNothing);
  });
  test('Panda rotates messages without a daytime sleep prompt', () {
    for (final hour in [8, 14, 20]) {
      String line(int index) => ReminderMessages.atTime(
        at: DateTime(2026, 1, 6, hour),
        themeId: 'panda',
        name: 'Boncuk',
        l10n: trL10n,
        index: index,
      );
      expect(line(0), isNot(line(1)));
      if (hour < 18) expect(line(1), isNot(contains('mışıl')));
    }
  });
  for (final lang in ['tr', 'en']) {
    final l = l10nFor(Locale(lang));
    for (final id in [
      'panda',
      'kedi',
      'pofuduk',
      'kurt',
      'yesilelma',
      'unknown',
    ]) {
      test('$lang $id uses the local delivery hour and profile name', () {
        String message(int hour) => ReminderMessages.atTime(
          at: DateTime(2026, 1, 5, hour),
          themeId: id,
          name: 'Mimo',
          l10n: l,
        );
        final examples = {message(10), message(11), message(18)};
        expect(examples, hasLength(3));
        for (final text in examples) {
          expect(text, contains('Mimo'));
        }
        expect(message(17), message(11));
        expect(message(20), message(18));
      });
    }
    test('Retry stays gentle in $lang', () {
      expect(
        ReminderMessages.atTime(
          at: DateTime(2026, 1, 5, 8),
          themeId: 'panda',
          name: 'Mimo',
          l10n: l,
          kind: ReminderKind.retry,
          index: 1,
        ),
        l.remindRetry2('Mimo'),
      );
    });
  }
}
