import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> openProfileSettings(WidgetTester tester) async {
  await tester.tap(find.text('Profil'));
  await tester.pumpAndSettle();
  final edit = find.byTooltip('Ayarları düzenle');
  await tester.scrollUntilVisible(
    edit,
    240,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
  await tester.tap(edit);
  await tester.pumpAndSettle();
}

Future<void> returnToDaily(WidgetTester tester) async {
  await tester.tap(find.byType(BackButton));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Günlük'));
  await tester.pumpAndSettle();
}
