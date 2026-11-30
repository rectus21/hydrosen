import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrosen/app/app_look.dart';
import 'package:hydrosen/app/hydro_sheet.dart';
import 'package:hydrosen/app/hydro_toast.dart';
import 'package:hydrosen/app/rolling_number.dart';
import 'package:hydrosen/features/thermos/thermos_theme.dart';

void main() {
  testWidgets(
      'HydroToast tek aktif bildirim gösterir, dokununca ve süre dolunca kapanır',
      (tester) async {
    final look = AppLook.of(ThermosTheme.byId('klasik'));
    late BuildContext hostContext;

    await tester.pumpWidget(
      MaterialApp(
        theme: look.themeData,
        home: Scaffold(
          body: Builder(
            builder: (context) {
              hostContext = context;
              return const SizedBox.expand();
            },
          ),
        ),
      ),
    );

    HydroToast.show(
      hostContext,
      message: 'İlk bildirim',
      icon: Icons.info_outline,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 260));
    expect(HydroToast.isVisible, isTrue);
    expect(find.text('İlk bildirim'), findsOneWidget);

    // İkinci bildirim geldiğinde ilki yığılmadan kapanır.
    HydroToast.show(
      hostContext,
      message: 'İkinci bildirim',
      icon: Icons.check_circle_outline,
      tone: HydroToastTone.success,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 260));
    expect(find.text('İlk bildirim'), findsNothing);
    expect(find.text('İkinci bildirim'), findsOneWidget);

    // Dokununca kapanır.
    await tester.tap(find.text('İkinci bildirim'));
    await tester.pump();
    expect(HydroToast.isVisible, isFalse);
    expect(find.text('İkinci bildirim'), findsNothing);

    // Süre dolunca kendiliğinden kapanır.
    HydroToast.show(
      hostContext,
      message: 'Zamanlı bildirim',
      duration: const Duration(milliseconds: 800),
    );
    await tester.pump();
    expect(HydroToast.isVisible, isTrue);
    await tester.pump(const Duration(milliseconds: 900));
    expect(HydroToast.isVisible, isFalse);
    expect(find.text('Zamanlı bildirim'), findsNothing);
  });

  testWidgets(
      'HydroToast yukarı kaydırmayla kapanır ve unmount sonrası bekleyen zamanlayıcı bırakmaz',
      (tester) async {
    late BuildContext hostContext;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) {
              hostContext = context;
              return const SizedBox.expand();
            },
          ),
        ),
      ),
    );

    HydroToast.show(
      hostContext,
      message: 'Kaydırarak kapat',
      duration: const Duration(seconds: 10),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 260));
    expect(find.text('Kaydırarak kapat'), findsOneWidget);

    await tester.drag(find.text('Kaydırarak kapat'), const Offset(0, -40));
    await tester.pump();
    expect(HydroToast.isVisible, isFalse);

    // Host widget unmount edilirken aktif toast kalsa bile pending timer kalmamalı.
    HydroToast.show(
      hostContext,
      message: 'Unmount testi',
      duration: const Duration(seconds: 10),
    );
    await tester.pump();
    expect(HydroToast.isVisible, isTrue);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    expect(HydroToast.isVisible, isFalse);
  });

  testWidgets(
      'AnimatedIntText ileri/geri sayı geçişlerini akıcı tamamlar ve disableAnimations ile anında yerleşir',
      (tester) async {
    Widget buildCounter(int ml) => MaterialApp(
          home: Scaffold(
            body: Center(
              child: AnimatedIntText(
                value: ml,
                format: (v) => '$v / 2000 ml',
                style: const TextStyle(fontSize: 20),
              ),
            ),
          ),
        );

    await tester.pumpWidget(buildCounter(0));
    expect(find.text('0 / 2000 ml'), findsOneWidget);

    await tester.pumpWidget(buildCounter(200));
    await tester.pump(const Duration(milliseconds: 120));
    await tester.pumpAndSettle();
    expect(find.text('200 / 2000 ml'), findsOneWidget);

    await tester.pumpWidget(buildCounter(0));
    await tester.pumpAndSettle();
    expect(find.text('0 / 2000 ml'), findsOneWidget);

    // Erişilebilirlikte animasyonlar kapalıyken ilk karede hedef değere geçer.
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    await tester.pumpWidget(buildCounter(600));
    await tester.pump();
    expect(find.text('600 / 2000 ml'), findsOneWidget);
  });

  testWidgets('HydroSheet.show alt sayfayı açar ve kapatır', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: ElevatedButton(
                onPressed: () {
                  HydroSheet.show<void>(
                    context: context,
                    builder: (sheetCtx) => Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('Yaylı Alt Sayfa'),
                          TextButton(
                            onPressed: () => Navigator.of(sheetCtx).pop(),
                            child: const Text('Kapat'),
                          ),
                        ],
                      ),
                    ),
                  );
                },
                child: const Text('Aç'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Aç'));
    await tester.pumpAndSettle();
    expect(find.text('Yaylı Alt Sayfa'), findsOneWidget);

    await tester.tap(find.text('Kapat'));
    await tester.pumpAndSettle();
    expect(find.text('Yaylı Alt Sayfa'), findsNothing);
  });
}
