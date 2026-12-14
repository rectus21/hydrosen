import '../l10n/l10n.dart';
import 'reminder_planner.dart';

/// Temalı "susadım" metinleri: seçili karakter konuşur. Metinler sıcak ve
/// kısa tutulur; suçlama, baskı ya da "unuttun" dili kullanılmaz.
///
/// Her satırda `{ad}` yer tutucusu vardır; mataranın adıyla (varsayılan tema
/// adı) doldurulur. Ada ek getirilmez (Türkçe ünlü uyumu bozulmasın diye).
class ReminderMessages {
  const ReminderMessages._();

  static String _tr(ReminderLine f) => f(trL10n, '{ad}');

  /// Temaya özel satırı olmayan temalar için (Türkçe, `{ad}` yer tutuculu).
  static final List<String> fallback = [
    for (final f in kFallbackReminderLines) _tr(f),
  ];

  /// Yok sayılan hatırlatmadan sonraki tek, daha yumuşak mesajlar (Türkçe).
  static final List<String> retry = [
    for (final f in kRetryReminderLines) _tr(f),
  ];

  /// Tema kimliği -> 2-3 kısa satır (Türkçe, `{ad}` yer tutuculu). Metinler
  /// `lib/l10n/app_tr.arb` / `app_en.arb` içindedir.
  static final Map<String, List<String>> byTheme = {
    for (final e in kThemeReminderLines.entries)
      e.key: [for (final f in e.value) _tr(f)],
  };

  /// Sıradaki satırı seçer ve mataranın adını ([name]) koyar. [index] her
  /// hatırlatmada artarak satırları sırayla döndürür (aynı metin üst üste
  /// gelmesin). Tema için satır yoksa genel satırlar kullanılır. [l10n]
  /// verilmezse Türkçe.
  static String pick({
    required String themeId,
    required String name,
    ReminderKind kind = ReminderKind.normal,
    int index = 0,
    AppLocalizations? l10n,
  }) {
    final l = l10n ?? trL10n;
    final lines = kind == ReminderKind.retry
        ? kRetryReminderLines
        : (kThemeReminderLines[themeId] ?? kFallbackReminderLines);
    return lines[index.abs() % lines.length](l, name);
  }

  /// Kutlama yazısı: yalnız kullanıcı bir ad verdiyse adı kullanır.
  static String celebration(String? customName, {AppLocalizations? l10n}) {
    final l = l10n ?? trL10n;
    return customName == null
        ? l.celebrationDefault
        : l.celebrationNamed(customName);
  }

  static String get defaultCelebration => trL10n.celebrationDefault;
}
