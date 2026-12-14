import 'dart:async';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

/// Testler ağa çıkmaz: Google yazı tipleri indirilmez, metin varsayılan test
/// yazı tipine düşer (aile adı yine temanınkidir). Yazı tipi kuran testler
/// testWidgets içinde çalışır; yükleme denemesi sahte zamanda kalır ve
/// çıktıyı kirletmez.
///
/// Cihaz dili her testte Türkçe (tr_TR) başlar; İngilizce sınayan testler
/// bunu kendisi değiştirir ya da uygulamada dili açıkça seçer.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  GoogleFonts.config.allowRuntimeFetching = false;
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    binding.platformDispatcher.localesTestValue = const [Locale('tr', 'TR')];
  });
  await testMain();
}
