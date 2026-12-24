// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'HydroSen';

  @override
  String get cancel => 'Vazgeç';

  @override
  String get add => 'Ekle';

  @override
  String get save => 'Kaydet';

  @override
  String get delete => 'Sil';

  @override
  String get close => 'Kapat';

  @override
  String get today => 'Bugün';

  @override
  String get yesterday => 'Dün';

  @override
  String get decimalSeparator => ',';

  @override
  String amountOfGoal(int ml, int goal) {
    return '$ml / $goal ml';
  }

  @override
  String mlValue(int ml) {
    return '$ml ml';
  }

  @override
  String percentValue(int p) {
    return '%$p';
  }

  @override
  String get exampleAmount200 => 'Örn. 200';

  @override
  String get exampleAmount250 => 'Örn. 250';

  @override
  String get exampleContainerName => 'Örn. Şişe';

  @override
  String amountRangeError(int max) {
    return '1–$max arasında bir sayı gir';
  }

  @override
  String amountRangeErrorMinMax(int min, int max) {
    return '$min–$max arasında bir sayı gir';
  }

  @override
  String get month01 => 'Ocak';

  @override
  String get month02 => 'Şubat';

  @override
  String get month03 => 'Mart';

  @override
  String get month04 => 'Nisan';

  @override
  String get month05 => 'Mayıs';

  @override
  String get month06 => 'Haziran';

  @override
  String get month07 => 'Temmuz';

  @override
  String get month08 => 'Ağustos';

  @override
  String get month09 => 'Eylül';

  @override
  String get month10 => 'Ekim';

  @override
  String get month11 => 'Kasım';

  @override
  String get month12 => 'Aralık';

  @override
  String get monthShort01 => 'Oca';

  @override
  String get monthShort02 => 'Şub';

  @override
  String get monthShort03 => 'Mar';

  @override
  String get monthShort04 => 'Nis';

  @override
  String get monthShort05 => 'May';

  @override
  String get monthShort06 => 'Haz';

  @override
  String get monthShort07 => 'Tem';

  @override
  String get monthShort08 => 'Ağu';

  @override
  String get monthShort09 => 'Eyl';

  @override
  String get monthShort10 => 'Eki';

  @override
  String get monthShort11 => 'Kas';

  @override
  String get monthShort12 => 'Ara';

  @override
  String get weekdayShort1 => 'Pzt';

  @override
  String get weekdayShort2 => 'Sal';

  @override
  String get weekdayShort3 => 'Çar';

  @override
  String get weekdayShort4 => 'Per';

  @override
  String get weekdayShort5 => 'Cum';

  @override
  String get weekdayShort6 => 'Cmt';

  @override
  String get weekdayShort7 => 'Paz';

  @override
  String dateDayMonth(int day, String month) {
    return '$day $month';
  }

  @override
  String dateLong(int day, String month, int year) {
    return '$day $month $year';
  }

  @override
  String monthYear(String month, int year) {
    return '$month $year';
  }

  @override
  String weekRangeSameMonth(int d1, int d2, String month, int year) {
    return '$d1–$d2 $month $year';
  }

  @override
  String weekRangeDiffMonth(int d1, String m1, int d2, String m2, int year) {
    return '$d1 $m1 – $d2 $m2 $year';
  }

  @override
  String weekRangeDiffYear(
    int d1,
    String m1,
    int y1,
    int d2,
    String m2,
    int y2,
  ) {
    return '$d1 $m1 $y1 – $d2 $m2 $y2';
  }

  @override
  String get navDaily => 'Günlük';

  @override
  String get navRecords => 'Kayıtlar';

  @override
  String get navReminder => 'Hatırlatıcı';

  @override
  String get navTheme => 'Tema';

  @override
  String get navProfile => 'Profil';

  @override
  String get tooltipSettings => 'Ayarlar';

  @override
  String get recordsSaveFailed =>
      'Kayıtlar cihaza saklanamadı; uygulamayı kapatırsan kaybolabilir.';

  @override
  String goalPercentText(int p) {
    return 'Günlük hedefin %$p’i';
  }

  @override
  String get customAmount => 'Özel miktar';

  @override
  String get customAmountTitle => 'Özel miktar (ml)';

  @override
  String get quickRemove1 => '−1 bardak';

  @override
  String get quickAdd1 => '+1 bardak';

  @override
  String get quickAdd2 => '+2 bardak';

  @override
  String get quickDrink => 'İç';

  @override
  String get myContainers => 'Kaplarım';

  @override
  String get drinkTypeLabel => 'İçecek';

  @override
  String get drinkWater => 'Su';

  @override
  String get drinkMineral => 'Maden suyu';

  @override
  String get drinkAyran => 'Ayran';

  @override
  String get drinkTea => 'Çay';

  @override
  String get drinkCoffee => 'Kahve';

  @override
  String get drinkWaterLower => 'su';

  @override
  String get drinkMineralLower => 'maden suyu';

  @override
  String get drinkAyranLower => 'ayran';

  @override
  String get drinkTeaLower => 'çay';

  @override
  String get drinkCoffeeLower => 'kahve';

  @override
  String entryTitleCounted(int ml, String drink, int counted) {
    return '$ml ml $drink · $counted ml sayıldı';
  }

  @override
  String countedHint(int ml, String drink, int counted) {
    return '$ml ml $drink · $counted ml sayılır';
  }

  @override
  String get deleteEntryTooltip => 'Kaydı sil';

  @override
  String get containerGlass => 'Bardak';

  @override
  String get containerMug => 'Kupa';

  @override
  String get containerBottle => 'Matara';

  @override
  String get entryEditTitle => 'Kaydı düzenle';

  @override
  String get entryAddTitle => 'Kayıt ekle';

  @override
  String get entryAmountLabel => 'Miktar (ml)';

  @override
  String get entryDayAndTime => 'Gün ve saat';

  @override
  String get entryPickDay => 'Gün seç';

  @override
  String get entryPickTime => 'Saat seç';

  @override
  String get entryFutureError => 'Gelecek bir saat seçemezsin';

  @override
  String get recordsTitle => 'Su kayıtları';

  @override
  String get periodAverage => 'Günlük ortalama';

  @override
  String get periodGoals => 'Hedefe ulaşılan gün';

  @override
  String get recordsWeekly => 'Haftalık';

  @override
  String get recordsMonthly => 'Aylık';

  @override
  String get previousPeriod => 'Önceki dönem';

  @override
  String get nextPeriod => 'Sonraki dönem';

  @override
  String get weeklyProgress => 'Haftalık ilerleme';

  @override
  String dailyGoalMl(int goal) {
    return 'Günlük hedef $goal ml';
  }

  @override
  String get tapDayHint => 'Ayrıntılar için bir güne dokun';

  @override
  String get protectedSuffix => ', korundu';

  @override
  String get monthlyView => 'Aylık görünüm';

  @override
  String get dayProtectedNote =>
      'Korundu: kaçırma hakkın kullanıldı, seri devam ediyor.';

  @override
  String get noEntriesForDay => 'Bu gün için su kaydı yok.';

  @override
  String get addEntryButton => 'Kayıt ekle';

  @override
  String compactThousands(String value) {
    return '${value}k';
  }

  @override
  String get reminderPreview => 'Bildirim önizlemesi';

  @override
  String get reminderTry => 'Örneği göster';

  @override
  String get sipMorning => 'Sabah';

  @override
  String get sipDay => 'Gündüz';

  @override
  String get sipEvening => 'Akşam';

  @override
  String sipEarly(String line) {
    return 'Günaydın! $line';
  }

  @override
  String sipLate(String line) {
    return 'İyi akşamlar! $line';
  }

  @override
  String pandaEarly(String name) {
    return '$name bambuların arasında uyandı. Güne bir yudum suyla başlayalım mı?';
  }

  @override
  String pandaLate(String name) {
    return '$name ateş böceklerini izliyor. Beraber bir su molası verelim mi?';
  }

  @override
  String catEarly(String name) {
    return '$name gerindi, patilerini uzattı. Miyav, bir yudum su?';
  }

  @override
  String catLate(String name) {
    return '$name minderine kıvrıldı. Mırrr, bir yudum suya ne dersin?';
  }

  @override
  String wolfEarly(String name) {
    return '$name ormanda sabah izinde. Pınarda bir su molası?';
  }

  @override
  String wolfLate(String name) {
    return '$name ay ışığında sürüyü topladı. Su molasına katılır mısın?';
  }

  @override
  String appleEarly(String name) {
    return '$name sabah çiyiyle parlıyor. Bir yudum suyla tazelenelim mi?';
  }

  @override
  String appleLate(String name) {
    return '$name dalında hafifçe sallanıyor. Birlikte bir yudum su içelim mi?';
  }

  @override
  String get reminderTitle => 'Su hatırlatıcısı';

  @override
  String get reminderOn => 'Hatırlatıcı açık';

  @override
  String get reminderOnSub => 'Karakterin susayınca sana nazikçe haber verir';

  @override
  String get reminderStart => 'Başlangıç';

  @override
  String get reminderEnd => 'Bitiş';

  @override
  String get reminderStartHelp => 'Başlangıç saati';

  @override
  String get reminderEndHelp => 'Bitiş saati';

  @override
  String get reminderInterval => 'Tekrarlama sıklığı';

  @override
  String get interval30 => '30 dakikada bir';

  @override
  String get interval60 => '1 saatte bir';

  @override
  String get interval90 => '1,5 saatte bir';

  @override
  String get interval120 => '2 saatte bir';

  @override
  String get interval180 => '3 saatte bir';

  @override
  String get nextReminderNone => 'Sonraki hatırlatma: yok';

  @override
  String get nextReminderNow => 'Sonraki hatırlatma: şimdi';

  @override
  String nextReminderAt(String time) {
    return 'Sonraki hatırlatma: $time';
  }

  @override
  String nextReminderTomorrow(String time) {
    return 'Sonraki hatırlatma: Yarın $time';
  }

  @override
  String firstReminderAt(String time) {
    return 'İlk hatırlatma: $time';
  }

  @override
  String firstReminderTomorrow(String time) {
    return 'İlk hatırlatma: yarın $time';
  }

  @override
  String get hintGoalReached =>
      'Bugünkü hedef tamam, bugün sessiz kalıyorum. Aferin!';

  @override
  String get hintCapReached => 'Bugünlük hatırlatmalar tamam.';

  @override
  String get hintEndOfDay => 'Bugünlük bu kadar, iyi dinlenmeler.';

  @override
  String get hintInvalidWindow =>
      'Uyanık saatleri biraz genişletirsen hatırlatma gelir.';

  @override
  String get hintRetry =>
      'Yumuşak bir hatırlatma: bir yudum içmediysen sorarım.';

  @override
  String get hintNormal => 'Son içtiğin andan itibaren sayılır.';

  @override
  String get reminderOff => 'Hatırlatıcı kapalı';

  @override
  String get reminderOffHint => 'Açmak için yukarıdaki anahtarı kullan.';

  @override
  String get stopAtGoal => 'Hedefe ulaşınca sus';

  @override
  String get stopAtGoalSub =>
      'Günlük hedef tamamlanınca o gün hatırlatma gelmez';

  @override
  String get dailyMax => 'Günlük en fazla';

  @override
  String dailyCapCount(int n) {
    return '$n hatırlatma';
  }

  @override
  String get decrease => 'Azalt';

  @override
  String get increase => 'Artır';

  @override
  String get phoneNotifications => 'Telefon bildirimi';

  @override
  String get phoneNotifGranted =>
      'Açık. Uygulama kapalıyken de hatırlatma gelir.';

  @override
  String get phoneNotifDenied =>
      'Bildirim izni kapalı. Telefon ayarlarında HydroSen için bildirimleri açarsan hatırlatma gelir.';

  @override
  String get phoneNotifAsk => 'Hatırlatıcıyı açınca bildirim izni istenir.';

  @override
  String get browserNotifications => 'Tarayıcı bildirimi';

  @override
  String get browserNotifGranted =>
      'Açık. Sekme arka plandayken bildirim gelir.';

  @override
  String get browserNotifDenied =>
      'Tarayıcı bildirimi engelledi. Adres çubuğundaki kilit simgesinden izin verebilirsin.';

  @override
  String get browserNotifAsk =>
      'Bu sekme arka plandayken de haber vermemi ister misin?';

  @override
  String get allowNotifications => 'Bildirimlere izin ver';

  @override
  String get reminderFooterPhone =>
      'Uygulama açıkken hatırlatma ekranda görünür; kapalıyken telefon bildirimi gelir. Zamanlar birkaç dakika kayabilir.';

  @override
  String get reminderFooterWeb =>
      'Hatırlatmalar uygulama açıkken görünür. Telefonda arka plan bildirimi, uygulama telefona kurulunca eklenecek.';

  @override
  String get windowErrRange => 'Saat 00:00 ile 23:59 arasında olmalı.';

  @override
  String get windowErrEndBeforeStart =>
      'Bitiş saati başlangıçtan sonra olmalı.';

  @override
  String get windowErrTooShort => 'Uyanık saatler en az 30 dakika olmalı.';

  @override
  String get notificationTitle => 'HydroSen';

  @override
  String get notificationChannelName => 'Su hatırlatıcı';

  @override
  String get notificationChannelDescription =>
      'Karakterin susayınca gönderdiği hatırlatmalar';

  @override
  String get themePickTitle => 'Tema seç';

  @override
  String get filterAll => 'Tümü';

  @override
  String get filterFavorites => 'Favoriler';

  @override
  String get favoriteHintText => 'Uzun bas: favorilere ekle';

  @override
  String get favoriteHintSemantics => 'Gizlemek için dokun';

  @override
  String get favoriteAdded => 'Favorilere eklendi';

  @override
  String get favoriteRemoved => 'Favorilerden çıkarıldı';

  @override
  String get favoriteValue => 'favori';

  @override
  String removeFromFavorites(String name) {
    return '$name favorilerden çıkar';
  }

  @override
  String addToFavorites(String name) {
    return '$name favorilere ekle';
  }

  @override
  String get catAnimals => 'Hayvanlar';

  @override
  String get catFruitsTreats => 'Meyve ve tatlılar';

  @override
  String get catSports => 'Spor';

  @override
  String get catFantasySpace => 'Fantastik ve uzay';

  @override
  String get catNatureSeasons => 'Doğa ve mevsim';

  @override
  String get catOther => 'Diğer';

  @override
  String get shapeChubby => 'Tombul';

  @override
  String get shapeSlim => 'İnce';

  @override
  String get themeMoreSettings =>
      'Kutlama, yazı tipi ve ayrıntılı görünüm ayarları';

  @override
  String get profileTitle => 'Profil';

  @override
  String get personalSettings => 'Kişisel ayarlar';

  @override
  String get dailyGoal => 'Günlük hedef';

  @override
  String get glassSize => 'Bardak boyu';

  @override
  String get themeLabel => 'Tema';

  @override
  String get editSettings => 'Ayarları düzenle';

  @override
  String get widgetSoonTitle => 'Ana ekran widget\'ı (yakında)';

  @override
  String get widgetSoonBody =>
      'Karakterin ve bugünkü suyun telefonun ana ekranında görünecek. Widget telefon sürümüyle gelecek.';

  @override
  String widgetPreviewSemantics(
    String size,
    String name,
    String amount,
    int percent,
    String streak,
  ) {
    return 'Ana ekran widget önizlemesi, $size: $name, $amount, yüzde $percent, $streak';
  }

  @override
  String widgetStreakDay(int n) {
    return '$n. gün';
  }

  @override
  String get widgetStreakNew => 'Yeni seri';

  @override
  String get languageTitle => 'Dil / Language';

  @override
  String get languageSystem => 'Sistem dili';

  @override
  String get languageTurkish => 'Türkçe';

  @override
  String get languageEnglish => 'English';

  @override
  String get settingsTitle => 'Ayarlar';

  @override
  String get settingsSaveFailed =>
      'Ayarlar cihaza saklanamadı; uygulamayı kapatırsan kaybolabilir.';

  @override
  String get bottleShape => 'Termos biçimi';

  @override
  String get characterSpeech => 'Karakter konuşma baloncukları';

  @override
  String get waterSound => 'Su ekleme sesi';

  @override
  String get animatedCelebrations => 'Hareketli kutlamalar';

  @override
  String get animatedCelebrationsSub => 'Hedefe ulaşınca karakter hareket eder';

  @override
  String get containersSub =>
      'Özel miktar penceresinde tek dokunuşla seçersin.';

  @override
  String get editContainerTooltip => 'Kabı düzenle';

  @override
  String get deleteContainerTooltip => 'Kabı sil';

  @override
  String get keepOneContainer => 'En az bir kap kalmalı';

  @override
  String get addContainer => 'Kap ekle';

  @override
  String get enterAName => 'Bir ad yaz';

  @override
  String get containerNameLabel => 'Ad';

  @override
  String get nameYourBuddy => 'Karakterine bir isim ver';

  @override
  String themeNameNow(String theme, String name) {
    return '$theme temasının adı şimdi: $name';
  }

  @override
  String get bottleNameLabel => 'Matara adı';

  @override
  String bottleNameHelper(String name) {
    return 'Boş bırakırsan ad \"$name\" olur.';
  }

  @override
  String nameBackToTheme(String name) {
    return 'İsim tema adına döndü: $name.';
  }

  @override
  String nameSaved(String name) {
    return 'Güzel isim! $name artık seninle.';
  }

  @override
  String nameTooLong(int max) {
    return 'Bu isim biraz uzun oldu. En fazla $max harf olabilir.';
  }

  @override
  String get nameInappropriate =>
      'Bu ismi kullanamıyoruz. Başka güzel bir isim bulalım mı?';

  @override
  String get nameInvalidChars =>
      'İsimde sadece harf, rakam ve boşluk olabilir.';

  @override
  String get backupTitle => 'Yedekle ve geri yükle';

  @override
  String get backupBody =>
      'Kayıtların, ayarların ve rozetlerin tek bir dosyada saklanır; istediğin zaman geri yükleyebilirsin.';

  @override
  String get backupCreate => 'Yedek dosyası oluştur';

  @override
  String get backupRestore => 'Yedekten geri yükle';

  @override
  String backupReady(String name) {
    return 'Yedek dosyası hazır: $name';
  }

  @override
  String get backupFailed => 'Yedek dosyası oluşturulamadı. Tekrar dene.';

  @override
  String get backupExportLater => 'Yedek dosyası telefon sürümüyle gelecek.';

  @override
  String get backupRestoreLater => 'Geri yükleme telefon sürümüyle gelecek.';

  @override
  String get backupRestored => 'Yedek geri yüklendi.';

  @override
  String get backupConfirmTitle => 'Yedek geri yüklensin mi?';

  @override
  String get backupConfirmBody => 'Mevcut verilerin yerini alır.';

  @override
  String get backupConfirmOk => 'Geri yükle';

  @override
  String backupSummaryEntries(int n) {
    return '$n kayıt';
  }

  @override
  String backupSummaryBadges(int n) {
    return '$n rozet';
  }

  @override
  String get backupErrNotBackup =>
      'Bu dosya bir HydroSen yedeği gibi görünmüyor. Hiçbir şey değişmedi.';

  @override
  String get backupErrCorrupt =>
      'Yedek dosyası bozuk ya da eksik. Hiçbir şey değişmedi.';

  @override
  String get backupErrTooBig => 'Bu dosya çok büyük. Hiçbir şey değişmedi.';

  @override
  String get backupErrNewer =>
      'Bu yedek HydroSen\'in daha yeni bir sürümüyle alınmış. Uygulamayı güncelleyip tekrar dene. Hiçbir şey değişmedi.';

  @override
  String get backupErrRestoreFailed =>
      'Geri yükleme yapılamadı, verilerin olduğu gibi duruyor.';

  @override
  String get streakRewards => 'Seri ödülleri';

  @override
  String get frameCollection => 'Karakter çerçeveleri';

  @override
  String get frameRule =>
      'En son kazandığın çerçeve profiline otomatik takılır. Seri bozulsa da sende kalır.';

  @override
  String get nextBadge => 'Sıradaki rozet';

  @override
  String get allBadgesEarned => 'Tüm rozetleri kazandın!';

  @override
  String get frameUnlocked => 'Kazanıldı';

  @override
  String get framePreview => 'Önizleme';

  @override
  String get badgesTitle => 'Rozetlerim';

  @override
  String get statCurrentStreak => 'Şu anki seri';

  @override
  String get statBestStreak => 'En uzun seri';

  @override
  String get statShields => 'Kaçırma hakkı';

  @override
  String shieldsSemantics(int n, int max) {
    return 'Kaçırma hakkı: $n / $max';
  }

  @override
  String get shieldRule =>
      'Her 7 hedef gününde 1 hak kazanırsın, en fazla 2. Bir günü kaçırırsan hak kendiliğinden kullanılır.';

  @override
  String shieldNext(int n) {
    return ' Sonraki hakka $n hedef günü var.';
  }

  @override
  String get streakFresh => 'Yeni bir seri başlıyor! Bugün ilk gün.';

  @override
  String badgeDaysLeft(int n) {
    return '$n gün kaldı';
  }

  @override
  String badgeLockedSemantics(String title, String sub) {
    return '$title rozeti kilitli, $sub';
  }

  @override
  String badgeEarnedSemantics(String title, String sub) {
    return '$title rozeti kazanıldı, $sub';
  }

  @override
  String get badgeFirstEntryTitle => 'İlk kayıt';

  @override
  String get badgeFirstEntryHint => 'İlk suyunu kaydet';

  @override
  String get badgeFirstGoalTitle => 'İlk hedef';

  @override
  String get badgeFirstGoalHint => 'Bir gün hedefe ulaş';

  @override
  String badgeStreakTitle(int d) {
    return '$d gün';
  }

  @override
  String badgeStreakHint(int d) {
    return '$d gün üst üste hedef';
  }

  @override
  String get badgeMedallionDays => 'GÜN';

  @override
  String newBadgeMessage(String name) {
    return 'Yeni rozet: $name!';
  }

  @override
  String streakLineShields(int n) {
    return ' · $n hak';
  }

  @override
  String streakLineDone(int n, String shields) {
    return '$n. gün devam ediyor$shields';
  }

  @override
  String streakLineProtected(String shields) {
    return 'Hakkın kullanıldı, seri devam ediyor$shields';
  }

  @override
  String streakLineToday(int n, String shields) {
    return 'Bugün hedefe ulaşırsan $n. gün olur$shields';
  }

  @override
  String streakSemantics(String text) {
    return 'Seri: $text';
  }

  @override
  String get celebrationDefault => 'Tebrikler! Günlük hedefe ulaştın.';

  @override
  String celebrationNamed(String name) {
    return 'Tebrikler! $name hedefe ulaştı!';
  }

  @override
  String get celebrationVisorLong => 'TEBRİKLER! HEDEFE ULAŞTIN!';

  @override
  String get celebrationVisorShort => 'TEBRİKLER!';

  @override
  String get sfxWoof => 'HAV HAV!';

  @override
  String get sfxBaa => 'Mee!';

  @override
  String get sfxChomp => 'HAP!';

  @override
  String get sfxGrr => 'GRRR!';

  @override
  String get sfxGoal => 'GOL!';

  @override
  String get sfxRoar => 'GRAAH!';

  @override
  String get sfxVroom => 'VINN!';

  @override
  String get sfxSlam => 'Smaç!';

  @override
  String get sfxMoo => 'Möö!';

  @override
  String thermosSemantics(int total, int goal, int percent) {
    return 'Termos, $total / $goal ml, yüzde $percent';
  }

  @override
  String literUnit(String value) {
    return '$value L';
  }

  @override
  String glassFullRemove(int n) {
    return 'Bardak $n, dolu. Son bardağı çıkarmak için dokun';
  }

  @override
  String glassFull(int n) {
    return 'Bardak $n, dolu';
  }

  @override
  String glassEmptyAdd(int n) {
    return 'Bardak $n, boş. Bir bardak eklemek için dokun';
  }

  @override
  String get glassAddAboveGoal => 'Hedefin üstüne bir bardak daha ekle';

  @override
  String get themeNameKlasik => 'Klasik';

  @override
  String get themeNameCilek => 'Çilek';

  @override
  String get themeNameKaplan => 'Kaplan';

  @override
  String get themeNamePanda => 'Panda';

  @override
  String get themeNameTekboynuz => 'Tekboynuz';

  @override
  String get themeNameAstronot => 'Astronot';

  @override
  String get themeNameKamp => 'Kamp';

  @override
  String get themeNameOkyanus => 'Okyanus';

  @override
  String get themeNameAhtapot => 'Ahtapot';

  @override
  String get themeNameKaktus => 'Kaktüs';

  @override
  String get themeNameKardanadam => 'Kardan Adam';

  @override
  String get themeNameAyi => 'Ayı';

  @override
  String get themeNameEjderha => 'Ejderha';

  @override
  String get themeNameRobot => 'Robot';

  @override
  String get themeNameKorsan => 'Korsan';

  @override
  String get themeNameGece => 'Gece';

  @override
  String get themeNameSihirbaz => 'Sihirbaz';

  @override
  String get themeNameMaviejderha => 'Mavi Ejderha';

  @override
  String get themeNameKedi => 'Kedi';

  @override
  String get themeNameKopek => 'Köpek';

  @override
  String get themeNameTavsan => 'Tavşan';

  @override
  String get themeNamePenguen => 'Penguen';

  @override
  String get themeNameKoala => 'Koala';

  @override
  String get themeNameBaykus => 'Baykuş';

  @override
  String get themeNameTilki => 'Tilki';

  @override
  String get themeNameKurt => 'Kurt';

  @override
  String get themeNameCivciv => 'Civciv';

  @override
  String get themeNameDeve => 'Deve';

  @override
  String get themeNameZurafa => 'Zürafa';

  @override
  String get themeNameYesilelma => 'Yeşil Elma';

  @override
  String get themeNameFutbol => 'Futbol';

  @override
  String get themeNameBasketbol => 'Basketbol';

  @override
  String get themeNameVoleybol => 'Voleybol';

  @override
  String get themeNameKaraejderha => 'Kara Ejderha';

  @override
  String get themeNameYarisarabasi => 'Yarış Arabası';

  @override
  String get themeNamePofuduk => 'Pofuduk Kedi';

  @override
  String get themeNameBulut => 'Bulut';

  @override
  String get themeNameFil => 'Fil';

  @override
  String get themeNameRakun => 'Rakun';

  @override
  String get themeNameKirpi => 'Kirpi';

  @override
  String get themeNameSincap => 'Sincap';

  @override
  String get themeNameAslan => 'Aslan';

  @override
  String get themeNameGeyik => 'Geyik';

  @override
  String get themeNameInek => 'İnek';

  @override
  String get themeNameKoyun => 'Koyun';

  @override
  String get themeNameMaymun => 'Maymun';

  @override
  String get themeNameBoga => 'Boğa';

  @override
  String get themeNameSusamuru => 'Su Samuru';

  @override
  String get themeNameFok => 'Fok';

  @override
  String get themeNameBalina => 'Balina';

  @override
  String get themeNameKarpuz => 'Karpuz';

  @override
  String get themeNameLimon => 'Limon';

  @override
  String get themeNameAvokado => 'Avokado';

  @override
  String get themeNameDondurma => 'Dondurma';

  @override
  String get themeNameSonbahar => 'Sonbahar';

  @override
  String get themeNameKurbaga => 'Kurbağa';

  @override
  String remindKlasik1(String name) {
    return '$name susadı! Bir yudum su ister misin?';
  }

  @override
  String remindKlasik2(String name) {
    return '$name: \"Serin bir yudum çok iyi gelir!\"';
  }

  @override
  String remindCilek1(String name) {
    return '$name susadı! Tatlı bir yudum su ister misin?';
  }

  @override
  String remindCilek2(String name) {
    return '$name: \"Bir yudum su, bir de gülücük!\"';
  }

  @override
  String remindKaplan1(String name) {
    return '$name susadı! Gürrr, bir yudum su lazım.';
  }

  @override
  String remindKaplan2(String name) {
    return '$name: \"Güçlü kalmak için küçük bir yudum!\"';
  }

  @override
  String remindPanda1(String name) {
    return '$name susadı! Bambu yemeden önce bir yudum su?';
  }

  @override
  String remindPanda2(String name) {
    return '$name: \"Bir yudum su, sonra mışıl mışıl!\"';
  }

  @override
  String remindTekboynuz1(String name) {
    return '$name susadı! Sihirli bir yudum su ister misin?';
  }

  @override
  String remindTekboynuz2(String name) {
    return '$name: \"Pırıl pırıl bir yudum zamanı!\"';
  }

  @override
  String remindAstronot1(String name) {
    return '$name susadı! Uzay yolculuğuna bir yudum su?';
  }

  @override
  String remindAstronot2(String name) {
    return '$name: \"Roketi doldurmadan önce su molası!\"';
  }

  @override
  String remindKamp1(String name) {
    return '$name susadı! Kamp ateşinin başında bir yudum su?';
  }

  @override
  String remindKamp2(String name) {
    return '$name: \"Macera öncesi serin bir yudum!\"';
  }

  @override
  String remindOkyanus1(String name) {
    return '$name susadı! Dalgalar kadar ferah bir yudum?';
  }

  @override
  String remindOkyanus2(String name) {
    return '$name: \"Su benim evim, bir yudum da sen iç!\"';
  }

  @override
  String remindAhtapot1(String name) {
    return '$name susadı! Sekiz kolum da su istiyor!';
  }

  @override
  String remindAhtapot2(String name) {
    return '$name: \"Bir yudum su, kollar kıpır kıpır!\"';
  }

  @override
  String remindKaktus1(String name) {
    return '$name susadı! Çöldeki en tatlı şey bir yudum su.';
  }

  @override
  String remindKaktus2(String name) {
    return '$name: \"Dikenlerim var ama kalbim yumuşak, su ister misin?\"';
  }

  @override
  String remindKardanadam1(String name) {
    return '$name susadı! Soğuk bir yudum su ister misin?';
  }

  @override
  String remindKardanadam2(String name) {
    return '$name: \"Erimeden önce bir yudum su!\"';
  }

  @override
  String remindAyi1(String name) {
    return '$name susadı! Hmm, bir yudum su iyi gider.';
  }

  @override
  String remindAyi2(String name) {
    return '$name: \"Kış uykusundan önce küçük bir yudum!\"';
  }

  @override
  String remindEjderha1(String name) {
    return '$name susadı! Ateşi söndürmeye bir yudum su?';
  }

  @override
  String remindEjderha2(String name) {
    return '$name: \"Vaktini ayır, bir yudum su içelim!\"';
  }

  @override
  String remindMaviejderha1(String name) {
    return '$name susadı! Serin bir yudum su ister misin?';
  }

  @override
  String remindMaviejderha2(String name) {
    return '$name: \"Gökyüzünde uçmadan önce bir yudum!\"';
  }

  @override
  String remindKaraejderha1(String name) {
    return '$name susadı! Gece uçuşu için bir yudum su?';
  }

  @override
  String remindKaraejderha2(String name) {
    return '$name: \"Küçük bir yudum, büyük bir güç!\"';
  }

  @override
  String remindRobot1(String name) {
    return '$name susadı! Bip bop, su molası zamanı.';
  }

  @override
  String remindRobot2(String name) {
    return '$name: \"Pilleri doldurmak için bir yudum su!\"';
  }

  @override
  String remindKorsan1(String name) {
    return '$name susadı! Yoho, bir yudum su ister misin?';
  }

  @override
  String remindKorsan2(String name) {
    return '$name: \"Gemiyi yüzdürmek için tatlı su lazım!\"';
  }

  @override
  String remindGece1(String name) {
    return '$name susadı! Yıldızlar altında bir yudum su?';
  }

  @override
  String remindGece2(String name) {
    return '$name: \"Sessiz bir yudum, tatlı bir mola.\"';
  }

  @override
  String remindSihirbaz1(String name) {
    return '$name susadı! Sihirli bir yudum su ister misin?';
  }

  @override
  String remindSihirbaz2(String name) {
    return '$name: \"Abrakadabra! Bir yudum su zamanı.\"';
  }

  @override
  String remindKedi1(String name) {
    return '$name susadı! Miyav, bir yudum su ister misin?';
  }

  @override
  String remindKedi2(String name) {
    return '$name: \"Mırrr, taze su çok güzel olur!\"';
  }

  @override
  String remindPofuduk1(String name) {
    return '$name susadı! Miyav, bir yudum su ister misin?';
  }

  @override
  String remindPofuduk2(String name) {
    return '$name: \"Mırıl mırıl, küçük bir su molası?\"';
  }

  @override
  String remindKopek1(String name) {
    return '$name susadı! Hav hav, bir yudum su ister misin?';
  }

  @override
  String remindKopek2(String name) {
    return '$name: \"Kuyruğum sallanıyor, su vakti!\"';
  }

  @override
  String remindTavsan1(String name) {
    return '$name susadı! Havuçtan önce bir yudum su?';
  }

  @override
  String remindTavsan2(String name) {
    return '$name: \"Zıp zıp, bir yudum su molası!\"';
  }

  @override
  String remindPenguen1(String name) {
    return '$name susadı! Buz gibi bir yudum su ister misin?';
  }

  @override
  String remindPenguen2(String name) {
    return '$name: \"Pat pat yürüdüm, şimdi su molası!\"';
  }

  @override
  String remindKoala1(String name) {
    return '$name susadı! Uykudan önce bir yudum su?';
  }

  @override
  String remindKoala2(String name) {
    return '$name: \"Sarılırken küçük bir su molası verelim.\"';
  }

  @override
  String remindBaykus1(String name) {
    return '$name susadı! Hu hu, bir yudum su ister misin?';
  }

  @override
  String remindBaykus2(String name) {
    return '$name: \"Bilge baykuş der ki: bir yudum su iç.\"';
  }

  @override
  String remindDeve1(String name) {
    return '$name susadı! Çöl yolunda bir yudum su molası?';
  }

  @override
  String remindDeve2(String name) {
    return '$name: \"Yavaş yavaş gidelim, ama su içmeyi unutmayalım.\"';
  }

  @override
  String remindZurafa1(String name) {
    return '$name susadı! Boynum uzun ama su çok uzakta kalmasın.';
  }

  @override
  String remindZurafa2(String name) {
    return '$name: \"Yukarıdan bakınca bir yudum su zamanı görünüyor!\"';
  }

  @override
  String remindTilki1(String name) {
    return '$name susadı! Kurnaz tilki bir yudum su istiyor.';
  }

  @override
  String remindTilki2(String name) {
    return '$name: \"Küçük bir yudum, büyük bir ferahlık!\"';
  }

  @override
  String remindKurt1(String name) {
    return '$name susadı! Auuu, bir yudum su ister misin?';
  }

  @override
  String remindKurt2(String name) {
    return '$name: \"Sürüyle birlikte su molası!\"';
  }

  @override
  String remindCivciv1(String name) {
    return '$name susadı! Cik cik, bir yudum su ister misin?';
  }

  @override
  String remindCivciv2(String name) {
    return '$name: \"Minik gagamla bir yudum su içeyim mi?\"';
  }

  @override
  String remindYesilelma1(String name) {
    return '$name susadı! Çıtır çıtır bir su molası?';
  }

  @override
  String remindYesilelma2(String name) {
    return '$name: \"Bir yudum su, bir de gülümseme!\"';
  }

  @override
  String remindFutbol1(String name) {
    return '$name susadı! Maç arasında bir yudum su?';
  }

  @override
  String remindFutbol2(String name) {
    return '$name: \"Devre arası! Bir yudum su iç.\"';
  }

  @override
  String remindBasketbol1(String name) {
    return '$name susadı! Smaçtan önce bir yudum su?';
  }

  @override
  String remindBasketbol2(String name) {
    return '$name: \"Süre durdu, su molası zamanı!\"';
  }

  @override
  String remindVoleybol1(String name) {
    return '$name susadı! Servisten önce bir yudum su?';
  }

  @override
  String remindVoleybol2(String name) {
    return '$name: \"Küçük bir mola, sonra tekrar oynarız!\"';
  }

  @override
  String remindYarisarabasi1(String name) {
    return '$name susadı! Pit stop zamanı: bir yudum su?';
  }

  @override
  String remindYarisarabasi2(String name) {
    return '$name: \"Vrum vrum! Yakıt yerine bir yudum su.\"';
  }

  @override
  String remindBulut1(String name) {
    return '$name susadı! Yağmur yağdırmadan önce bir yudum su?';
  }

  @override
  String remindBulut2(String name) {
    return '$name: \"Hafif bir yudum, pamuk gibi bir mola.\"';
  }

  @override
  String remindFil1(String name) {
    return '$name susadı! Hortumum su istiyor!';
  }

  @override
  String remindFil2(String name) {
    return '$name: \"Hortumla bir yudum, ferah bir mola!\"';
  }

  @override
  String remindRakun1(String name) {
    return '$name susadı! Maskeli rakun bir yudum su istiyor.';
  }

  @override
  String remindRakun2(String name) {
    return '$name: \"Küçük elimle bir yudum su alayım mı?\"';
  }

  @override
  String remindKirpi1(String name) {
    return '$name susadı! Dikenlerim yumuşadı, su ister misin?';
  }

  @override
  String remindKirpi2(String name) {
    return '$name: \"Küçük bir yudum, kocaman bir mutluluk!\"';
  }

  @override
  String remindSincap1(String name) {
    return '$name susadı! Fındıktan önce bir yudum su?';
  }

  @override
  String remindSincap2(String name) {
    return '$name: \"Ağaca tırmanmadan küçük bir su molası!\"';
  }

  @override
  String remindAslan1(String name) {
    return '$name susadı! Kükremeden önce bir yudum su?';
  }

  @override
  String remindAslan2(String name) {
    return '$name: \"Cesur aslan serin bir yudum istiyor!\"';
  }

  @override
  String remindGeyik1(String name) {
    return '$name susadı! Ormanda serin bir yudum su?';
  }

  @override
  String remindGeyik2(String name) {
    return '$name: \"Dere kenarında küçük bir mola verelim.\"';
  }

  @override
  String remindInek1(String name) {
    return '$name susadı! Möö, bir yudum su ister misin?';
  }

  @override
  String remindInek2(String name) {
    return '$name: \"Çayırda yürüdüm, şimdi su molası!\"';
  }

  @override
  String remindKoyun1(String name) {
    return '$name susadı! Mee, bir yudum su ister misin?';
  }

  @override
  String remindKoyun2(String name) {
    return '$name: \"Pamuk gibi bir mola, bir yudum su!\"';
  }

  @override
  String remindMaymun1(String name) {
    return '$name susadı! Ooh ooh, bir yudum su ister misin?';
  }

  @override
  String remindMaymun2(String name) {
    return '$name: \"Muzdan önce küçük bir su molası!\"';
  }

  @override
  String remindBoga1(String name) {
    return '$name susadı! Güçlü kalmak için bir yudum su?';
  }

  @override
  String remindBoga2(String name) {
    return '$name: \"Küçük bir yudum, koca bir enerji!\"';
  }

  @override
  String remindSusamuru1(String name) {
    return '$name susadı! Suda yüzerken bir yudum da içsek?';
  }

  @override
  String remindSusamuru2(String name) {
    return '$name: \"Su benim en iyi arkadaşım, sen de iç!\"';
  }

  @override
  String remindFok1(String name) {
    return '$name susadı! Buzun üstünde bir yudum su?';
  }

  @override
  String remindFok2(String name) {
    return '$name: \"Küçük bir mola, ferah bir yudum!\"';
  }

  @override
  String remindBalina1(String name) {
    return '$name susadı! Büyük denizde minik bir yudum?';
  }

  @override
  String remindBalina2(String name) {
    return '$name: \"Fışşş! Bir yudum su zamanı.\"';
  }

  @override
  String remindKarpuz1(String name) {
    return '$name susadı! Serin, sulu bir yudum ister misin?';
  }

  @override
  String remindKarpuz2(String name) {
    return '$name: \"Yaz tadında bir su molası!\"';
  }

  @override
  String remindLimon1(String name) {
    return '$name susadı! Ferah bir yudum su ister misin?';
  }

  @override
  String remindLimon2(String name) {
    return '$name: \"Bir yudum su, bir de gülücük!\"';
  }

  @override
  String remindAvokado1(String name) {
    return '$name susadı! Bir yudum su ister misin?';
  }

  @override
  String remindAvokado2(String name) {
    return '$name: \"Kremsi bir mola, serin bir yudum!\"';
  }

  @override
  String remindDondurma1(String name) {
    return '$name susadı! Erimeden önce bir yudum su?';
  }

  @override
  String remindDondurma2(String name) {
    return '$name: \"Dondurmadan sonra su da çok güzel!\"';
  }

  @override
  String remindSonbahar1(String name) {
    return '$name susadı! Yapraklar arasında bir yudum su?';
  }

  @override
  String remindSonbahar2(String name) {
    return '$name: \"Sıcak bir gün, serin bir yudum!\"';
  }

  @override
  String remindKurbaga1(String name) {
    return '$name susadı! Vıraak, bir yudum su ister misin?';
  }

  @override
  String remindKurbaga2(String name) {
    return '$name: \"Zıplamadan önce küçük bir su molası!\"';
  }

  @override
  String remindFallback1(String name) {
    return '$name susadı! Bir yudum su ister misin?';
  }

  @override
  String remindFallback2(String name) {
    return '$name küçük bir su molası istiyor.';
  }

  @override
  String remindFallback3(String name) {
    return 'Su vakti! $name seninle içmek istiyor.';
  }

  @override
  String remindRetry1(String name) {
    return 'Acele yok! $name hazır olunca bir yudum bekliyor.';
  }

  @override
  String remindRetry2(String name) {
    return '$name hâlâ biraz susamış. Küçük bir yudum yeter!';
  }

  @override
  String remindRetry3(String name) {
    return 'Müsait olunca $name için bir yudum, olur mu?';
  }

  @override
  String get undo => 'Geri al';

  @override
  String get entryDeletedToast => 'Kayıt silindi';

  @override
  String get glassRemovedToast => 'Bir bardak çıkarıldı';

  @override
  String get reminderOffCard => 'Şu an hatırlatma gelmeyecek';

  @override
  String get startupErrorTitle => 'HydroSen açılamadı';

  @override
  String get startupErrorBody =>
      'Başlatma sırasında bir sorun oluştu. Uygulamayı tamamen kapatıp yeniden aç; sürerse tekrar dene düğmesine bas.';

  @override
  String get startupErrorRetry => 'Tekrar dene';

  @override
  String get privacyTitle => 'Gizlilik Politikası';

  @override
  String get privacySubtitle =>
      'Çevrimdışı su takibi, isteğe bağlı hava durumu';

  @override
  String get privacyBody =>
      'Su takibi çevrimdışı çalışır. Canlı hava durumu isteğe bağlıdır. GPS kullanılmaz. Bir şehir seçip özelliği açarsan Open-Meteo seçilen şehrin merkez koordinatlarını ve IP adresini görür. Su kayıtların paylaşılmaz. Profil → Hava durumu bölümünden kapatabilirsin.\n\nYayın adresi:\nhttps://rectus21.github.io/hydrosen/privacy.html';

  @override
  String get privacyCopyUrl => 'Bağlantıyı kopyala';

  @override
  String get privacyUrlCopied => 'Gizlilik politikası bağlantısı kopyalandı.';
}
