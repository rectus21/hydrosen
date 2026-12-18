import 'dart:async';

import 'package:flutter/material.dart';

import 'app/app.dart';
import 'app/font_setup.dart';
import 'app/startup_error.dart';
import 'features/badges/badge_medallion.dart';
import 'services/notification_backend.dart';
import 'services/reminder_scheduler.dart';
import 'features/thermos/wolf_artwork.dart';
import 'features/thermos/celebrations/fx_sprites.dart';
import 'features/thermos/illustrated_artwork.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const _Boot());
}

/// Hatayı kaydeder ve yutar; süre dolarsa beklemeyi bırakır. Böylece tek bir
/// ek hazırlık (görsel, bildirim, saat dilimi) uygulamanın açılmasını
/// engelleyemez: eksik kalan parça için kod zaten yedek yola düşer.
Future<T?> _guard<T>(String name, Future<T> Function() step, Duration limit) {
  return Future<T>.sync(step)
      .timeout(limit)
      .then<T?>((v) => v)
      .catchError((Object e, StackTrace s) {
        debugPrint('Startup[$name]: $e');
        return null;
      });
}

/// İlk kare hemen çizilir (yükleme göstergesi); ağır hazırlık sonra yapılır.
/// Hazırlık sırasında beklenmedik bir hata olursa boş ekran yerine hata ekranı.
class _Boot extends StatefulWidget {
  const _Boot();

  @override
  State<_Boot> createState() => _BootState();
}

class _BootState extends State<_Boot> {
  ReminderScheduler? _scheduler;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    try {
      setUpBundledFonts();
      await _guard('badges', BadgeArt.load, const Duration(seconds: 5));
      // Bildirim/saat dilimi kurulumu başarısız olursa ya da takılırsa boş
      // arka uca düşer; uygulama yine açılır.
      final backend = await _guard<NotificationBackend>(
        'notifications',
        LocalNotificationsBackend.create,
        const Duration(seconds: 8),
      );
      if (!mounted) return;
      setState(() {
        _scheduler = ReminderScheduler(
          backend ?? const UnsupportedNotificationBackend(),
        );
      });
    } catch (e, s) {
      debugPrint('Startup: $e\n$s');
      if (mounted) setState(() => _error = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheduler = _scheduler;
    if (_error) {
      return StartupErrorScreen(
        onRetry: () {
          setState(() => _error = false);
          _start();
        },
      );
    }
    if (scheduler == null) {
      return const Directionality(
        textDirection: TextDirection.ltr,
        child: ColoredBox(
          color: Color(0xFFEAF6FF),
          child: Center(
            child: SizedBox.square(
              dimension: 72,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned.fill(
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      color: Color(0xFF1888C4),
                      backgroundColor: Color(0xFFD1E7F5),
                    ),
                  ),
                  Icon(
                    Icons.water_drop_rounded,
                    size: 40,
                    color: Color(0xFF1888C4),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    return HydroSenApp(
      reminderScheduler: scheduler,
      prepareTheme: (id) async {
        const limit = Duration(seconds: 8);
        await Future.wait([
          if (id == 'kurt')
            _guard('wolf', WolfArtwork.load, limit)
          else
            _guard(
              'illustrated',
              () => IllustratedArtwork.loadTheme(id),
              limit,
            ),
          _guard('fx', () => FxSprites.loadTheme(id), limit),
        ]);
      },
    );
  }
}
