import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrosen/app/startup_error.dart';

void main() {
  testWidgets('startup error screen shows localized text and retries', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      StartupErrorScreen(onRetry: () => taps++, locale: const Locale('en')),
    );
    expect(find.text('HydroSen could not start'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    expect(taps, 1);
    await tester.pumpWidget(
      StartupErrorScreen(onRetry: () => taps++, locale: const Locale('tr')),
    );
    expect(find.text('HydroSen açılamadı'), findsOneWidget);
  });
}
