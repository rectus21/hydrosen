import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('tr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In tr, this message translates to:
  /// **'HydroSen'**
  String get appTitle;

  /// No description provided for @cancel.
  ///
  /// In tr, this message translates to:
  /// **'Vazgeç'**
  String get cancel;

  /// No description provided for @add.
  ///
  /// In tr, this message translates to:
  /// **'Ekle'**
  String get add;

  /// No description provided for @save.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In tr, this message translates to:
  /// **'Sil'**
  String get delete;

  /// No description provided for @close.
  ///
  /// In tr, this message translates to:
  /// **'Kapat'**
  String get close;

  /// No description provided for @today.
  ///
  /// In tr, this message translates to:
  /// **'Bugün'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In tr, this message translates to:
  /// **'Dün'**
  String get yesterday;

  /// No description provided for @decimalSeparator.
  ///
  /// In tr, this message translates to:
  /// **','**
  String get decimalSeparator;

  /// No description provided for @amountOfGoal.
  ///
  /// In tr, this message translates to:
  /// **'{ml} / {goal} ml'**
  String amountOfGoal(int ml, int goal);

  /// No description provided for @mlValue.
  ///
  /// In tr, this message translates to:
  /// **'{ml} ml'**
  String mlValue(int ml);

  /// No description provided for @percentValue.
  ///
  /// In tr, this message translates to:
  /// **'%{p}'**
  String percentValue(int p);

  /// No description provided for @exampleAmount200.
  ///
  /// In tr, this message translates to:
  /// **'Örn. 200'**
  String get exampleAmount200;

  /// No description provided for @exampleAmount250.
  ///
  /// In tr, this message translates to:
  /// **'Örn. 250'**
  String get exampleAmount250;

  /// No description provided for @exampleContainerName.
  ///
  /// In tr, this message translates to:
  /// **'Örn. Şişe'**
  String get exampleContainerName;

  /// No description provided for @amountRangeError.
  ///
  /// In tr, this message translates to:
  /// **'1–{max} arasında bir sayı gir'**
  String amountRangeError(int max);

  /// No description provided for @amountRangeErrorMinMax.
  ///
  /// In tr, this message translates to:
  /// **'{min}–{max} arasında bir sayı gir'**
  String amountRangeErrorMinMax(int min, int max);

  /// No description provided for @month01.
  ///
  /// In tr, this message translates to:
  /// **'Ocak'**
  String get month01;

  /// No description provided for @month02.
  ///
  /// In tr, this message translates to:
  /// **'Şubat'**
  String get month02;

  /// No description provided for @month03.
  ///
  /// In tr, this message translates to:
  /// **'Mart'**
  String get month03;

  /// No description provided for @month04.
  ///
  /// In tr, this message translates to:
  /// **'Nisan'**
  String get month04;

  /// No description provided for @month05.
  ///
  /// In tr, this message translates to:
  /// **'Mayıs'**
  String get month05;

  /// No description provided for @month06.
  ///
  /// In tr, this message translates to:
  /// **'Haziran'**
  String get month06;

  /// No description provided for @month07.
  ///
  /// In tr, this message translates to:
  /// **'Temmuz'**
  String get month07;

  /// No description provided for @month08.
  ///
  /// In tr, this message translates to:
  /// **'Ağustos'**
  String get month08;

  /// No description provided for @month09.
  ///
  /// In tr, this message translates to:
  /// **'Eylül'**
  String get month09;

  /// No description provided for @month10.
  ///
  /// In tr, this message translates to:
  /// **'Ekim'**
  String get month10;

  /// No description provided for @month11.
  ///
  /// In tr, this message translates to:
  /// **'Kasım'**
  String get month11;

  /// No description provided for @month12.
  ///
  /// In tr, this message translates to:
  /// **'Aralık'**
  String get month12;

  /// No description provided for @monthShort01.
  ///
  /// In tr, this message translates to:
  /// **'Oca'**
  String get monthShort01;

  /// No description provided for @monthShort02.
  ///
  /// In tr, this message translates to:
  /// **'Şub'**
  String get monthShort02;

  /// No description provided for @monthShort03.
  ///
  /// In tr, this message translates to:
  /// **'Mar'**
  String get monthShort03;

  /// No description provided for @monthShort04.
  ///
  /// In tr, this message translates to:
  /// **'Nis'**
  String get monthShort04;

  /// No description provided for @monthShort05.
  ///
  /// In tr, this message translates to:
  /// **'May'**
  String get monthShort05;

  /// No description provided for @monthShort06.
  ///
  /// In tr, this message translates to:
  /// **'Haz'**
  String get monthShort06;

  /// No description provided for @monthShort07.
  ///
  /// In tr, this message translates to:
  /// **'Tem'**
  String get monthShort07;

  /// No description provided for @monthShort08.
  ///
  /// In tr, this message translates to:
  /// **'Ağu'**
  String get monthShort08;

  /// No description provided for @monthShort09.
  ///
  /// In tr, this message translates to:
  /// **'Eyl'**
  String get monthShort09;

  /// No description provided for @monthShort10.
  ///
  /// In tr, this message translates to:
  /// **'Eki'**
  String get monthShort10;

  /// No description provided for @monthShort11.
  ///
  /// In tr, this message translates to:
  /// **'Kas'**
  String get monthShort11;

  /// No description provided for @monthShort12.
  ///
  /// In tr, this message translates to:
  /// **'Ara'**
  String get monthShort12;

  /// No description provided for @weekdayShort1.
  ///
  /// In tr, this message translates to:
  /// **'Pzt'**
  String get weekdayShort1;

  /// No description provided for @weekdayShort2.
  ///
  /// In tr, this message translates to:
  /// **'Sal'**
  String get weekdayShort2;

  /// No description provided for @weekdayShort3.
  ///
  /// In tr, this message translates to:
  /// **'Çar'**
  String get weekdayShort3;

  /// No description provided for @weekdayShort4.
  ///
  /// In tr, this message translates to:
  /// **'Per'**
  String get weekdayShort4;

  /// No description provided for @weekdayShort5.
  ///
  /// In tr, this message translates to:
  /// **'Cum'**
  String get weekdayShort5;

  /// No description provided for @weekdayShort6.
  ///
  /// In tr, this message translates to:
  /// **'Cmt'**
  String get weekdayShort6;

  /// No description provided for @weekdayShort7.
  ///
  /// In tr, this message translates to:
  /// **'Paz'**
  String get weekdayShort7;

  /// No description provided for @dateDayMonth.
  ///
  /// In tr, this message translates to:
  /// **'{day} {month}'**
  String dateDayMonth(int day, String month);

  /// No description provided for @dateLong.
  ///
  /// In tr, this message translates to:
  /// **'{day} {month} {year}'**
  String dateLong(int day, String month, int year);

  /// No description provided for @monthYear.
  ///
  /// In tr, this message translates to:
  /// **'{month} {year}'**
  String monthYear(String month, int year);

  /// No description provided for @weekRangeSameMonth.
  ///
  /// In tr, this message translates to:
  /// **'{d1}–{d2} {month} {year}'**
  String weekRangeSameMonth(int d1, int d2, String month, int year);

  /// No description provided for @weekRangeDiffMonth.
  ///
  /// In tr, this message translates to:
  /// **'{d1} {m1} – {d2} {m2} {year}'**
  String weekRangeDiffMonth(int d1, String m1, int d2, String m2, int year);

  /// No description provided for @weekRangeDiffYear.
  ///
  /// In tr, this message translates to:
  /// **'{d1} {m1} {y1} – {d2} {m2} {y2}'**
  String weekRangeDiffYear(
    int d1,
    String m1,
    int y1,
    int d2,
    String m2,
    int y2,
  );

  /// No description provided for @navDaily.
  ///
  /// In tr, this message translates to:
  /// **'Günlük'**
  String get navDaily;

  /// No description provided for @navRecords.
  ///
  /// In tr, this message translates to:
  /// **'Kayıtlar'**
  String get navRecords;

  /// No description provided for @navReminder.
  ///
  /// In tr, this message translates to:
  /// **'Hatırlatıcı'**
  String get navReminder;

  /// No description provided for @navTheme.
  ///
  /// In tr, this message translates to:
  /// **'Tema'**
  String get navTheme;

  /// No description provided for @navProfile.
  ///
  /// In tr, this message translates to:
  /// **'Profil'**
  String get navProfile;

  /// No description provided for @tooltipSettings.
  ///
  /// In tr, this message translates to:
  /// **'Ayarlar'**
  String get tooltipSettings;

  /// No description provided for @recordsSaveFailed.
  ///
  /// In tr, this message translates to:
  /// **'Kayıtlar cihaza saklanamadı; uygulamayı kapatırsan kaybolabilir.'**
  String get recordsSaveFailed;

  /// No description provided for @goalPercentText.
  ///
  /// In tr, this message translates to:
  /// **'Günlük hedefin %{p}’i'**
  String goalPercentText(int p);

  /// No description provided for @customAmount.
  ///
  /// In tr, this message translates to:
  /// **'Özel miktar'**
  String get customAmount;

  /// No description provided for @customAmountTitle.
  ///
  /// In tr, this message translates to:
  /// **'Özel miktar (ml)'**
  String get customAmountTitle;

  /// No description provided for @quickRemove1.
  ///
  /// In tr, this message translates to:
  /// **'−1 bardak'**
  String get quickRemove1;

  /// No description provided for @quickAdd1.
  ///
  /// In tr, this message translates to:
  /// **'+1 bardak'**
  String get quickAdd1;

  /// No description provided for @quickAdd2.
  ///
  /// In tr, this message translates to:
  /// **'+2 bardak'**
  String get quickAdd2;

  /// No description provided for @quickDrink.
  ///
  /// In tr, this message translates to:
  /// **'İç'**
  String get quickDrink;

  /// No description provided for @myContainers.
  ///
  /// In tr, this message translates to:
  /// **'Kaplarım'**
  String get myContainers;

  /// No description provided for @drinkTypeLabel.
  ///
  /// In tr, this message translates to:
  /// **'İçecek'**
  String get drinkTypeLabel;

  /// No description provided for @drinkWater.
  ///
  /// In tr, this message translates to:
  /// **'Su'**
  String get drinkWater;

  /// No description provided for @drinkMineral.
  ///
  /// In tr, this message translates to:
  /// **'Maden suyu'**
  String get drinkMineral;

  /// No description provided for @drinkAyran.
  ///
  /// In tr, this message translates to:
  /// **'Ayran'**
  String get drinkAyran;

  /// No description provided for @drinkTea.
  ///
  /// In tr, this message translates to:
  /// **'Çay'**
  String get drinkTea;

  /// No description provided for @drinkCoffee.
  ///
  /// In tr, this message translates to:
  /// **'Kahve'**
  String get drinkCoffee;

  /// No description provided for @drinkWaterLower.
  ///
  /// In tr, this message translates to:
  /// **'su'**
  String get drinkWaterLower;

  /// No description provided for @drinkMineralLower.
  ///
  /// In tr, this message translates to:
  /// **'maden suyu'**
  String get drinkMineralLower;

  /// No description provided for @drinkAyranLower.
  ///
  /// In tr, this message translates to:
  /// **'ayran'**
  String get drinkAyranLower;

  /// No description provided for @drinkTeaLower.
  ///
  /// In tr, this message translates to:
  /// **'çay'**
  String get drinkTeaLower;

  /// No description provided for @drinkCoffeeLower.
  ///
  /// In tr, this message translates to:
  /// **'kahve'**
  String get drinkCoffeeLower;

  /// No description provided for @entryTitleCounted.
  ///
  /// In tr, this message translates to:
  /// **'{ml} ml {drink} · {counted} ml sayıldı'**
  String entryTitleCounted(int ml, String drink, int counted);

  /// No description provided for @countedHint.
  ///
  /// In tr, this message translates to:
  /// **'{ml} ml {drink} · {counted} ml sayılır'**
  String countedHint(int ml, String drink, int counted);

  /// No description provided for @deleteEntryTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Kaydı sil'**
  String get deleteEntryTooltip;

  /// No description provided for @containerGlass.
  ///
  /// In tr, this message translates to:
  /// **'Bardak'**
  String get containerGlass;

  /// No description provided for @containerMug.
  ///
  /// In tr, this message translates to:
  /// **'Kupa'**
  String get containerMug;

  /// No description provided for @containerBottle.
  ///
  /// In tr, this message translates to:
  /// **'Matara'**
  String get containerBottle;

  /// No description provided for @entryEditTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kaydı düzenle'**
  String get entryEditTitle;

  /// No description provided for @entryAddTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt ekle'**
  String get entryAddTitle;

  /// No description provided for @entryAmountLabel.
  ///
  /// In tr, this message translates to:
  /// **'Miktar (ml)'**
  String get entryAmountLabel;

  /// No description provided for @entryDayAndTime.
  ///
  /// In tr, this message translates to:
  /// **'Gün ve saat'**
  String get entryDayAndTime;

  /// No description provided for @entryPickDay.
  ///
  /// In tr, this message translates to:
  /// **'Gün seç'**
  String get entryPickDay;

  /// No description provided for @entryPickTime.
  ///
  /// In tr, this message translates to:
  /// **'Saat seç'**
  String get entryPickTime;

  /// No description provided for @entryFutureError.
  ///
  /// In tr, this message translates to:
  /// **'Gelecek bir saat seçemezsin'**
  String get entryFutureError;

  /// No description provided for @recordsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Su kayıtları'**
  String get recordsTitle;

  /// No description provided for @periodAverage.
  ///
  /// In tr, this message translates to:
  /// **'Günlük ortalama'**
  String get periodAverage;

  /// No description provided for @periodGoals.
  ///
  /// In tr, this message translates to:
  /// **'Hedefe ulaşılan gün'**
  String get periodGoals;

  /// No description provided for @recordsWeekly.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık'**
  String get recordsWeekly;

  /// No description provided for @recordsMonthly.
  ///
  /// In tr, this message translates to:
  /// **'Aylık'**
  String get recordsMonthly;

  /// No description provided for @previousPeriod.
  ///
  /// In tr, this message translates to:
  /// **'Önceki dönem'**
  String get previousPeriod;

  /// No description provided for @nextPeriod.
  ///
  /// In tr, this message translates to:
  /// **'Sonraki dönem'**
  String get nextPeriod;

  /// No description provided for @weeklyProgress.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık ilerleme'**
  String get weeklyProgress;

  /// No description provided for @dailyGoalMl.
  ///
  /// In tr, this message translates to:
  /// **'Günlük hedef {goal} ml'**
  String dailyGoalMl(int goal);

  /// No description provided for @tapDayHint.
  ///
  /// In tr, this message translates to:
  /// **'Ayrıntılar için bir güne dokun'**
  String get tapDayHint;

  /// No description provided for @protectedSuffix.
  ///
  /// In tr, this message translates to:
  /// **', korundu'**
  String get protectedSuffix;

  /// No description provided for @monthlyView.
  ///
  /// In tr, this message translates to:
  /// **'Aylık görünüm'**
  String get monthlyView;

  /// No description provided for @dayProtectedNote.
  ///
  /// In tr, this message translates to:
  /// **'Korundu: kaçırma hakkın kullanıldı, seri devam ediyor.'**
  String get dayProtectedNote;

  /// No description provided for @noEntriesForDay.
  ///
  /// In tr, this message translates to:
  /// **'Bu gün için su kaydı yok.'**
  String get noEntriesForDay;

  /// No description provided for @addEntryButton.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt ekle'**
  String get addEntryButton;

  /// No description provided for @compactThousands.
  ///
  /// In tr, this message translates to:
  /// **'{value}k'**
  String compactThousands(String value);

  /// No description provided for @reminderPreview.
  ///
  /// In tr, this message translates to:
  /// **'Bildirim önizlemesi'**
  String get reminderPreview;

  /// No description provided for @reminderTry.
  ///
  /// In tr, this message translates to:
  /// **'Örneği göster'**
  String get reminderTry;

  /// No description provided for @sipMorning.
  ///
  /// In tr, this message translates to:
  /// **'Sabah'**
  String get sipMorning;

  /// No description provided for @sipDay.
  ///
  /// In tr, this message translates to:
  /// **'Gündüz'**
  String get sipDay;

  /// No description provided for @sipEvening.
  ///
  /// In tr, this message translates to:
  /// **'Akşam'**
  String get sipEvening;

  /// No description provided for @sipEarly.
  ///
  /// In tr, this message translates to:
  /// **'Günaydın! {line}'**
  String sipEarly(String line);

  /// No description provided for @sipLate.
  ///
  /// In tr, this message translates to:
  /// **'İyi akşamlar! {line}'**
  String sipLate(String line);

  /// No description provided for @pandaEarly.
  ///
  /// In tr, this message translates to:
  /// **'{name} bambuların arasında uyandı. Güne bir yudum suyla başlayalım mı?'**
  String pandaEarly(String name);

  /// No description provided for @pandaLate.
  ///
  /// In tr, this message translates to:
  /// **'{name} ateş böceklerini izliyor. Beraber bir su molası verelim mi?'**
  String pandaLate(String name);

  /// No description provided for @catEarly.
  ///
  /// In tr, this message translates to:
  /// **'{name} gerindi, patilerini uzattı. Miyav, bir yudum su?'**
  String catEarly(String name);

  /// No description provided for @catLate.
  ///
  /// In tr, this message translates to:
  /// **'{name} minderine kıvrıldı. Mırrr, bir yudum suya ne dersin?'**
  String catLate(String name);

  /// No description provided for @wolfEarly.
  ///
  /// In tr, this message translates to:
  /// **'{name} ormanda sabah izinde. Pınarda bir su molası?'**
  String wolfEarly(String name);

  /// No description provided for @wolfLate.
  ///
  /// In tr, this message translates to:
  /// **'{name} ay ışığında sürüyü topladı. Su molasına katılır mısın?'**
  String wolfLate(String name);

  /// No description provided for @appleEarly.
  ///
  /// In tr, this message translates to:
  /// **'{name} sabah çiyiyle parlıyor. Bir yudum suyla tazelenelim mi?'**
  String appleEarly(String name);

  /// No description provided for @appleLate.
  ///
  /// In tr, this message translates to:
  /// **'{name} dalında hafifçe sallanıyor. Birlikte bir yudum su içelim mi?'**
  String appleLate(String name);

  /// No description provided for @reminderTitle.
  ///
  /// In tr, this message translates to:
  /// **'Su hatırlatıcısı'**
  String get reminderTitle;

  /// No description provided for @reminderOn.
  ///
  /// In tr, this message translates to:
  /// **'Hatırlatıcı açık'**
  String get reminderOn;

  /// No description provided for @reminderOnSub.
  ///
  /// In tr, this message translates to:
  /// **'Karakterin susayınca sana nazikçe haber verir'**
  String get reminderOnSub;

  /// No description provided for @reminderStart.
  ///
  /// In tr, this message translates to:
  /// **'Başlangıç'**
  String get reminderStart;

  /// No description provided for @reminderEnd.
  ///
  /// In tr, this message translates to:
  /// **'Bitiş'**
  String get reminderEnd;

  /// No description provided for @reminderStartHelp.
  ///
  /// In tr, this message translates to:
  /// **'Başlangıç saati'**
  String get reminderStartHelp;

  /// No description provided for @reminderEndHelp.
  ///
  /// In tr, this message translates to:
  /// **'Bitiş saati'**
  String get reminderEndHelp;

  /// No description provided for @reminderInterval.
  ///
  /// In tr, this message translates to:
  /// **'Tekrarlama sıklığı'**
  String get reminderInterval;

  /// No description provided for @interval30.
  ///
  /// In tr, this message translates to:
  /// **'30 dakikada bir'**
  String get interval30;

  /// No description provided for @interval60.
  ///
  /// In tr, this message translates to:
  /// **'1 saatte bir'**
  String get interval60;

  /// No description provided for @interval90.
  ///
  /// In tr, this message translates to:
  /// **'1,5 saatte bir'**
  String get interval90;

  /// No description provided for @interval120.
  ///
  /// In tr, this message translates to:
  /// **'2 saatte bir'**
  String get interval120;

  /// No description provided for @interval180.
  ///
  /// In tr, this message translates to:
  /// **'3 saatte bir'**
  String get interval180;

  /// No description provided for @nextReminderNone.
  ///
  /// In tr, this message translates to:
  /// **'Sonraki hatırlatma: yok'**
  String get nextReminderNone;

  /// No description provided for @nextReminderNow.
  ///
  /// In tr, this message translates to:
  /// **'Sonraki hatırlatma: şimdi'**
  String get nextReminderNow;

  /// No description provided for @nextReminderAt.
  ///
  /// In tr, this message translates to:
  /// **'Sonraki hatırlatma: {time}'**
  String nextReminderAt(String time);

  /// No description provided for @nextReminderTomorrow.
  ///
  /// In tr, this message translates to:
  /// **'Sonraki hatırlatma: Yarın {time}'**
  String nextReminderTomorrow(String time);

  /// No description provided for @firstReminderAt.
  ///
  /// In tr, this message translates to:
  /// **'İlk hatırlatma: {time}'**
  String firstReminderAt(String time);

  /// No description provided for @firstReminderTomorrow.
  ///
  /// In tr, this message translates to:
  /// **'İlk hatırlatma: yarın {time}'**
  String firstReminderTomorrow(String time);

  /// No description provided for @hintGoalReached.
  ///
  /// In tr, this message translates to:
  /// **'Bugünkü hedef tamam, bugün sessiz kalıyorum. Aferin!'**
  String get hintGoalReached;

  /// No description provided for @hintCapReached.
  ///
  /// In tr, this message translates to:
  /// **'Bugünlük hatırlatmalar tamam.'**
  String get hintCapReached;

  /// No description provided for @hintEndOfDay.
  ///
  /// In tr, this message translates to:
  /// **'Bugünlük bu kadar, iyi dinlenmeler.'**
  String get hintEndOfDay;

  /// No description provided for @hintInvalidWindow.
  ///
  /// In tr, this message translates to:
  /// **'Uyanık saatleri biraz genişletirsen hatırlatma gelir.'**
  String get hintInvalidWindow;

  /// No description provided for @hintRetry.
  ///
  /// In tr, this message translates to:
  /// **'Yumuşak bir hatırlatma: bir yudum içmediysen sorarım.'**
  String get hintRetry;

  /// No description provided for @hintNormal.
  ///
  /// In tr, this message translates to:
  /// **'Son içtiğin andan itibaren sayılır.'**
  String get hintNormal;

  /// No description provided for @reminderOff.
  ///
  /// In tr, this message translates to:
  /// **'Hatırlatıcı kapalı'**
  String get reminderOff;

  /// No description provided for @reminderOffHint.
  ///
  /// In tr, this message translates to:
  /// **'Açmak için yukarıdaki anahtarı kullan.'**
  String get reminderOffHint;

  /// No description provided for @stopAtGoal.
  ///
  /// In tr, this message translates to:
  /// **'Hedefe ulaşınca sus'**
  String get stopAtGoal;

  /// No description provided for @stopAtGoalSub.
  ///
  /// In tr, this message translates to:
  /// **'Günlük hedef tamamlanınca o gün hatırlatma gelmez'**
  String get stopAtGoalSub;

  /// No description provided for @dailyMax.
  ///
  /// In tr, this message translates to:
  /// **'Günlük en fazla'**
  String get dailyMax;

  /// No description provided for @dailyCapCount.
  ///
  /// In tr, this message translates to:
  /// **'{n} hatırlatma'**
  String dailyCapCount(int n);

  /// No description provided for @decrease.
  ///
  /// In tr, this message translates to:
  /// **'Azalt'**
  String get decrease;

  /// No description provided for @increase.
  ///
  /// In tr, this message translates to:
  /// **'Artır'**
  String get increase;

  /// No description provided for @phoneNotifications.
  ///
  /// In tr, this message translates to:
  /// **'Telefon bildirimi'**
  String get phoneNotifications;

  /// No description provided for @phoneNotifGranted.
  ///
  /// In tr, this message translates to:
  /// **'Açık. Uygulama kapalıyken de hatırlatma gelir.'**
  String get phoneNotifGranted;

  /// No description provided for @phoneNotifDenied.
  ///
  /// In tr, this message translates to:
  /// **'Bildirim izni kapalı. Telefon ayarlarında HydroSen için bildirimleri açarsan hatırlatma gelir.'**
  String get phoneNotifDenied;

  /// No description provided for @phoneNotifAsk.
  ///
  /// In tr, this message translates to:
  /// **'Hatırlatıcıyı açınca bildirim izni istenir.'**
  String get phoneNotifAsk;

  /// No description provided for @browserNotifications.
  ///
  /// In tr, this message translates to:
  /// **'Tarayıcı bildirimi'**
  String get browserNotifications;

  /// No description provided for @browserNotifGranted.
  ///
  /// In tr, this message translates to:
  /// **'Açık. Sekme arka plandayken bildirim gelir.'**
  String get browserNotifGranted;

  /// No description provided for @browserNotifDenied.
  ///
  /// In tr, this message translates to:
  /// **'Tarayıcı bildirimi engelledi. Adres çubuğundaki kilit simgesinden izin verebilirsin.'**
  String get browserNotifDenied;

  /// No description provided for @browserNotifAsk.
  ///
  /// In tr, this message translates to:
  /// **'Bu sekme arka plandayken de haber vermemi ister misin?'**
  String get browserNotifAsk;

  /// No description provided for @allowNotifications.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimlere izin ver'**
  String get allowNotifications;

  /// No description provided for @reminderFooterPhone.
  ///
  /// In tr, this message translates to:
  /// **'Uygulama açıkken hatırlatma ekranda görünür; kapalıyken telefon bildirimi gelir. Zamanlar birkaç dakika kayabilir.'**
  String get reminderFooterPhone;

  /// No description provided for @reminderFooterWeb.
  ///
  /// In tr, this message translates to:
  /// **'Hatırlatmalar uygulama açıkken görünür. Telefonda arka plan bildirimi, uygulama telefona kurulunca eklenecek.'**
  String get reminderFooterWeb;

  /// No description provided for @windowErrRange.
  ///
  /// In tr, this message translates to:
  /// **'Saat 00:00 ile 23:59 arasında olmalı.'**
  String get windowErrRange;

  /// No description provided for @windowErrEndBeforeStart.
  ///
  /// In tr, this message translates to:
  /// **'Bitiş saati başlangıçtan sonra olmalı.'**
  String get windowErrEndBeforeStart;

  /// No description provided for @windowErrTooShort.
  ///
  /// In tr, this message translates to:
  /// **'Uyanık saatler en az 30 dakika olmalı.'**
  String get windowErrTooShort;

  /// No description provided for @notificationTitle.
  ///
  /// In tr, this message translates to:
  /// **'HydroSen'**
  String get notificationTitle;

  /// No description provided for @notificationChannelName.
  ///
  /// In tr, this message translates to:
  /// **'Su hatırlatıcı'**
  String get notificationChannelName;

  /// No description provided for @notificationChannelDescription.
  ///
  /// In tr, this message translates to:
  /// **'Karakterin susayınca gönderdiği hatırlatmalar'**
  String get notificationChannelDescription;

  /// No description provided for @themePickTitle.
  ///
  /// In tr, this message translates to:
  /// **'Tema seç'**
  String get themePickTitle;

  /// No description provided for @filterAll.
  ///
  /// In tr, this message translates to:
  /// **'Tümü'**
  String get filterAll;

  /// No description provided for @filterFavorites.
  ///
  /// In tr, this message translates to:
  /// **'Favoriler'**
  String get filterFavorites;

  /// No description provided for @favoriteHintText.
  ///
  /// In tr, this message translates to:
  /// **'Uzun bas: favorilere ekle'**
  String get favoriteHintText;

  /// No description provided for @favoriteHintSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Gizlemek için dokun'**
  String get favoriteHintSemantics;

  /// No description provided for @favoriteAdded.
  ///
  /// In tr, this message translates to:
  /// **'Favorilere eklendi'**
  String get favoriteAdded;

  /// No description provided for @favoriteRemoved.
  ///
  /// In tr, this message translates to:
  /// **'Favorilerden çıkarıldı'**
  String get favoriteRemoved;

  /// No description provided for @favoriteValue.
  ///
  /// In tr, this message translates to:
  /// **'favori'**
  String get favoriteValue;

  /// No description provided for @removeFromFavorites.
  ///
  /// In tr, this message translates to:
  /// **'{name} favorilerden çıkar'**
  String removeFromFavorites(String name);

  /// No description provided for @addToFavorites.
  ///
  /// In tr, this message translates to:
  /// **'{name} favorilere ekle'**
  String addToFavorites(String name);

  /// No description provided for @catAnimals.
  ///
  /// In tr, this message translates to:
  /// **'Hayvanlar'**
  String get catAnimals;

  /// No description provided for @catFruitsTreats.
  ///
  /// In tr, this message translates to:
  /// **'Meyve ve tatlılar'**
  String get catFruitsTreats;

  /// No description provided for @catSports.
  ///
  /// In tr, this message translates to:
  /// **'Spor'**
  String get catSports;

  /// No description provided for @catFantasySpace.
  ///
  /// In tr, this message translates to:
  /// **'Fantastik ve uzay'**
  String get catFantasySpace;

  /// No description provided for @catNatureSeasons.
  ///
  /// In tr, this message translates to:
  /// **'Doğa ve mevsim'**
  String get catNatureSeasons;

  /// No description provided for @catOther.
  ///
  /// In tr, this message translates to:
  /// **'Diğer'**
  String get catOther;

  /// No description provided for @shapeChubby.
  ///
  /// In tr, this message translates to:
  /// **'Tombul'**
  String get shapeChubby;

  /// No description provided for @shapeSlim.
  ///
  /// In tr, this message translates to:
  /// **'İnce'**
  String get shapeSlim;

  /// No description provided for @themeMoreSettings.
  ///
  /// In tr, this message translates to:
  /// **'Kutlama, yazı tipi ve ayrıntılı görünüm ayarları'**
  String get themeMoreSettings;

  /// No description provided for @profileTitle.
  ///
  /// In tr, this message translates to:
  /// **'Profil'**
  String get profileTitle;

  /// No description provided for @personalSettings.
  ///
  /// In tr, this message translates to:
  /// **'Kişisel ayarlar'**
  String get personalSettings;

  /// No description provided for @dailyGoal.
  ///
  /// In tr, this message translates to:
  /// **'Günlük hedef'**
  String get dailyGoal;

  /// No description provided for @glassSize.
  ///
  /// In tr, this message translates to:
  /// **'Bardak boyu'**
  String get glassSize;

  /// No description provided for @themeLabel.
  ///
  /// In tr, this message translates to:
  /// **'Tema'**
  String get themeLabel;

  /// No description provided for @editSettings.
  ///
  /// In tr, this message translates to:
  /// **'Ayarları düzenle'**
  String get editSettings;

  /// No description provided for @widgetSoonTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ana ekran widget\'ı (yakında)'**
  String get widgetSoonTitle;

  /// No description provided for @widgetSoonBody.
  ///
  /// In tr, this message translates to:
  /// **'Karakterin ve bugünkü suyun telefonun ana ekranında görünecek. Widget telefon sürümüyle gelecek.'**
  String get widgetSoonBody;

  /// No description provided for @widgetPreviewSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Ana ekran widget önizlemesi, {size}: {name}, {amount}, yüzde {percent}, {streak}'**
  String widgetPreviewSemantics(
    String size,
    String name,
    String amount,
    int percent,
    String streak,
  );

  /// No description provided for @widgetStreakDay.
  ///
  /// In tr, this message translates to:
  /// **'{n}. gün'**
  String widgetStreakDay(int n);

  /// No description provided for @widgetStreakNew.
  ///
  /// In tr, this message translates to:
  /// **'Yeni seri'**
  String get widgetStreakNew;

  /// No description provided for @languageTitle.
  ///
  /// In tr, this message translates to:
  /// **'Dil / Language'**
  String get languageTitle;

  /// No description provided for @languageSystem.
  ///
  /// In tr, this message translates to:
  /// **'Sistem dili'**
  String get languageSystem;

  /// No description provided for @languageTurkish.
  ///
  /// In tr, this message translates to:
  /// **'Türkçe'**
  String get languageTurkish;

  /// No description provided for @languageEnglish.
  ///
  /// In tr, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @settingsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ayarlar'**
  String get settingsTitle;

  /// No description provided for @settingsSaveFailed.
  ///
  /// In tr, this message translates to:
  /// **'Ayarlar cihaza saklanamadı; uygulamayı kapatırsan kaybolabilir.'**
  String get settingsSaveFailed;

  /// No description provided for @bottleShape.
  ///
  /// In tr, this message translates to:
  /// **'Termos biçimi'**
  String get bottleShape;

  /// No description provided for @characterSpeech.
  ///
  /// In tr, this message translates to:
  /// **'Karakter konuşma baloncukları'**
  String get characterSpeech;

  /// No description provided for @waterSound.
  ///
  /// In tr, this message translates to:
  /// **'Su ekleme sesi'**
  String get waterSound;

  /// No description provided for @animatedCelebrations.
  ///
  /// In tr, this message translates to:
  /// **'Hareketli kutlamalar'**
  String get animatedCelebrations;

  /// No description provided for @animatedCelebrationsSub.
  ///
  /// In tr, this message translates to:
  /// **'Hedefe ulaşınca karakter hareket eder'**
  String get animatedCelebrationsSub;

  /// No description provided for @containersSub.
  ///
  /// In tr, this message translates to:
  /// **'Özel miktar penceresinde tek dokunuşla seçersin.'**
  String get containersSub;

  /// No description provided for @editContainerTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Kabı düzenle'**
  String get editContainerTooltip;

  /// No description provided for @deleteContainerTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Kabı sil'**
  String get deleteContainerTooltip;

  /// No description provided for @keepOneContainer.
  ///
  /// In tr, this message translates to:
  /// **'En az bir kap kalmalı'**
  String get keepOneContainer;

  /// No description provided for @addContainer.
  ///
  /// In tr, this message translates to:
  /// **'Kap ekle'**
  String get addContainer;

  /// No description provided for @enterAName.
  ///
  /// In tr, this message translates to:
  /// **'Bir ad yaz'**
  String get enterAName;

  /// No description provided for @containerNameLabel.
  ///
  /// In tr, this message translates to:
  /// **'Ad'**
  String get containerNameLabel;

  /// No description provided for @nameYourBuddy.
  ///
  /// In tr, this message translates to:
  /// **'Karakterine bir isim ver'**
  String get nameYourBuddy;

  /// No description provided for @themeNameNow.
  ///
  /// In tr, this message translates to:
  /// **'{theme} temasının adı şimdi: {name}'**
  String themeNameNow(String theme, String name);

  /// No description provided for @bottleNameLabel.
  ///
  /// In tr, this message translates to:
  /// **'Matara adı'**
  String get bottleNameLabel;

  /// No description provided for @bottleNameHelper.
  ///
  /// In tr, this message translates to:
  /// **'Boş bırakırsan ad \"{name}\" olur.'**
  String bottleNameHelper(String name);

  /// No description provided for @nameBackToTheme.
  ///
  /// In tr, this message translates to:
  /// **'İsim tema adına döndü: {name}.'**
  String nameBackToTheme(String name);

  /// No description provided for @nameSaved.
  ///
  /// In tr, this message translates to:
  /// **'Güzel isim! {name} artık seninle.'**
  String nameSaved(String name);

  /// No description provided for @nameTooLong.
  ///
  /// In tr, this message translates to:
  /// **'Bu isim biraz uzun oldu. En fazla {max} harf olabilir.'**
  String nameTooLong(int max);

  /// No description provided for @nameInappropriate.
  ///
  /// In tr, this message translates to:
  /// **'Bu ismi kullanamıyoruz. Başka güzel bir isim bulalım mı?'**
  String get nameInappropriate;

  /// No description provided for @nameInvalidChars.
  ///
  /// In tr, this message translates to:
  /// **'İsimde sadece harf, rakam ve boşluk olabilir.'**
  String get nameInvalidChars;

  /// No description provided for @backupTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yedekle ve geri yükle'**
  String get backupTitle;

  /// No description provided for @backupBody.
  ///
  /// In tr, this message translates to:
  /// **'Kayıtların, ayarların ve rozetlerin tek bir dosyada saklanır; istediğin zaman geri yükleyebilirsin.'**
  String get backupBody;

  /// No description provided for @backupCreate.
  ///
  /// In tr, this message translates to:
  /// **'Yedek dosyası oluştur'**
  String get backupCreate;

  /// No description provided for @backupRestore.
  ///
  /// In tr, this message translates to:
  /// **'Yedekten geri yükle'**
  String get backupRestore;

  /// No description provided for @backupReady.
  ///
  /// In tr, this message translates to:
  /// **'Yedek dosyası hazır: {name}'**
  String backupReady(String name);

  /// No description provided for @backupFailed.
  ///
  /// In tr, this message translates to:
  /// **'Yedek dosyası oluşturulamadı. Tekrar dene.'**
  String get backupFailed;

  /// No description provided for @backupExportLater.
  ///
  /// In tr, this message translates to:
  /// **'Yedek dosyası telefon sürümüyle gelecek.'**
  String get backupExportLater;

  /// No description provided for @backupRestoreLater.
  ///
  /// In tr, this message translates to:
  /// **'Geri yükleme telefon sürümüyle gelecek.'**
  String get backupRestoreLater;

  /// No description provided for @backupRestored.
  ///
  /// In tr, this message translates to:
  /// **'Yedek geri yüklendi.'**
  String get backupRestored;

  /// No description provided for @backupConfirmTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yedek geri yüklensin mi?'**
  String get backupConfirmTitle;

  /// No description provided for @backupConfirmBody.
  ///
  /// In tr, this message translates to:
  /// **'Mevcut verilerin yerini alır.'**
  String get backupConfirmBody;

  /// No description provided for @backupConfirmOk.
  ///
  /// In tr, this message translates to:
  /// **'Geri yükle'**
  String get backupConfirmOk;

  /// No description provided for @backupSummaryEntries.
  ///
  /// In tr, this message translates to:
  /// **'{n} kayıt'**
  String backupSummaryEntries(int n);

  /// No description provided for @backupSummaryBadges.
  ///
  /// In tr, this message translates to:
  /// **'{n} rozet'**
  String backupSummaryBadges(int n);

  /// No description provided for @backupErrNotBackup.
  ///
  /// In tr, this message translates to:
  /// **'Bu dosya bir HydroSen yedeği gibi görünmüyor. Hiçbir şey değişmedi.'**
  String get backupErrNotBackup;

  /// No description provided for @backupErrCorrupt.
  ///
  /// In tr, this message translates to:
  /// **'Yedek dosyası bozuk ya da eksik. Hiçbir şey değişmedi.'**
  String get backupErrCorrupt;

  /// No description provided for @backupErrTooBig.
  ///
  /// In tr, this message translates to:
  /// **'Bu dosya çok büyük. Hiçbir şey değişmedi.'**
  String get backupErrTooBig;

  /// No description provided for @backupErrNewer.
  ///
  /// In tr, this message translates to:
  /// **'Bu yedek HydroSen\'in daha yeni bir sürümüyle alınmış. Uygulamayı güncelleyip tekrar dene. Hiçbir şey değişmedi.'**
  String get backupErrNewer;

  /// No description provided for @backupErrRestoreFailed.
  ///
  /// In tr, this message translates to:
  /// **'Geri yükleme yapılamadı, verilerin olduğu gibi duruyor.'**
  String get backupErrRestoreFailed;

  /// No description provided for @streakRewards.
  ///
  /// In tr, this message translates to:
  /// **'Seri ödülleri'**
  String get streakRewards;

  /// No description provided for @frameCollection.
  ///
  /// In tr, this message translates to:
  /// **'Karakter çerçeveleri'**
  String get frameCollection;

  /// No description provided for @frameRule.
  ///
  /// In tr, this message translates to:
  /// **'En son kazandığın çerçeve profiline otomatik takılır. Seri bozulsa da sende kalır.'**
  String get frameRule;

  /// No description provided for @nextBadge.
  ///
  /// In tr, this message translates to:
  /// **'Sıradaki rozet'**
  String get nextBadge;

  /// No description provided for @allBadgesEarned.
  ///
  /// In tr, this message translates to:
  /// **'Tüm rozetleri kazandın!'**
  String get allBadgesEarned;

  /// No description provided for @frameUnlocked.
  ///
  /// In tr, this message translates to:
  /// **'Kazanıldı'**
  String get frameUnlocked;

  /// No description provided for @framePreview.
  ///
  /// In tr, this message translates to:
  /// **'Önizleme'**
  String get framePreview;

  /// No description provided for @badgesTitle.
  ///
  /// In tr, this message translates to:
  /// **'Rozetlerim'**
  String get badgesTitle;

  /// No description provided for @statCurrentStreak.
  ///
  /// In tr, this message translates to:
  /// **'Şu anki seri'**
  String get statCurrentStreak;

  /// No description provided for @statBestStreak.
  ///
  /// In tr, this message translates to:
  /// **'En uzun seri'**
  String get statBestStreak;

  /// No description provided for @statShields.
  ///
  /// In tr, this message translates to:
  /// **'Kaçırma hakkı'**
  String get statShields;

  /// No description provided for @shieldsSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Kaçırma hakkı: {n} / {max}'**
  String shieldsSemantics(int n, int max);

  /// No description provided for @shieldRule.
  ///
  /// In tr, this message translates to:
  /// **'Her 7 hedef gününde 1 hak kazanırsın, en fazla 2. Bir günü kaçırırsan hak kendiliğinden kullanılır.'**
  String get shieldRule;

  /// No description provided for @shieldNext.
  ///
  /// In tr, this message translates to:
  /// **' Sonraki hakka {n} hedef günü var.'**
  String shieldNext(int n);

  /// No description provided for @streakFresh.
  ///
  /// In tr, this message translates to:
  /// **'Yeni bir seri başlıyor! Bugün ilk gün.'**
  String get streakFresh;

  /// No description provided for @badgeDaysLeft.
  ///
  /// In tr, this message translates to:
  /// **'{n} gün kaldı'**
  String badgeDaysLeft(int n);

  /// No description provided for @badgeLockedSemantics.
  ///
  /// In tr, this message translates to:
  /// **'{title} rozeti kilitli, {sub}'**
  String badgeLockedSemantics(String title, String sub);

  /// No description provided for @badgeEarnedSemantics.
  ///
  /// In tr, this message translates to:
  /// **'{title} rozeti kazanıldı, {sub}'**
  String badgeEarnedSemantics(String title, String sub);

  /// No description provided for @badgeFirstEntryTitle.
  ///
  /// In tr, this message translates to:
  /// **'İlk kayıt'**
  String get badgeFirstEntryTitle;

  /// No description provided for @badgeFirstEntryHint.
  ///
  /// In tr, this message translates to:
  /// **'İlk suyunu kaydet'**
  String get badgeFirstEntryHint;

  /// No description provided for @badgeFirstGoalTitle.
  ///
  /// In tr, this message translates to:
  /// **'İlk hedef'**
  String get badgeFirstGoalTitle;

  /// No description provided for @badgeFirstGoalHint.
  ///
  /// In tr, this message translates to:
  /// **'Bir gün hedefe ulaş'**
  String get badgeFirstGoalHint;

  /// No description provided for @badgeStreakTitle.
  ///
  /// In tr, this message translates to:
  /// **'{d} gün'**
  String badgeStreakTitle(int d);

  /// No description provided for @badgeStreakHint.
  ///
  /// In tr, this message translates to:
  /// **'{d} gün üst üste hedef'**
  String badgeStreakHint(int d);

  /// No description provided for @badgeMedallionDays.
  ///
  /// In tr, this message translates to:
  /// **'GÜN'**
  String get badgeMedallionDays;

  /// No description provided for @newBadgeMessage.
  ///
  /// In tr, this message translates to:
  /// **'Yeni rozet: {name}!'**
  String newBadgeMessage(String name);

  /// No description provided for @streakLineShields.
  ///
  /// In tr, this message translates to:
  /// **' · {n} hak'**
  String streakLineShields(int n);

  /// No description provided for @streakLineDone.
  ///
  /// In tr, this message translates to:
  /// **'{n}. gün devam ediyor{shields}'**
  String streakLineDone(int n, String shields);

  /// No description provided for @streakLineProtected.
  ///
  /// In tr, this message translates to:
  /// **'Hakkın kullanıldı, seri devam ediyor{shields}'**
  String streakLineProtected(String shields);

  /// No description provided for @streakLineToday.
  ///
  /// In tr, this message translates to:
  /// **'Bugün hedefe ulaşırsan {n}. gün olur{shields}'**
  String streakLineToday(int n, String shields);

  /// No description provided for @streakSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Seri: {text}'**
  String streakSemantics(String text);

  /// No description provided for @celebrationDefault.
  ///
  /// In tr, this message translates to:
  /// **'Tebrikler! Günlük hedefe ulaştın.'**
  String get celebrationDefault;

  /// No description provided for @celebrationNamed.
  ///
  /// In tr, this message translates to:
  /// **'Tebrikler! {name} hedefe ulaştı!'**
  String celebrationNamed(String name);

  /// No description provided for @celebrationVisorLong.
  ///
  /// In tr, this message translates to:
  /// **'TEBRİKLER! HEDEFE ULAŞTIN!'**
  String get celebrationVisorLong;

  /// No description provided for @celebrationVisorShort.
  ///
  /// In tr, this message translates to:
  /// **'TEBRİKLER!'**
  String get celebrationVisorShort;

  /// No description provided for @sfxWoof.
  ///
  /// In tr, this message translates to:
  /// **'HAV HAV!'**
  String get sfxWoof;

  /// No description provided for @sfxBaa.
  ///
  /// In tr, this message translates to:
  /// **'Mee!'**
  String get sfxBaa;

  /// No description provided for @sfxChomp.
  ///
  /// In tr, this message translates to:
  /// **'HAP!'**
  String get sfxChomp;

  /// No description provided for @sfxGrr.
  ///
  /// In tr, this message translates to:
  /// **'GRRR!'**
  String get sfxGrr;

  /// No description provided for @sfxGoal.
  ///
  /// In tr, this message translates to:
  /// **'GOL!'**
  String get sfxGoal;

  /// No description provided for @sfxRoar.
  ///
  /// In tr, this message translates to:
  /// **'GRAAH!'**
  String get sfxRoar;

  /// No description provided for @sfxVroom.
  ///
  /// In tr, this message translates to:
  /// **'VINN!'**
  String get sfxVroom;

  /// No description provided for @sfxSlam.
  ///
  /// In tr, this message translates to:
  /// **'Smaç!'**
  String get sfxSlam;

  /// No description provided for @sfxMoo.
  ///
  /// In tr, this message translates to:
  /// **'Möö!'**
  String get sfxMoo;

  /// No description provided for @thermosSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Termos, {total} / {goal} ml, yüzde {percent}'**
  String thermosSemantics(int total, int goal, int percent);

  /// No description provided for @literUnit.
  ///
  /// In tr, this message translates to:
  /// **'{value} L'**
  String literUnit(String value);

  /// No description provided for @glassFullRemove.
  ///
  /// In tr, this message translates to:
  /// **'Bardak {n}, dolu. Son bardağı çıkarmak için dokun'**
  String glassFullRemove(int n);

  /// No description provided for @glassFull.
  ///
  /// In tr, this message translates to:
  /// **'Bardak {n}, dolu'**
  String glassFull(int n);

  /// No description provided for @glassEmptyAdd.
  ///
  /// In tr, this message translates to:
  /// **'Bardak {n}, boş. Bir bardak eklemek için dokun'**
  String glassEmptyAdd(int n);

  /// No description provided for @glassAddAboveGoal.
  ///
  /// In tr, this message translates to:
  /// **'Hedefin üstüne bir bardak daha ekle'**
  String get glassAddAboveGoal;

  /// No description provided for @themeNameKlasik.
  ///
  /// In tr, this message translates to:
  /// **'Klasik'**
  String get themeNameKlasik;

  /// No description provided for @themeNameCilek.
  ///
  /// In tr, this message translates to:
  /// **'Çilek'**
  String get themeNameCilek;

  /// No description provided for @themeNameKaplan.
  ///
  /// In tr, this message translates to:
  /// **'Kaplan'**
  String get themeNameKaplan;

  /// No description provided for @themeNamePanda.
  ///
  /// In tr, this message translates to:
  /// **'Panda'**
  String get themeNamePanda;

  /// No description provided for @themeNameTekboynuz.
  ///
  /// In tr, this message translates to:
  /// **'Tekboynuz'**
  String get themeNameTekboynuz;

  /// No description provided for @themeNameAstronot.
  ///
  /// In tr, this message translates to:
  /// **'Astronot'**
  String get themeNameAstronot;

  /// No description provided for @themeNameKamp.
  ///
  /// In tr, this message translates to:
  /// **'Kamp'**
  String get themeNameKamp;

  /// No description provided for @themeNameOkyanus.
  ///
  /// In tr, this message translates to:
  /// **'Okyanus'**
  String get themeNameOkyanus;

  /// No description provided for @themeNameAhtapot.
  ///
  /// In tr, this message translates to:
  /// **'Ahtapot'**
  String get themeNameAhtapot;

  /// No description provided for @themeNameKaktus.
  ///
  /// In tr, this message translates to:
  /// **'Kaktüs'**
  String get themeNameKaktus;

  /// No description provided for @themeNameKardanadam.
  ///
  /// In tr, this message translates to:
  /// **'Kardan Adam'**
  String get themeNameKardanadam;

  /// No description provided for @themeNameAyi.
  ///
  /// In tr, this message translates to:
  /// **'Ayı'**
  String get themeNameAyi;

  /// No description provided for @themeNameEjderha.
  ///
  /// In tr, this message translates to:
  /// **'Ejderha'**
  String get themeNameEjderha;

  /// No description provided for @themeNameRobot.
  ///
  /// In tr, this message translates to:
  /// **'Robot'**
  String get themeNameRobot;

  /// No description provided for @themeNameKorsan.
  ///
  /// In tr, this message translates to:
  /// **'Korsan'**
  String get themeNameKorsan;

  /// No description provided for @themeNameGece.
  ///
  /// In tr, this message translates to:
  /// **'Gece'**
  String get themeNameGece;

  /// No description provided for @themeNameSihirbaz.
  ///
  /// In tr, this message translates to:
  /// **'Sihirbaz'**
  String get themeNameSihirbaz;

  /// No description provided for @themeNameMaviejderha.
  ///
  /// In tr, this message translates to:
  /// **'Mavi Ejderha'**
  String get themeNameMaviejderha;

  /// No description provided for @themeNameKedi.
  ///
  /// In tr, this message translates to:
  /// **'Kedi'**
  String get themeNameKedi;

  /// No description provided for @themeNameKopek.
  ///
  /// In tr, this message translates to:
  /// **'Köpek'**
  String get themeNameKopek;

  /// No description provided for @themeNameTavsan.
  ///
  /// In tr, this message translates to:
  /// **'Tavşan'**
  String get themeNameTavsan;

  /// No description provided for @themeNamePenguen.
  ///
  /// In tr, this message translates to:
  /// **'Penguen'**
  String get themeNamePenguen;

  /// No description provided for @themeNameKoala.
  ///
  /// In tr, this message translates to:
  /// **'Koala'**
  String get themeNameKoala;

  /// No description provided for @themeNameBaykus.
  ///
  /// In tr, this message translates to:
  /// **'Baykuş'**
  String get themeNameBaykus;

  /// No description provided for @themeNameTilki.
  ///
  /// In tr, this message translates to:
  /// **'Tilki'**
  String get themeNameTilki;

  /// No description provided for @themeNameKurt.
  ///
  /// In tr, this message translates to:
  /// **'Kurt'**
  String get themeNameKurt;

  /// No description provided for @themeNameCivciv.
  ///
  /// In tr, this message translates to:
  /// **'Civciv'**
  String get themeNameCivciv;

  /// No description provided for @themeNameDeve.
  ///
  /// In tr, this message translates to:
  /// **'Deve'**
  String get themeNameDeve;

  /// No description provided for @themeNameZurafa.
  ///
  /// In tr, this message translates to:
  /// **'Zürafa'**
  String get themeNameZurafa;

  /// No description provided for @themeNameYesilelma.
  ///
  /// In tr, this message translates to:
  /// **'Yeşil Elma'**
  String get themeNameYesilelma;

  /// No description provided for @themeNameFutbol.
  ///
  /// In tr, this message translates to:
  /// **'Futbol'**
  String get themeNameFutbol;

  /// No description provided for @themeNameBasketbol.
  ///
  /// In tr, this message translates to:
  /// **'Basketbol'**
  String get themeNameBasketbol;

  /// No description provided for @themeNameVoleybol.
  ///
  /// In tr, this message translates to:
  /// **'Voleybol'**
  String get themeNameVoleybol;

  /// No description provided for @themeNameKaraejderha.
  ///
  /// In tr, this message translates to:
  /// **'Kara Ejderha'**
  String get themeNameKaraejderha;

  /// No description provided for @themeNameYarisarabasi.
  ///
  /// In tr, this message translates to:
  /// **'Yarış Arabası'**
  String get themeNameYarisarabasi;

  /// No description provided for @themeNamePofuduk.
  ///
  /// In tr, this message translates to:
  /// **'Pofuduk Kedi'**
  String get themeNamePofuduk;

  /// No description provided for @themeNameBulut.
  ///
  /// In tr, this message translates to:
  /// **'Bulut'**
  String get themeNameBulut;

  /// No description provided for @themeNameFil.
  ///
  /// In tr, this message translates to:
  /// **'Fil'**
  String get themeNameFil;

  /// No description provided for @themeNameRakun.
  ///
  /// In tr, this message translates to:
  /// **'Rakun'**
  String get themeNameRakun;

  /// No description provided for @themeNameKirpi.
  ///
  /// In tr, this message translates to:
  /// **'Kirpi'**
  String get themeNameKirpi;

  /// No description provided for @themeNameSincap.
  ///
  /// In tr, this message translates to:
  /// **'Sincap'**
  String get themeNameSincap;

  /// No description provided for @themeNameAslan.
  ///
  /// In tr, this message translates to:
  /// **'Aslan'**
  String get themeNameAslan;

  /// No description provided for @themeNameGeyik.
  ///
  /// In tr, this message translates to:
  /// **'Geyik'**
  String get themeNameGeyik;

  /// No description provided for @themeNameInek.
  ///
  /// In tr, this message translates to:
  /// **'İnek'**
  String get themeNameInek;

  /// No description provided for @themeNameKoyun.
  ///
  /// In tr, this message translates to:
  /// **'Koyun'**
  String get themeNameKoyun;

  /// No description provided for @themeNameMaymun.
  ///
  /// In tr, this message translates to:
  /// **'Maymun'**
  String get themeNameMaymun;

  /// No description provided for @themeNameBoga.
  ///
  /// In tr, this message translates to:
  /// **'Boğa'**
  String get themeNameBoga;

  /// No description provided for @themeNameSusamuru.
  ///
  /// In tr, this message translates to:
  /// **'Su Samuru'**
  String get themeNameSusamuru;

  /// No description provided for @themeNameFok.
  ///
  /// In tr, this message translates to:
  /// **'Fok'**
  String get themeNameFok;

  /// No description provided for @themeNameBalina.
  ///
  /// In tr, this message translates to:
  /// **'Balina'**
  String get themeNameBalina;

  /// No description provided for @themeNameKarpuz.
  ///
  /// In tr, this message translates to:
  /// **'Karpuz'**
  String get themeNameKarpuz;

  /// No description provided for @themeNameLimon.
  ///
  /// In tr, this message translates to:
  /// **'Limon'**
  String get themeNameLimon;

  /// No description provided for @themeNameAvokado.
  ///
  /// In tr, this message translates to:
  /// **'Avokado'**
  String get themeNameAvokado;

  /// No description provided for @themeNameDondurma.
  ///
  /// In tr, this message translates to:
  /// **'Dondurma'**
  String get themeNameDondurma;

  /// No description provided for @themeNameSonbahar.
  ///
  /// In tr, this message translates to:
  /// **'Sonbahar'**
  String get themeNameSonbahar;

  /// No description provided for @themeNameKurbaga.
  ///
  /// In tr, this message translates to:
  /// **'Kurbağa'**
  String get themeNameKurbaga;

  /// No description provided for @remindKlasik1.
  ///
  /// In tr, this message translates to:
  /// **'{name} susadı! Bir yudum su ister misin?'**
  String remindKlasik1(String name);

  /// No description provided for @remindKlasik2.
  ///
  /// In tr, this message translates to:
  /// **'{name}: \"Serin bir yudum çok iyi gelir!\"'**
  String remindKlasik2(String name);

  /// No description provided for @remindCilek1.
  ///
  /// In tr, this message translates to:
  /// **'{name} susadı! Tatlı bir yudum su ister misin?'**
  String remindCilek1(String name);

  /// No description provided for @remindCilek2.
  ///
  /// In tr, this message translates to:
  /// **'{name}: \"Bir yudum su, bir de gülücük!\"'**
  String remindCilek2(String name);

  /// No description provided for @remindKaplan1.
  ///
  /// In tr, this message translates to:
  /// **'{name} susadı! Gürrr, bir yudum su lazım.'**
  String remindKaplan1(String name);

  /// No description provided for @remindKaplan2.
  ///
  /// In tr, this message translates to:
  /// **'{name}: \"Güçlü kalmak için küçük bir yudum!\"'**
  String remindKaplan2(String name);

  /// No description provided for @remindPanda1.
  ///
  /// In tr, this message translates to:
  /// **'{name} susadı! Bambu yemeden önce bir yudum su?'**
  String remindPanda1(String name);

  /// No description provided for @remindPanda2.
  ///
  /// In tr, this message translates to:
  /// **'{name}: \"Bir yudum su, sonra mışıl mışıl!\"'**
  String remindPanda2(String name);

  /// No description provided for @remindTekboynuz1.
  ///
  /// In tr, this message translates to:
  /// **'{name} susadı! Sihirli bir yudum su ister misin?'**
  String remindTekboynuz1(String name);

  /// No description provided for @remindTekboynuz2.
  ///
  /// In tr, this message translates to:
  /// **'{name}: \"Pırıl pırıl bir yudum zamanı!\"'**
  String remindTekboynuz2(String name);

  /// No description provided for @remindAstronot1.
  ///
  /// In tr, this message translates to:
  /// **'{name} susadı! Uzay yolculuğuna bir yudum su?'**
  String remindAstronot1(String name);

  /// No description provided for @remindAstronot2.
  ///
  /// In tr, this message translates to:
  /// **'{name}: \"Roketi doldurmadan önce su molası!\"'**
  String remindAstronot2(String name);

  /// No description provided for @remindKamp1.
  ///
  /// In tr, this message translates to:
  /// **'{name} susadı! Kamp ateşinin başında bir yudum su?'**
  String remindKamp1(String name);

  /// No description provided for @remindKamp2.
  ///
  /// In tr, this message translates to:
  /// **'{name}: \"Macera öncesi serin bir yudum!\"'**
  String remindKamp2(String name);

  /// No description provided for @remindOkyanus1.
  ///
  /// In tr, this message translates to:
  /// **'{name} susadı! Dalgalar kadar ferah bir yudum?'**
  String remindOkyanus1(String name);

  /// No description provided for @remindOkyanus2.
  ///
  /// In tr, this message translates to:
  /// **'{name}: \"Su benim evim, bir yudum da sen iç!\"'**
  String remindOkyanus2(String name);

  /// No description provided for @remindAhtapot1.
  ///
  /// In tr, this message translates to:
  /// **'{name} susadı! Sekiz kolum da su istiyor!'**
  String remindAhtapot1(String name);

  /// No description provided for @remindAhtapot2.
  ///
  /// In tr, this message translates to:
  /// **'{name}: \"Bir yudum su, kollar kıpır kıpır!\"'**
  String remindAhtapot2(String name);

  /// No description provided for @remindKaktus1.
  ///
  /// In tr, this message translates to:
  /// **'{name} susadı! Çöldeki en tatlı şey bir yudum su.'**
  String remindKaktus1(String name);

  /// No description provided for @remindKaktus2.
  ///
  /// In tr, this message translates to:
  /// **'{name}: \"Dikenlerim var ama kalbim yumuşak, su ister misin?\"'**
  String remindKaktus2(String name);

  /// No description provided for @remindKardanadam1.
  ///
  /// In tr, this message translates to:
  /// **'{name} susadı! Soğuk bir yudum su ister misin?'**
  String remindKardanadam1(String name);

  /// No description provided for @remindKardanadam2.
  ///
  /// In tr, this message translates to:
  /// **'{name}: \"Erimeden önce bir yudum su!\"'**
  String remindKardanadam2(String name);

  /// No description provided for @remindAyi1.
  ///
  /// In tr, this message translates to:
  /// **'{name} susadı! Hmm, bir yudum su iyi gider.'**
  String remindAyi1(String name);

  /// No description provided for @remindAyi2.
  ///
  /// In tr, this message translates to:
  /// **'{name}: \"Kış uykusundan önce küçük bir yudum!\"'**
  String remindAyi2(String name);

  /// No description provided for @remindEjderha1.
  ///
  /// In tr, this message translates to:
  /// **'{name} susadı! Ateşi söndürmeye bir yudum su?'**
  String remindEjderha1(String name);

  /// No description provided for @remindEjderha2.
  ///
  /// In tr, this message translates to:
  /// **'{name}: \"Vaktini ayır, bir yudum su içelim!\"'**
  String remindEjderha2(String name);

  /// No description provided for @remindMaviejderha1.
  ///
  /// In tr, this message translates to:
  /// **'{name} susadı! Serin bir yudum su ister misin?'**
  String remindMaviejderha1(String name);

  /// No description provided for @remindMaviejderha2.
  ///
  /// In tr, this message translates to:
  /// **'{name}: \"Gökyüzünde uçmadan önce bir yudum!\"'**
  String remindMaviejderha2(String name);

  /// No description provided for @remindKaraejderha1.
  ///
  /// In tr, this message translates to:
  /// **'{name} susadı! Gece uçuşu için bir yudum su?'**
  String remindKaraejderha1(String name);

  /// No description provided for @remindKaraejderha2.
  ///
  /// In tr, this message translates to:
  /// **'{name}: \"Küçük bir yudum, büyük bir güç!\"'**
  String remindKaraejderha2(String name);

  /// No description provided for @remindRobot1.
  ///
  /// In tr, this message translates to:
  /// **'{name} susadı! Bip bop, su molası zamanı.'**
  String remindRobot1(String name);

  /// No description provided for @remindRobot2.
  ///
  /// In tr, this message translates to:
  /// **'{name}: \"Pilleri doldurmak için bir yudum su!\"'**
  String remindRobot2(String name);

  /// No description provided for @remindKorsan1.
  ///
  /// In tr, this message translates to:
  /// **'{name} susadı! Yoho, bir yudum su ister misin?'**
  String remindKorsan1(String name);

  /// No description provided for @remindKorsan2.
  ///
  /// In tr, this message translates to:
  /// **'{name}: \"Gemiyi yüzdürmek için tatlı su lazım!\"'**
  String remindKorsan2(String name);

  /// No description provided for @remindGece1.
  ///
  /// In tr, this message translates to:
  /// **'{name} susadı! Yıldızlar altında bir yudum su?'**
  String remindGece1(String name);

  /// No description provided for @remindGece2.
  ///
  /// In tr, this message translates to:
  /// **'{name}: \"Sessiz bir yudum, tatlı bir mola.\"'**
  String remindGece2(String name);

  /// No description provided for @remindSihirbaz1.
  ///
  /// In tr, this message translates to:
  /// **'{name} susadı! Sihirli bir yudum su ister misin?'**
  String remindSihirbaz1(String name);

  /// No description provided for @remindSihirbaz2.
  ///
  /// In tr, this message translates to:
  /// **'{name}: \"Abrakadabra! Bir yudum su zamanı.\"'**
  String remindSihirbaz2(String name);

  /// No description provided for @remindKedi1.
  ///
  /// In tr, this message translates to:
  /// **'{name} susadı! Miyav, bir yudum su ister misin?'**
  String remindKedi1(String name);

  /// No description provided for @remindKedi2.
  ///
  /// In tr, this message translates to:
  /// **'{name}: \"Mırrr, taze su çok güzel olur!\"'**
  String remindKedi2(String name);

  /// No description provided for @remindPofuduk1.
  ///
  /// In tr, this message translates to:
  /// **'{name} susadı! Miyav, bir yudum su ister misin?'**
  String remindPofuduk1(String name);

  /// No description provided for @remindPofuduk2.
  ///
  /// In tr, this message translates to:
  /// **'{name}: \"Mırıl mırıl, küçük bir su molası?\"'**
  String remindPofuduk2(String name);

  /// No description provided for @remindKopek1.
  ///
  /// In tr, this message translates to:
  /// **'{name} susadı! Hav hav, bir yudum su ister misin?'**
  String remindKopek1(String name);

  /// No description provided for @remindKopek2.
  ///
  /// In tr, this message translates to:
  /// **'{name}: \"Kuyruğum sallanıyor, su vakti!\"'**
  String remindKopek2(String name);

  /// No description provided for @remindTavsan1.
  ///
  /// In tr, this message translates to:
  /// **'{name} susadı! Havuçtan önce bir yudum su?'**
  String remindTavsan1(String name);

  /// No description provided for @remindTavsan2.
  ///
  /// In tr, this message translates to:
  /// **'{name}: \"Zıp zıp, bir yudum su molası!\"'**
  String remindTavsan2(String name);

  /// No description provided for @remindPenguen1.
  ///
  /// In tr, this message translates to:
  /// **'{name} susadı! Buz gibi bir yudum su ister misin?'**
  String remindPenguen1(String name);

  /// No description provided for @remindPenguen2.
  ///
  /// In tr, this message translates to:
  /// **'{name}: \"Pat pat yürüdüm, şimdi su molası!\"'**
  String remindPenguen2(String name);

  /// No description provided for @remindKoala1.
  ///
  /// In tr, this message translates to:
  /// **'{name} susadı! Uykudan önce bir yudum su?'**
  String remindKoala1(String name);

  /// No description provided for @remindKoala2.
  ///
  /// In tr, this message translates to:
  /// **'{name}: \"Sarılırken küçük bir su molası verelim.\"'**
  String remindKoala2(String name);

  /// No description provided for @remindBaykus1.
  ///
  /// In tr, this message translates to:
  /// **'{name} susadı! Hu hu, bir yudum su ister misin?'**
  String remindBaykus1(String name);

  /// No description provided for @remindBaykus2.
  ///
  /// In tr, this message translates to:
  /// **'{name}: \"Bilge baykuş der ki: bir yudum su iç.\"'**
  String remindBaykus2(String name);

  /// No description provided for @remindDeve1.
  ///
  /// In tr, this message translates to:
  /// **'{name} susadı! Çöl yolunda bir yudum su molası?'**
  String remindDeve1(String name);

  /// No description provided for @remindDeve2.
  ///
  /// In tr, this message translates to:
  /// **'{name}: \"Yavaş yavaş gidelim, ama su içmeyi unutmayalım.\"'**
  String remindDeve2(String name);

  /// No description provided for @remindZurafa1.
  ///
  /// In tr, this message translates to:
  /// **'{name} susadı! Boynum uzun ama su çok uzakta kalmasın.'**
  String remindZurafa1(String name);

  /// No description provided for @remindZurafa2.
  ///
  /// In tr, this message translates to:
  /// **'{name}: \"Yukarıdan bakınca bir yudum su zamanı görünüyor!\"'**
  String remindZurafa2(String name);

  /// No description provided for @remindTilki1.
  ///
  /// In tr, this message translates to:
  /// **'{name} susadı! Kurnaz tilki bir yudum su istiyor.'**
  String remindTilki1(String name);

  /// No description provided for @remindTilki2.
  ///
  /// In tr, this message translates to:
  /// **'{name}: \"Küçük bir yudum, büyük bir ferahlık!\"'**
  String remindTilki2(String name);

  /// No description provided for @remindKurt1.
  ///
  /// In tr, this message translates to:
  /// **'{name} susadı! Auuu, bir yudum su ister misin?'**
  String remindKurt1(String name);

  /// No description provided for @remindKurt2.
  ///
  /// In tr, this message translates to:
  /// **'{name}: \"Sürüyle birlikte su molası!\"'**
  String remindKurt2(String name);

  /// No description provided for @remindCivciv1.
  ///
  /// In tr, this message translates to:
  /// **'{name} susadı! Cik cik, bir yudum su ister misin?'**
  String remindCivciv1(String name);

  /// No description provided for @remindCivciv2.
  ///
  /// In tr, this message translates to:
  /// **'{name}: \"Minik gagamla bir yudum su içeyim mi?\"'**
  String remindCivciv2(String name);

  /// No description provided for @remindYesilelma1.
  ///
  /// In tr, this message translates to:
  /// **'{name} susadı! Çıtır çıtır bir su molası?'**
  String remindYesilelma1(String name);

  /// No description provided for @remindYesilelma2.
  ///
  /// In tr, this message translates to:
  /// **'{name}: \"Bir yudum su, bir de gülümseme!\"'**
  String remindYesilelma2(String name);

  /// No description provided for @remindFutbol1.
  ///
  /// In tr, this message translates to:
  /// **'{name} susadı! Maç arasında bir yudum su?'**
  String remindFutbol1(String name);

  /// No description provided for @remindFutbol2.
  ///
  /// In tr, this message translates to:
  /// **'{name}: \"Devre arası! Bir yudum su iç.\"'**
  String remindFutbol2(String name);

  /// No description provided for @remindBasketbol1.
  ///
  /// In tr, this message translates to:
  /// **'{name} susadı! Smaçtan önce bir yudum su?'**
  String remindBasketbol1(String name);

  /// No description provided for @remindBasketbol2.
  ///
  /// In tr, this message translates to:
  /// **'{name}: \"Süre durdu, su molası zamanı!\"'**
  String remindBasketbol2(String name);

  /// No description provided for @remindVoleybol1.
  ///
  /// In tr, this message translates to:
  /// **'{name} susadı! Servisten önce bir yudum su?'**
  String remindVoleybol1(String name);

  /// No description provided for @remindVoleybol2.
  ///
  /// In tr, this message translates to:
  /// **'{name}: \"Küçük bir mola, sonra tekrar oynarız!\"'**
  String remindVoleybol2(String name);

  /// No description provided for @remindYarisarabasi1.
  ///
  /// In tr, this message translates to:
  /// **'{name} susadı! Pit stop zamanı: bir yudum su?'**
  String remindYarisarabasi1(String name);

  /// No description provided for @remindYarisarabasi2.
  ///
  /// In tr, this message translates to:
  /// **'{name}: \"Vrum vrum! Yakıt yerine bir yudum su.\"'**
  String remindYarisarabasi2(String name);

  /// No description provided for @remindBulut1.
  ///
  /// In tr, this message translates to:
  /// **'{name} susadı! Yağmur yağdırmadan önce bir yudum su?'**
  String remindBulut1(String name);

  /// No description provided for @remindBulut2.
  ///
  /// In tr, this message translates to:
  /// **'{name}: \"Hafif bir yudum, pamuk gibi bir mola.\"'**
  String remindBulut2(String name);

  /// No description provided for @remindFil1.
  ///
  /// In tr, this message translates to:
  /// **'{name} susadı! Hortumum su istiyor!'**
  String remindFil1(String name);

  /// No description provided for @remindFil2.
  ///
  /// In tr, this message translates to:
  /// **'{name}: \"Hortumla bir yudum, ferah bir mola!\"'**
  String remindFil2(String name);

  /// No description provided for @remindRakun1.
  ///
  /// In tr, this message translates to:
  /// **'{name} susadı! Maskeli rakun bir yudum su istiyor.'**
  String remindRakun1(String name);

  /// No description provided for @remindRakun2.
  ///
  /// In tr, this message translates to:
  /// **'{name}: \"Küçük elimle bir yudum su alayım mı?\"'**
  String remindRakun2(String name);

  /// No description provided for @remindKirpi1.
  ///
  /// In tr, this message translates to:
  /// **'{name} susadı! Dikenlerim yumuşadı, su ister misin?'**
  String remindKirpi1(String name);

  /// No description provided for @remindKirpi2.
  ///
  /// In tr, this message translates to:
  /// **'{name}: \"Küçük bir yudum, kocaman bir mutluluk!\"'**
  String remindKirpi2(String name);

  /// No description provided for @remindSincap1.
  ///
  /// In tr, this message translates to:
  /// **'{name} susadı! Fındıktan önce bir yudum su?'**
  String remindSincap1(String name);

  /// No description provided for @remindSincap2.
  ///
  /// In tr, this message translates to:
  /// **'{name}: \"Ağaca tırmanmadan küçük bir su molası!\"'**
  String remindSincap2(String name);

  /// No description provided for @remindAslan1.
  ///
  /// In tr, this message translates to:
  /// **'{name} susadı! Kükremeden önce bir yudum su?'**
  String remindAslan1(String name);

  /// No description provided for @remindAslan2.
  ///
  /// In tr, this message translates to:
  /// **'{name}: \"Cesur aslan serin bir yudum istiyor!\"'**
  String remindAslan2(String name);

  /// No description provided for @remindGeyik1.
  ///
  /// In tr, this message translates to:
  /// **'{name} susadı! Ormanda serin bir yudum su?'**
  String remindGeyik1(String name);

  /// No description provided for @remindGeyik2.
  ///
  /// In tr, this message translates to:
  /// **'{name}: \"Dere kenarında küçük bir mola verelim.\"'**
  String remindGeyik2(String name);

  /// No description provided for @remindInek1.
  ///
  /// In tr, this message translates to:
  /// **'{name} susadı! Möö, bir yudum su ister misin?'**
  String remindInek1(String name);

  /// No description provided for @remindInek2.
  ///
  /// In tr, this message translates to:
  /// **'{name}: \"Çayırda yürüdüm, şimdi su molası!\"'**
  String remindInek2(String name);

  /// No description provided for @remindKoyun1.
  ///
  /// In tr, this message translates to:
  /// **'{name} susadı! Mee, bir yudum su ister misin?'**
  String remindKoyun1(String name);

  /// No description provided for @remindKoyun2.
  ///
  /// In tr, this message translates to:
  /// **'{name}: \"Pamuk gibi bir mola, bir yudum su!\"'**
  String remindKoyun2(String name);

  /// No description provided for @remindMaymun1.
  ///
  /// In tr, this message translates to:
  /// **'{name} susadı! Ooh ooh, bir yudum su ister misin?'**
  String remindMaymun1(String name);

  /// No description provided for @remindMaymun2.
  ///
  /// In tr, this message translates to:
  /// **'{name}: \"Muzdan önce küçük bir su molası!\"'**
  String remindMaymun2(String name);

  /// No description provided for @remindBoga1.
  ///
  /// In tr, this message translates to:
  /// **'{name} susadı! Güçlü kalmak için bir yudum su?'**
  String remindBoga1(String name);

  /// No description provided for @remindBoga2.
  ///
  /// In tr, this message translates to:
  /// **'{name}: \"Küçük bir yudum, koca bir enerji!\"'**
  String remindBoga2(String name);

  /// No description provided for @remindSusamuru1.
  ///
  /// In tr, this message translates to:
  /// **'{name} susadı! Suda yüzerken bir yudum da içsek?'**
  String remindSusamuru1(String name);

  /// No description provided for @remindSusamuru2.
  ///
  /// In tr, this message translates to:
  /// **'{name}: \"Su benim en iyi arkadaşım, sen de iç!\"'**
  String remindSusamuru2(String name);

  /// No description provided for @remindFok1.
  ///
  /// In tr, this message translates to:
  /// **'{name} susadı! Buzun üstünde bir yudum su?'**
  String remindFok1(String name);

  /// No description provided for @remindFok2.
  ///
  /// In tr, this message translates to:
  /// **'{name}: \"Küçük bir mola, ferah bir yudum!\"'**
  String remindFok2(String name);

  /// No description provided for @remindBalina1.
  ///
  /// In tr, this message translates to:
  /// **'{name} susadı! Büyük denizde minik bir yudum?'**
  String remindBalina1(String name);

  /// No description provided for @remindBalina2.
  ///
  /// In tr, this message translates to:
  /// **'{name}: \"Fışşş! Bir yudum su zamanı.\"'**
  String remindBalina2(String name);

  /// No description provided for @remindKarpuz1.
  ///
  /// In tr, this message translates to:
  /// **'{name} susadı! Serin, sulu bir yudum ister misin?'**
  String remindKarpuz1(String name);

  /// No description provided for @remindKarpuz2.
  ///
  /// In tr, this message translates to:
  /// **'{name}: \"Yaz tadında bir su molası!\"'**
  String remindKarpuz2(String name);

  /// No description provided for @remindLimon1.
  ///
  /// In tr, this message translates to:
  /// **'{name} susadı! Ferah bir yudum su ister misin?'**
  String remindLimon1(String name);

  /// No description provided for @remindLimon2.
  ///
  /// In tr, this message translates to:
  /// **'{name}: \"Bir yudum su, bir de gülücük!\"'**
  String remindLimon2(String name);

  /// No description provided for @remindAvokado1.
  ///
  /// In tr, this message translates to:
  /// **'{name} susadı! Bir yudum su ister misin?'**
  String remindAvokado1(String name);

  /// No description provided for @remindAvokado2.
  ///
  /// In tr, this message translates to:
  /// **'{name}: \"Kremsi bir mola, serin bir yudum!\"'**
  String remindAvokado2(String name);

  /// No description provided for @remindDondurma1.
  ///
  /// In tr, this message translates to:
  /// **'{name} susadı! Erimeden önce bir yudum su?'**
  String remindDondurma1(String name);

  /// No description provided for @remindDondurma2.
  ///
  /// In tr, this message translates to:
  /// **'{name}: \"Dondurmadan sonra su da çok güzel!\"'**
  String remindDondurma2(String name);

  /// No description provided for @remindSonbahar1.
  ///
  /// In tr, this message translates to:
  /// **'{name} susadı! Yapraklar arasında bir yudum su?'**
  String remindSonbahar1(String name);

  /// No description provided for @remindSonbahar2.
  ///
  /// In tr, this message translates to:
  /// **'{name}: \"Sıcak bir gün, serin bir yudum!\"'**
  String remindSonbahar2(String name);

  /// No description provided for @remindKurbaga1.
  ///
  /// In tr, this message translates to:
  /// **'{name} susadı! Vıraak, bir yudum su ister misin?'**
  String remindKurbaga1(String name);

  /// No description provided for @remindKurbaga2.
  ///
  /// In tr, this message translates to:
  /// **'{name}: \"Zıplamadan önce küçük bir su molası!\"'**
  String remindKurbaga2(String name);

  /// No description provided for @remindFallback1.
  ///
  /// In tr, this message translates to:
  /// **'{name} susadı! Bir yudum su ister misin?'**
  String remindFallback1(String name);

  /// No description provided for @remindFallback2.
  ///
  /// In tr, this message translates to:
  /// **'{name} küçük bir su molası istiyor.'**
  String remindFallback2(String name);

  /// No description provided for @remindFallback3.
  ///
  /// In tr, this message translates to:
  /// **'Su vakti! {name} seninle içmek istiyor.'**
  String remindFallback3(String name);

  /// No description provided for @remindRetry1.
  ///
  /// In tr, this message translates to:
  /// **'Acele yok! {name} hazır olunca bir yudum bekliyor.'**
  String remindRetry1(String name);

  /// No description provided for @remindRetry2.
  ///
  /// In tr, this message translates to:
  /// **'{name} hâlâ biraz susamış. Küçük bir yudum yeter!'**
  String remindRetry2(String name);

  /// No description provided for @remindRetry3.
  ///
  /// In tr, this message translates to:
  /// **'Müsait olunca {name} için bir yudum, olur mu?'**
  String remindRetry3(String name);

  /// No description provided for @undo.
  ///
  /// In tr, this message translates to:
  /// **'Geri al'**
  String get undo;

  /// No description provided for @entryDeletedToast.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt silindi'**
  String get entryDeletedToast;

  /// No description provided for @glassRemovedToast.
  ///
  /// In tr, this message translates to:
  /// **'Bir bardak çıkarıldı'**
  String get glassRemovedToast;

  /// No description provided for @reminderOffCard.
  ///
  /// In tr, this message translates to:
  /// **'Şu an hatırlatma gelmeyecek'**
  String get reminderOffCard;

  /// No description provided for @startupErrorTitle.
  ///
  /// In tr, this message translates to:
  /// **'HydroSen açılamadı'**
  String get startupErrorTitle;

  /// No description provided for @startupErrorBody.
  ///
  /// In tr, this message translates to:
  /// **'Başlatma sırasında bir sorun oluştu. Uygulamayı tamamen kapatıp yeniden aç; sürerse tekrar dene düğmesine bas.'**
  String get startupErrorBody;

  /// No description provided for @startupErrorRetry.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar dene'**
  String get startupErrorRetry;

  /// No description provided for @privacyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Gizlilik Politikası'**
  String get privacyTitle;

  /// No description provided for @privacySubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Çevrimdışı su takibi, isteğe bağlı hava durumu'**
  String get privacySubtitle;

  /// No description provided for @privacyBody.
  ///
  /// In tr, this message translates to:
  /// **'Su takibi çevrimdışı çalışır. Canlı hava durumu isteğe bağlıdır. GPS kullanılmaz. Bir şehir seçip özelliği açarsan Open-Meteo seçilen şehrin merkez koordinatlarını ve IP adresini görür. Su kayıtların paylaşılmaz. Profil → Hava durumu bölümünden kapatabilirsin.\n\nYayın adresi:\nhttps://rectus21.github.io/hydrosen/privacy.html'**
  String get privacyBody;

  /// No description provided for @privacyCopyUrl.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantıyı kopyala'**
  String get privacyCopyUrl;

  /// No description provided for @privacyUrlCopied.
  ///
  /// In tr, this message translates to:
  /// **'Gizlilik politikası bağlantısı kopyalandı.'**
  String get privacyUrlCopied;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
