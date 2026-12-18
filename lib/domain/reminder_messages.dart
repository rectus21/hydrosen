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

  /// Use delivery time, including for notifications scheduled for tomorrow.
  static String atTime({
    required DateTime at,
    required String themeId,
    required String name,
    required AppLocalizations l10n,
    ReminderKind kind = ReminderKind.normal,
    int index = 0,
  }) {
    final l = l10n;
    if (kind == ReminderKind.retry) {
      return pick(
        themeId: themeId,
        name: name,
        kind: kind,
        index: index,
        l10n: l,
      );
    }
    final morning = at.hour >= 5 && at.hour < 11;
    final evening = at.hour >= 18 || at.hour < 5;
    final line = pick(
      themeId: themeId,
      name: name,
      index: index + at.day,
      l10n: l,
    );
    if (!morning && !evening) {
      if (themeId != 'panda') return line;
      return index.isEven ? l.remindPanda1(name) : l.remindFallback2(name);
    }
    // Alternate with the existing character lines on repeated reminders.
    if (index.isOdd) {
      if (themeId == 'panda') {
        return morning ? l.remindPanda1(name) : l.remindPanda2(name);
      }
      return line;
    }
    return switch (themeId) {
      'panda' => morning ? l.pandaEarly(name) : l.pandaLate(name),
      'kedi' || 'pofuduk' => morning ? l.catEarly(name) : l.catLate(name),
      'kurt' => morning ? l.wolfEarly(name) : l.wolfLate(name),
      'yesilelma' => morning ? l.appleEarly(name) : l.appleLate(name),
      _ => morning ? l.sipEarly(line) : l.sipLate(line),
    };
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
