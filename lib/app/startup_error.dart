import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../l10n/l10n.dart';

/// Açılış sırasında beklenmedik bir hata olursa boş ekran yerine gösterilen
/// küçük ekran. Kendi MaterialApp'ini kurar; yerelleştirme kurulmadan çalışır.
class StartupErrorScreen extends StatelessWidget {
  const StartupErrorScreen({super.key, required this.onRetry, this.locale});

  final VoidCallback onRetry;
  final Locale? locale;

  @override
  Widget build(BuildContext context) {
    final l = l10nFor(locale ?? ui.PlatformDispatcher.instance.locale);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.water_drop_outlined, size: 48),
                const SizedBox(height: 16),
                Text(
                  l.startupErrorTitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(l.startupErrorBody, textAlign: TextAlign.center),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: onRetry,
                  child: Text(l.startupErrorRetry),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
