import 'package:flutter/material.dart';
import 'package:hydrosen/app/clock_mascot.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrosen/app/brand_motion.dart';

void main() {
  Widget launch({bool ready = true, bool still = false}) => MediaQuery(
    data: MediaQueryData(disableAnimations: still),
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: HydroLaunch(
        ready: ready,
        child: const ColoredBox(color: Colors.white),
      ),
    ),
  );
  testWidgets('Reduced motion skips launch when ready', (tester) async {
    await tester.pumpWidget(launch(ready: false, still: true));
    expect(find.byType(LaunchFrame), findsOneWidget);
    expect(find.byType(ClockMascot), findsOneWidget);
    await tester.pumpWidget(launch(still: true));
    expect(find.byType(LaunchFrame), findsNothing);
  });
  testWidgets('Logo holds for slow startup, fades and never replays', (
    tester,
  ) async {
    await tester.pumpWidget(launch(ready: false));
    await tester.pump(const Duration(milliseconds: 520));
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    expect(find.byType(LaunchFrame), findsOneWidget);
    expect(find.byType(ClockMascot), findsOneWidget);
    await tester.pumpWidget(launch());
    await tester.pumpAndSettle();
    await tester.pumpWidget(launch());
    expect(find.byType(LaunchFrame), findsNothing);
  });
  testWidgets('Rapid tab changes end on latest page', (tester) async {
    Widget page(int n) => MaterialApp(
      home: PageArrival(page: n, child: Text('page $n')),
    );
    await tester.pumpWidget(page(0));
    await tester.pumpWidget(page(1));
    await tester.pump(const Duration(milliseconds: 60));
    await tester.pumpWidget(page(2));
    expect(find.text('page 1'), findsNothing);
    await tester.pumpAndSettle();
    expect(find.text('page 2'), findsOneWidget);
  });
}
