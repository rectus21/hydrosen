import 'package:flutter/widgets.dart';

import 'app_localizations.dart';
import 'generated_tables.dart';

export 'app_localizations.dart';
export 'generated_tables.dart';

/// Türkçe metinler (alan dili); bağlamsız (arka plan, test) yerler bunu kullanır.
AppLocalizations get trL10n => lookupAppLocalizations(const Locale('tr'));

/// Kodu (tr/en) olan dilin metinleri; bilinmeyen kod İngilizce.
AppLocalizations l10nFor(Locale locale) =>
    lookupAppLocalizations(Locale(locale.languageCode == 'tr' ? 'tr' : 'en'));

/// Boyama kodu gibi bağlamı olmayan yerler için etkin dil. Uygulama her
/// kurulumda günceller; başlangıç değeri Türkçedir.
abstract final class ActiveL10n {
  static AppLocalizations current = trL10n;
}

extension L10nContext on BuildContext {
  /// Etkin metinler. Yerelleştirme kurulu değilse (ör. çıplak MaterialApp'li
  /// testler) Türkçe döner.
  AppLocalizations get l10n => AppLocalizations.of(this) ?? trL10n;
}

extension AppL10nX on AppLocalizations {
  String monthName(int month) => switch (month) {
    1 => month01,
    2 => month02,
    3 => month03,
    4 => month04,
    5 => month05,
    6 => month06,
    7 => month07,
    8 => month08,
    9 => month09,
    10 => month10,
    11 => month11,
    _ => month12,
  };

  String monthShort(int month) => switch (month) {
    1 => monthShort01,
    2 => monthShort02,
    3 => monthShort03,
    4 => monthShort04,
    5 => monthShort05,
    6 => monthShort06,
    7 => monthShort07,
    8 => monthShort08,
    9 => monthShort09,
    10 => monthShort10,
    11 => monthShort11,
    _ => monthShort12,
  };

  /// [weekday]: DateTime.weekday (1 = Pazartesi).
  String weekdayShort(int weekday) => switch (weekday) {
    1 => weekdayShort1,
    2 => weekdayShort2,
    3 => weekdayShort3,
    4 => weekdayShort4,
    5 => weekdayShort5,
    6 => weekdayShort6,
    _ => weekdayShort7,
  };

  /// "23 Kas" / "Nov 23".
  String dayMonth(DateTime d) => dateDayMonth(d.day, monthShort(d.month));

  /// "23 Kasım 2026" / "November 23, 2026".
  String dateFull(DateTime d) => dateLong(d.day, monthName(d.month), d.year);

  /// Tema adı; bilinmeyen kimlikte [fallback].
  String themeName(String id, {String fallback = ''}) =>
      themeNameOrNull(this, id) ?? fallback;

  /// 1 ondalık basamaklı sayı, yerel ayraçla ("1,5" / "1.5"); tam sayıda ondalık yok.
  String decimal(double v) {
    final s = v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString();
    return s.replaceAll('.', decimalSeparator);
  }
}
