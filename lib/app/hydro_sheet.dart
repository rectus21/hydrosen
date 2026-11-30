import 'package:flutter/material.dart';

/// Vaul-tarzı yaylı açılış/kapanış eğrisiyle modal alt sayfa yardımcısı.
abstract final class HydroSheet {
  static const Curve drawerCurve = Cubic(0.32, 0.72, 0.0, 1.0);

  static const AnimationStyle sheetAnimationStyle = AnimationStyle(
    duration: Duration(milliseconds: 340),
    reverseDuration: Duration(milliseconds: 230),
    curve: drawerCurve,
    reverseCurve: Curves.easeInCubic,
  );

  static Future<T?> show<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    bool showDragHandle = true,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: showDragHandle,
      enableDrag: true,
      sheetAnimationStyle: sheetAnimationStyle,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: builder,
    );
  }
}
