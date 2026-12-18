import 'dart:io' show Platform;
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/widgets.dart' show InheritedWidget;
import 'package:sensors_plus/sensors_plus.dart';

/// Yerçekimi ekran düzlemine izdüşürülür. Ekran yataya yaklaştığında
/// küçük ölçüm hatalarının eğimi ters çevirmemesi için etki azalır.
double surfaceTilt(double x, double y, {required bool landscape}) {
  if (!x.isFinite || !y.isFinite) return 0;
  final vertical = landscape ? x : y;
  final horizontal = landscape ? -y : x;
  if (vertical.abs() < 0.5 || horizontal.abs() < 0.12) return 0;
  return math.atan2(-horizontal * vertical.sign, math.max(4.0, vertical.abs()));
}

/// Ölçümler saklanmaz. Web ve masaüstünde sürükleme kullanılabilir.
Stream<AccelerometerEvent>? phoneMotion() {
  if (kIsWeb || !(Platform.isAndroid || Platform.isIOS)) return null;
  return accelerometerEventStream(
    samplingPeriod: const Duration(milliseconds: 50),
  );
}

/// Önizleme veya testte gerçek sensörün yerine örnek veri sağlayabilir.
class MotionSource extends InheritedWidget {
  const MotionSource({super.key, required this.samples, required super.child});
  final Stream<AccelerometerEvent>? Function() samples;
  @override
  bool updateShouldNotify(MotionSource oldWidget) =>
      samples != oldWidget.samples;
}
