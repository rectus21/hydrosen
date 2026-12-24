// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'HydroSen';

  @override
  String get cancel => 'Cancel';

  @override
  String get add => 'Add';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get close => 'Close';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get decimalSeparator => '.';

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
    return '$p%';
  }

  @override
  String get exampleAmount200 => 'e.g. 200';

  @override
  String get exampleAmount250 => 'e.g. 250';

  @override
  String get exampleContainerName => 'e.g. Bottle';

  @override
  String amountRangeError(int max) {
    return 'Enter a number between 1 and $max';
  }

  @override
  String amountRangeErrorMinMax(int min, int max) {
    return 'Enter a number between $min and $max';
  }

  @override
  String get month01 => 'January';

  @override
  String get month02 => 'February';

  @override
  String get month03 => 'March';

  @override
  String get month04 => 'April';

  @override
  String get month05 => 'May';

  @override
  String get month06 => 'June';

  @override
  String get month07 => 'July';

  @override
  String get month08 => 'August';

  @override
  String get month09 => 'September';

  @override
  String get month10 => 'October';

  @override
  String get month11 => 'November';

  @override
  String get month12 => 'December';

  @override
  String get monthShort01 => 'Jan';

  @override
  String get monthShort02 => 'Feb';

  @override
  String get monthShort03 => 'Mar';

  @override
  String get monthShort04 => 'Apr';

  @override
  String get monthShort05 => 'May';

  @override
  String get monthShort06 => 'Jun';

  @override
  String get monthShort07 => 'Jul';

  @override
  String get monthShort08 => 'Aug';

  @override
  String get monthShort09 => 'Sep';

  @override
  String get monthShort10 => 'Oct';

  @override
  String get monthShort11 => 'Nov';

  @override
  String get monthShort12 => 'Dec';

  @override
  String get weekdayShort1 => 'Mon';

  @override
  String get weekdayShort2 => 'Tue';

  @override
  String get weekdayShort3 => 'Wed';

  @override
  String get weekdayShort4 => 'Thu';

  @override
  String get weekdayShort5 => 'Fri';

  @override
  String get weekdayShort6 => 'Sat';

  @override
  String get weekdayShort7 => 'Sun';

  @override
  String dateDayMonth(int day, String month) {
    return '$month $day';
  }

  @override
  String dateLong(int day, String month, int year) {
    return '$month $day, $year';
  }

  @override
  String monthYear(String month, int year) {
    return '$month $year';
  }

  @override
  String weekRangeSameMonth(int d1, int d2, String month, int year) {
    return '$month $d1–$d2, $year';
  }

  @override
  String weekRangeDiffMonth(int d1, String m1, int d2, String m2, int year) {
    return '$m1 $d1 – $m2 $d2, $year';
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
    return '$m1 $d1, $y1 – $m2 $d2, $y2';
  }

  @override
  String get navDaily => 'Today';

  @override
  String get navRecords => 'Log';

  @override
  String get navReminder => 'Reminders';

  @override
  String get navTheme => 'Theme';

  @override
  String get navProfile => 'Profile';

  @override
  String get tooltipSettings => 'Settings';

  @override
  String get recordsSaveFailed =>
      'Your entries couldn’t be saved on this device. They may be lost if you close the app.';

  @override
  String goalPercentText(int p) {
    return '$p% of today’s goal';
  }

  @override
  String get customAmount => 'Custom amount';

  @override
  String get customAmountTitle => 'Custom amount (ml)';

  @override
  String get quickRemove1 => '−1 glass';

  @override
  String get quickAdd1 => '+1 glass';

  @override
  String get quickAdd2 => '+2 glasses';

  @override
  String get quickDrink => 'Sip!';

  @override
  String get myContainers => 'My cups';

  @override
  String get drinkTypeLabel => 'Drink type';

  @override
  String get drinkWater => 'Water';

  @override
  String get drinkMineral => 'Mineral water';

  @override
  String get drinkAyran => 'Ayran';

  @override
  String get drinkTea => 'Tea';

  @override
  String get drinkCoffee => 'Coffee';

  @override
  String get drinkWaterLower => 'water';

  @override
  String get drinkMineralLower => 'mineral water';

  @override
  String get drinkAyranLower => 'ayran';

  @override
  String get drinkTeaLower => 'tea';

  @override
  String get drinkCoffeeLower => 'coffee';

  @override
  String entryTitleCounted(int ml, String drink, int counted) {
    return '$ml ml $drink · counted as $counted ml';
  }

  @override
  String countedHint(int ml, String drink, int counted) {
    return '$ml ml $drink · counts as $counted ml';
  }

  @override
  String get deleteEntryTooltip => 'Delete entry';

  @override
  String get containerGlass => 'Glass';

  @override
  String get containerMug => 'Mug';

  @override
  String get containerBottle => 'Bottle';

  @override
  String get entryEditTitle => 'Edit entry';

  @override
  String get entryAddTitle => 'Add entry';

  @override
  String get entryAmountLabel => 'Amount (ml)';

  @override
  String get entryDayAndTime => 'Day and time';

  @override
  String get entryPickDay => 'Pick a day';

  @override
  String get entryPickTime => 'Pick a time';

  @override
  String get entryFutureError => 'You can’t pick a time in the future';

  @override
  String get recordsTitle => 'Water log';

  @override
  String get periodAverage => 'Daily average';

  @override
  String get periodGoals => 'Days at goal';

  @override
  String get recordsWeekly => 'Weekly';

  @override
  String get recordsMonthly => 'Monthly';

  @override
  String get previousPeriod => 'Previous period';

  @override
  String get nextPeriod => 'Next period';

  @override
  String get weeklyProgress => 'Weekly progress';

  @override
  String dailyGoalMl(int goal) {
    return 'Daily goal: $goal ml';
  }

  @override
  String get tapDayHint => 'Tap a day for details';

  @override
  String get protectedSuffix => ', protected';

  @override
  String get monthlyView => 'Monthly view';

  @override
  String get dayProtectedNote =>
      'Protected: you used a skip shield, so your streak keeps going.';

  @override
  String get noEntriesForDay => 'No water logged for this day.';

  @override
  String get addEntryButton => 'Add entry';

  @override
  String compactThousands(String value) {
    return '${value}k';
  }

  @override
  String get reminderPreview => 'Notification preview';

  @override
  String get reminderTry => 'Show sample';

  @override
  String get sipMorning => 'Morning';

  @override
  String get sipDay => 'Daytime';

  @override
  String get sipEvening => 'Evening';

  @override
  String sipEarly(String line) {
    return 'Good morning! $line';
  }

  @override
  String sipLate(String line) {
    return 'Good evening! $line';
  }

  @override
  String pandaEarly(String name) {
    return '$name woke up in the bamboo grove. Start the day with a sip of water?';
  }

  @override
  String pandaLate(String name) {
    return '$name is watching the fireflies. How about a water break together?';
  }

  @override
  String catEarly(String name) {
    return '$name is stretching those paws. Meow, a sip of water?';
  }

  @override
  String catLate(String name) {
    return '$name curled up on a cushion. Purrr, how about a sip of water?';
  }

  @override
  String wolfEarly(String name) {
    return '$name is on the morning trail. Stop for water at the spring?';
  }

  @override
  String wolfLate(String name) {
    return '$name gathered the pack under the moon. Join us for a water break?';
  }

  @override
  String appleEarly(String name) {
    return '$name is glistening with morning dew. Freshen up with a sip of water?';
  }

  @override
  String appleLate(String name) {
    return '$name is swaying on a branch. Share a sip of water?';
  }

  @override
  String get reminderTitle => 'Water reminders';

  @override
  String get reminderOn => 'Reminders on';

  @override
  String get reminderOnSub =>
      'Your buddy gently lets you know when it’s thirsty';

  @override
  String get reminderStart => 'Start';

  @override
  String get reminderEnd => 'End';

  @override
  String get reminderStartHelp => 'Start time';

  @override
  String get reminderEndHelp => 'End time';

  @override
  String get reminderInterval => 'Repeat every';

  @override
  String get interval30 => 'Every 30 minutes';

  @override
  String get interval60 => 'Every hour';

  @override
  String get interval90 => 'Every 1.5 hours';

  @override
  String get interval120 => 'Every 2 hours';

  @override
  String get interval180 => 'Every 3 hours';

  @override
  String get nextReminderNone => 'Next reminder: none';

  @override
  String get nextReminderNow => 'Next reminder: now';

  @override
  String nextReminderAt(String time) {
    return 'Next reminder: $time';
  }

  @override
  String nextReminderTomorrow(String time) {
    return 'Next reminder: tomorrow $time';
  }

  @override
  String firstReminderAt(String time) {
    return 'First reminder: $time';
  }

  @override
  String firstReminderTomorrow(String time) {
    return 'First reminder: tomorrow $time';
  }

  @override
  String get hintGoalReached =>
      'Today’s goal is done, so I’ll stay quiet today. Great job!';

  @override
  String get hintCapReached => 'That’s all the reminders for today.';

  @override
  String get hintEndOfDay => 'That’s it for today. Rest well!';

  @override
  String get hintInvalidWindow =>
      'Make your awake hours a bit longer and reminders will come.';

  @override
  String get hintRetry => 'A gentle nudge: if you haven’t had a sip, I’ll ask.';

  @override
  String get hintNormal => 'Counted from the last time you drank.';

  @override
  String get reminderOff => 'Reminders off';

  @override
  String get reminderOffHint => 'Use the switch above to turn them on.';

  @override
  String get stopAtGoal => 'Stop at goal';

  @override
  String get stopAtGoalSub =>
      'Once today’s goal is done, no more reminders that day';

  @override
  String get dailyMax => 'Daily maximum';

  @override
  String dailyCapCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '# reminders',
      one: '# reminder',
    );
    return '$_temp0';
  }

  @override
  String get decrease => 'Decrease';

  @override
  String get increase => 'Increase';

  @override
  String get phoneNotifications => 'Phone notifications';

  @override
  String get phoneNotifGranted =>
      'On. Reminders arrive even when the app is closed.';

  @override
  String get phoneNotifDenied =>
      'Notifications are off. Turn them on for HydroSen in your phone’s settings to get reminders.';

  @override
  String get phoneNotifAsk =>
      'We’ll ask for notification permission when you turn reminders on.';

  @override
  String get browserNotifications => 'Browser notifications';

  @override
  String get browserNotifGranted =>
      'On. You’ll get a notification when this tab is in the background.';

  @override
  String get browserNotifDenied =>
      'Your browser blocked notifications. You can allow them from the lock icon in the address bar.';

  @override
  String get browserNotifAsk =>
      'Want me to let you know even when this tab is in the background?';

  @override
  String get allowNotifications => 'Allow notifications';

  @override
  String get reminderFooterPhone =>
      'While the app is open, reminders show on screen; when it’s closed, you’ll get a phone notification. Times can drift by a few minutes.';

  @override
  String get reminderFooterWeb =>
      'Reminders show while the app is open. Background notifications on phones will arrive once the app is installed on your phone.';

  @override
  String get windowErrRange => 'The time must be between 00:00 and 23:59.';

  @override
  String get windowErrEndBeforeStart =>
      'The end time must be after the start time.';

  @override
  String get windowErrTooShort =>
      'Awake hours must be at least 30 minutes long.';

  @override
  String get notificationTitle => 'HydroSen';

  @override
  String get notificationChannelName => 'Water reminders';

  @override
  String get notificationChannelDescription =>
      'Reminders your buddy sends when it’s thirsty';

  @override
  String get themePickTitle => 'Pick a theme';

  @override
  String get filterAll => 'All';

  @override
  String get filterFavorites => 'Favorites';

  @override
  String get favoriteHintText => 'Long-press to add to favorites';

  @override
  String get favoriteHintSemantics => 'Tap to hide';

  @override
  String get favoriteAdded => 'Added to favorites';

  @override
  String get favoriteRemoved => 'Removed from favorites';

  @override
  String get favoriteValue => 'favorite';

  @override
  String removeFromFavorites(String name) {
    return 'Remove $name from favorites';
  }

  @override
  String addToFavorites(String name) {
    return 'Add $name to favorites';
  }

  @override
  String get catAnimals => 'Animals';

  @override
  String get catFruitsTreats => 'Fruits & treats';

  @override
  String get catSports => 'Sports';

  @override
  String get catFantasySpace => 'Fantasy & space';

  @override
  String get catNatureSeasons => 'Nature & seasons';

  @override
  String get catOther => 'Other';

  @override
  String get shapeChubby => 'Chubby';

  @override
  String get shapeSlim => 'Slim';

  @override
  String get themeMoreSettings =>
      'Celebration, font and detailed look settings';

  @override
  String get profileTitle => 'Profile';

  @override
  String get personalSettings => 'Personal settings';

  @override
  String get dailyGoal => 'Daily goal';

  @override
  String get glassSize => 'Glass size';

  @override
  String get themeLabel => 'Theme';

  @override
  String get editSettings => 'Edit settings';

  @override
  String get widgetSoonTitle => 'Home screen widget (coming soon)';

  @override
  String get widgetSoonBody =>
      'Your buddy and today’s water will show on your phone’s home screen. The widget arrives with the phone version.';

  @override
  String widgetPreviewSemantics(
    String size,
    String name,
    String amount,
    int percent,
    String streak,
  ) {
    return 'Home screen widget preview, $size: $name, $amount, $percent percent, $streak';
  }

  @override
  String widgetStreakDay(int n) {
    return 'Day $n';
  }

  @override
  String get widgetStreakNew => 'New streak';

  @override
  String get languageTitle => 'Dil / Language';

  @override
  String get languageSystem => 'System default';

  @override
  String get languageTurkish => 'Türkçe';

  @override
  String get languageEnglish => 'English';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSaveFailed =>
      'Your settings couldn’t be saved on this device. They may be lost if you close the app.';

  @override
  String get bottleShape => 'Bottle shape';

  @override
  String get characterSpeech => 'Character speech bubbles';

  @override
  String get waterSound => 'Water pouring sound';

  @override
  String get animatedCelebrations => 'Animated celebrations';

  @override
  String get animatedCelebrationsSub =>
      'Your buddy moves when you reach the goal';

  @override
  String get containersSub =>
      'Pick them with one tap in the custom amount window.';

  @override
  String get editContainerTooltip => 'Edit cup';

  @override
  String get deleteContainerTooltip => 'Delete cup';

  @override
  String get keepOneContainer => 'You need at least one cup';

  @override
  String get addContainer => 'Add cup';

  @override
  String get enterAName => 'Enter a name';

  @override
  String get containerNameLabel => 'Name';

  @override
  String get nameYourBuddy => 'Give your buddy a name';

  @override
  String themeNameNow(String theme, String name) {
    return 'The $theme theme’s name is now: $name';
  }

  @override
  String get bottleNameLabel => 'Bottle name';

  @override
  String bottleNameHelper(String name) {
    return 'If you leave it empty, the name will be “$name”.';
  }

  @override
  String nameBackToTheme(String name) {
    return 'Name is back to the theme name: $name.';
  }

  @override
  String nameSaved(String name) {
    return 'Nice name! $name is with you now.';
  }

  @override
  String nameTooLong(int max) {
    return 'That name is a bit long. It can have up to $max letters.';
  }

  @override
  String get nameInappropriate =>
      'We can’t use that name. Shall we find another nice one?';

  @override
  String get nameInvalidChars =>
      'A name can only have letters, numbers and spaces.';

  @override
  String get backupTitle => 'Back up and restore';

  @override
  String get backupBody =>
      'Your entries, settings and badges are saved in a single file, so you can restore them any time.';

  @override
  String get backupCreate => 'Create backup file';

  @override
  String get backupRestore => 'Restore from backup';

  @override
  String backupReady(String name) {
    return 'Backup file ready: $name';
  }

  @override
  String get backupFailed =>
      'Couldn’t create the backup file. Please try again.';

  @override
  String get backupExportLater =>
      'Backup files will arrive with the phone version.';

  @override
  String get backupRestoreLater =>
      'Restoring will arrive with the phone version.';

  @override
  String get backupRestored => 'Backup restored.';

  @override
  String get backupConfirmTitle => 'Restore this backup?';

  @override
  String get backupConfirmBody => 'It will replace your current data.';

  @override
  String get backupConfirmOk => 'Restore';

  @override
  String backupSummaryEntries(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '# entries',
      one: '# entry',
    );
    return '$_temp0';
  }

  @override
  String backupSummaryBadges(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '# badges',
      one: '# badge',
    );
    return '$_temp0';
  }

  @override
  String get backupErrNotBackup =>
      'This file doesn’t look like a HydroSen backup. Nothing was changed.';

  @override
  String get backupErrCorrupt =>
      'The backup file is damaged or incomplete. Nothing was changed.';

  @override
  String get backupErrTooBig => 'This file is too big. Nothing was changed.';

  @override
  String get backupErrNewer =>
      'This backup was made with a newer version of HydroSen. Update the app and try again. Nothing was changed.';

  @override
  String get backupErrRestoreFailed =>
      'Couldn’t restore. Your data is just as it was.';

  @override
  String get streakRewards => 'Streak rewards';

  @override
  String get frameCollection => 'Character frames';

  @override
  String get frameRule =>
      'Your latest frame appears on your profile automatically. You keep it even if your streak ends.';

  @override
  String get nextBadge => 'Next badge';

  @override
  String get allBadgesEarned => 'All badges earned!';

  @override
  String get frameUnlocked => 'Unlocked';

  @override
  String get framePreview => 'Preview';

  @override
  String get badgesTitle => 'My badges';

  @override
  String get statCurrentStreak => 'Current streak';

  @override
  String get statBestStreak => 'Longest streak';

  @override
  String get statShields => 'Skip shields';

  @override
  String shieldsSemantics(int n, int max) {
    return 'Skip shields: $n of $max';
  }

  @override
  String get shieldRule =>
      'You earn 1 shield for every 7 goal days, up to 2. If you miss a day, a shield is used automatically.';

  @override
  String shieldNext(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '# more goal days',
      one: '# more goal day',
    );
    return ' $_temp0 until your next shield.';
  }

  @override
  String get streakFresh => 'A new streak is starting! Today is day one.';

  @override
  String badgeDaysLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '# days left',
      one: '# day left',
    );
    return '$_temp0';
  }

  @override
  String badgeLockedSemantics(String title, String sub) {
    return '$title badge, locked, $sub';
  }

  @override
  String badgeEarnedSemantics(String title, String sub) {
    return '$title badge, earned, $sub';
  }

  @override
  String get badgeFirstEntryTitle => 'First entry';

  @override
  String get badgeFirstEntryHint => 'Log your first water';

  @override
  String get badgeFirstGoalTitle => 'First goal';

  @override
  String get badgeFirstGoalHint => 'Reach your goal for a day';

  @override
  String badgeStreakTitle(int d) {
    String _temp0 = intl.Intl.pluralLogic(
      d,
      locale: localeName,
      other: '# days',
      one: '# day',
    );
    return '$_temp0';
  }

  @override
  String badgeStreakHint(int d) {
    String _temp0 = intl.Intl.pluralLogic(
      d,
      locale: localeName,
      other: '# days',
      one: '# day',
    );
    return 'Reach your goal $_temp0 in a row';
  }

  @override
  String get badgeMedallionDays => 'DAYS';

  @override
  String newBadgeMessage(String name) {
    return 'New badge: $name!';
  }

  @override
  String streakLineShields(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '# shields',
      one: '# shield',
    );
    return ' · $_temp0';
  }

  @override
  String streakLineDone(int n, String shields) {
    return 'Day $n and going strong$shields';
  }

  @override
  String streakLineProtected(String shields) {
    return 'Shield used, your streak goes on$shields';
  }

  @override
  String streakLineToday(int n, String shields) {
    return 'Reach your goal today to make it day $n$shields';
  }

  @override
  String streakSemantics(String text) {
    return 'Streak: $text';
  }

  @override
  String get celebrationDefault => 'Hooray! You reached your daily goal!';

  @override
  String celebrationNamed(String name) {
    return 'Hooray! $name reached the goal!';
  }

  @override
  String get celebrationVisorLong => 'HOORAY! YOU DID IT!';

  @override
  String get celebrationVisorShort => 'HOORAY!';

  @override
  String get sfxWoof => 'WOOF WOOF!';

  @override
  String get sfxBaa => 'Baa!';

  @override
  String get sfxChomp => 'CHOMP!';

  @override
  String get sfxGrr => 'GRRR!';

  @override
  String get sfxGoal => 'GOAL!';

  @override
  String get sfxRoar => 'ROAR!';

  @override
  String get sfxVroom => 'VROOM!';

  @override
  String get sfxSlam => 'Slam dunk!';

  @override
  String get sfxMoo => 'Moo!';

  @override
  String thermosSemantics(int total, int goal, int percent) {
    return 'Bottle, $total / $goal ml, $percent percent';
  }

  @override
  String literUnit(String value) {
    return '$value L';
  }

  @override
  String glassFullRemove(int n) {
    return 'Glass $n, full. Tap to remove the last glass';
  }

  @override
  String glassFull(int n) {
    return 'Glass $n, full';
  }

  @override
  String glassEmptyAdd(int n) {
    return 'Glass $n, empty. Tap to add a glass';
  }

  @override
  String get glassAddAboveGoal => 'Add one more glass above your goal';

  @override
  String get themeNameKlasik => 'Classic';

  @override
  String get themeNameCilek => 'Strawberry';

  @override
  String get themeNameKaplan => 'Tiger';

  @override
  String get themeNamePanda => 'Panda';

  @override
  String get themeNameTekboynuz => 'Unicorn';

  @override
  String get themeNameAstronot => 'Astronaut';

  @override
  String get themeNameKamp => 'Camp';

  @override
  String get themeNameOkyanus => 'Ocean';

  @override
  String get themeNameAhtapot => 'Octopus';

  @override
  String get themeNameKaktus => 'Cactus';

  @override
  String get themeNameKardanadam => 'Snowman';

  @override
  String get themeNameAyi => 'Bear';

  @override
  String get themeNameEjderha => 'Dragon';

  @override
  String get themeNameRobot => 'Robot';

  @override
  String get themeNameKorsan => 'Pirate';

  @override
  String get themeNameGece => 'Night';

  @override
  String get themeNameSihirbaz => 'Wizard';

  @override
  String get themeNameMaviejderha => 'Blue Dragon';

  @override
  String get themeNameKedi => 'Cat';

  @override
  String get themeNameKopek => 'Dog';

  @override
  String get themeNameTavsan => 'Bunny';

  @override
  String get themeNamePenguen => 'Penguin';

  @override
  String get themeNameKoala => 'Koala';

  @override
  String get themeNameBaykus => 'Owl';

  @override
  String get themeNameTilki => 'Fox';

  @override
  String get themeNameKurt => 'Wolf';

  @override
  String get themeNameCivciv => 'Chick';

  @override
  String get themeNameDeve => 'Camel';

  @override
  String get themeNameZurafa => 'Giraffe';

  @override
  String get themeNameYesilelma => 'Green Apple';

  @override
  String get themeNameFutbol => 'Soccer';

  @override
  String get themeNameBasketbol => 'Basketball';

  @override
  String get themeNameVoleybol => 'Volleyball';

  @override
  String get themeNameKaraejderha => 'Black Dragon';

  @override
  String get themeNameYarisarabasi => 'Race Car';

  @override
  String get themeNamePofuduk => 'Fluffy Cat';

  @override
  String get themeNameBulut => 'Cloud';

  @override
  String get themeNameFil => 'Elephant';

  @override
  String get themeNameRakun => 'Raccoon';

  @override
  String get themeNameKirpi => 'Hedgehog';

  @override
  String get themeNameSincap => 'Squirrel';

  @override
  String get themeNameAslan => 'Lion';

  @override
  String get themeNameGeyik => 'Deer';

  @override
  String get themeNameInek => 'Cow';

  @override
  String get themeNameKoyun => 'Sheep';

  @override
  String get themeNameMaymun => 'Monkey';

  @override
  String get themeNameBoga => 'Bull';

  @override
  String get themeNameSusamuru => 'Otter';

  @override
  String get themeNameFok => 'Seal';

  @override
  String get themeNameBalina => 'Whale';

  @override
  String get themeNameKarpuz => 'Watermelon';

  @override
  String get themeNameLimon => 'Lemon';

  @override
  String get themeNameAvokado => 'Avocado';

  @override
  String get themeNameDondurma => 'Ice Cream';

  @override
  String get themeNameSonbahar => 'Autumn';

  @override
  String get themeNameKurbaga => 'Frog';

  @override
  String remindKlasik1(String name) {
    return '$name is thirsty! Would you like a sip of water?';
  }

  @override
  String remindKlasik2(String name) {
    return '$name: \"A cool sip feels so good!\"';
  }

  @override
  String remindCilek1(String name) {
    return '$name is thirsty! Want a sweet sip of water?';
  }

  @override
  String remindCilek2(String name) {
    return '$name: \"A sip of water and a big smile!\"';
  }

  @override
  String remindKaplan1(String name) {
    return '$name is thirsty! Grrr, I need a sip of water.';
  }

  @override
  String remindKaplan2(String name) {
    return '$name: \"A little sip keeps me strong!\"';
  }

  @override
  String remindPanda1(String name) {
    return '$name is thirsty! A sip of water before the bamboo?';
  }

  @override
  String remindPanda2(String name) {
    return '$name: \"One sip of water, then a sleepy nap!\"';
  }

  @override
  String remindTekboynuz1(String name) {
    return '$name is thirsty! Want a magical sip of water?';
  }

  @override
  String remindTekboynuz2(String name) {
    return '$name: \"Time for a sparkly sip!\"';
  }

  @override
  String remindAstronot1(String name) {
    return '$name is thirsty! A sip of water for the space trip?';
  }

  @override
  String remindAstronot2(String name) {
    return '$name: \"Water break before we fuel the rocket!\"';
  }

  @override
  String remindKamp1(String name) {
    return '$name is thirsty! A sip of water by the campfire?';
  }

  @override
  String remindKamp2(String name) {
    return '$name: \"A cool sip before the adventure!\"';
  }

  @override
  String remindOkyanus1(String name) {
    return '$name is thirsty! A sip as fresh as the waves?';
  }

  @override
  String remindOkyanus2(String name) {
    return '$name: \"Water is my home, have a sip too!\"';
  }

  @override
  String remindAhtapot1(String name) {
    return '$name is thirsty! All eight of my arms want water!';
  }

  @override
  String remindAhtapot2(String name) {
    return '$name: \"A sip of water, and my arms are wiggling!\"';
  }

  @override
  String remindKaktus1(String name) {
    return '$name is thirsty! The sweetest thing in the desert is a sip of water.';
  }

  @override
  String remindKaktus2(String name) {
    return '$name: \"I have prickles but a soft heart. Want some water?\"';
  }

  @override
  String remindKardanadam1(String name) {
    return '$name is thirsty! Want a cold sip of water?';
  }

  @override
  String remindKardanadam2(String name) {
    return '$name: \"A sip of water before I melt!\"';
  }

  @override
  String remindAyi1(String name) {
    return '$name is thirsty! Hmm, a sip of water sounds good.';
  }

  @override
  String remindAyi2(String name) {
    return '$name: \"A little sip before the winter nap!\"';
  }

  @override
  String remindEjderha1(String name) {
    return '$name is thirsty! A sip of water to cool the fire?';
  }

  @override
  String remindEjderha2(String name) {
    return '$name: \"Let’s take a moment and have a sip of water!\"';
  }

  @override
  String remindMaviejderha1(String name) {
    return '$name is thirsty! Want a cool sip of water?';
  }

  @override
  String remindMaviejderha2(String name) {
    return '$name: \"A sip before flying through the sky!\"';
  }

  @override
  String remindKaraejderha1(String name) {
    return '$name is thirsty! A sip of water for the night flight?';
  }

  @override
  String remindKaraejderha2(String name) {
    return '$name: \"A small sip, a big boost of power!\"';
  }

  @override
  String remindRobot1(String name) {
    return '$name is thirsty! Beep boop, it’s water break time.';
  }

  @override
  String remindRobot2(String name) {
    return '$name: \"A sip of water to recharge my batteries!\"';
  }

  @override
  String remindKorsan1(String name) {
    return '$name is thirsty! Yo-ho, want a sip of water?';
  }

  @override
  String remindKorsan2(String name) {
    return '$name: \"We need fresh water to keep the ship sailing!\"';
  }

  @override
  String remindGece1(String name) {
    return '$name is thirsty! A sip of water under the stars?';
  }

  @override
  String remindGece2(String name) {
    return '$name: \"A quiet sip, a sweet little break.\"';
  }

  @override
  String remindSihirbaz1(String name) {
    return '$name is thirsty! Want a magical sip of water?';
  }

  @override
  String remindSihirbaz2(String name) {
    return '$name: \"Abracadabra! It’s sip-of-water time.\"';
  }

  @override
  String remindKedi1(String name) {
    return '$name is thirsty! Meow, want a sip of water?';
  }

  @override
  String remindKedi2(String name) {
    return '$name: \"Purrr, fresh water would be lovely!\"';
  }

  @override
  String remindPofuduk1(String name) {
    return '$name is thirsty! Meow, want a sip of water?';
  }

  @override
  String remindPofuduk2(String name) {
    return '$name: \"Purr purr, a tiny water break?\"';
  }

  @override
  String remindKopek1(String name) {
    return '$name is thirsty! Woof woof, want a sip of water?';
  }

  @override
  String remindKopek2(String name) {
    return '$name: \"My tail is wagging, it’s water time!\"';
  }

  @override
  String remindTavsan1(String name) {
    return '$name is thirsty! A sip of water before the carrots?';
  }

  @override
  String remindTavsan2(String name) {
    return '$name: \"Hop hop, time for a water break!\"';
  }

  @override
  String remindPenguen1(String name) {
    return '$name is thirsty! Want an ice-cold sip of water?';
  }

  @override
  String remindPenguen2(String name) {
    return '$name: \"I waddled all the way here, now it’s water break time!\"';
  }

  @override
  String remindKoala1(String name) {
    return '$name is thirsty! A sip of water before nap time?';
  }

  @override
  String remindKoala2(String name) {
    return '$name: \"Let’s take a little water break between cuddles.\"';
  }

  @override
  String remindBaykus1(String name) {
    return '$name is thirsty! Hoo hoo, want a sip of water?';
  }

  @override
  String remindBaykus2(String name) {
    return '$name: \"The wise owl says: have a sip of water.\"';
  }

  @override
  String remindDeve1(String name) {
    return '$name is thirsty! A water break on the desert road?';
  }

  @override
  String remindDeve2(String name) {
    return '$name: \"Let’s go nice and slow, but not forget to drink.\"';
  }

  @override
  String remindZurafa1(String name) {
    return '$name is thirsty! My neck is long, but let’s not keep the water too far away.';
  }

  @override
  String remindZurafa2(String name) {
    return '$name: \"From up here, it looks like sip-of-water time!\"';
  }

  @override
  String remindTilki1(String name) {
    return '$name is thirsty! The clever fox wants a sip of water.';
  }

  @override
  String remindTilki2(String name) {
    return '$name: \"A little sip, a big refresh!\"';
  }

  @override
  String remindKurt1(String name) {
    return '$name is thirsty! Awooo, want a sip of water?';
  }

  @override
  String remindKurt2(String name) {
    return '$name: \"A water break with the whole pack!\"';
  }

  @override
  String remindCivciv1(String name) {
    return '$name is thirsty! Cheep cheep, want a sip of water?';
  }

  @override
  String remindCivciv2(String name) {
    return '$name: \"Can I take a sip of water with my tiny beak?\"';
  }

  @override
  String remindYesilelma1(String name) {
    return '$name is thirsty! A crunchy, fresh water break?';
  }

  @override
  String remindYesilelma2(String name) {
    return '$name: \"A sip of water and a smile!\"';
  }

  @override
  String remindFutbol1(String name) {
    return '$name is thirsty! A sip of water during the game?';
  }

  @override
  String remindFutbol2(String name) {
    return '$name: \"Half-time! Have a sip of water.\"';
  }

  @override
  String remindBasketbol1(String name) {
    return '$name is thirsty! A sip of water before the slam dunk?';
  }

  @override
  String remindBasketbol2(String name) {
    return '$name: \"Time out! Water break time!\"';
  }

  @override
  String remindVoleybol1(String name) {
    return '$name is thirsty! A sip of water before the serve?';
  }

  @override
  String remindVoleybol2(String name) {
    return '$name: \"A little break, then we play again!\"';
  }

  @override
  String remindYarisarabasi1(String name) {
    return '$name is thirsty! Pit stop time: a sip of water?';
  }

  @override
  String remindYarisarabasi2(String name) {
    return '$name: \"Vroom vroom! A sip of water instead of fuel.\"';
  }

  @override
  String remindBulut1(String name) {
    return '$name is thirsty! A sip of water before the rain?';
  }

  @override
  String remindBulut2(String name) {
    return '$name: \"A light sip, a fluffy little break.\"';
  }

  @override
  String remindFil1(String name) {
    return '$name is thirsty! My trunk wants water!';
  }

  @override
  String remindFil2(String name) {
    return '$name: \"A sip with my trunk, a fresh little break!\"';
  }

  @override
  String remindRakun1(String name) {
    return '$name is thirsty! The masked raccoon wants a sip of water.';
  }

  @override
  String remindRakun2(String name) {
    return '$name: \"Shall I take a sip of water with my tiny hands?\"';
  }

  @override
  String remindKirpi1(String name) {
    return '$name is thirsty! My prickles went soft. Want some water?';
  }

  @override
  String remindKirpi2(String name) {
    return '$name: \"A little sip, a huge happiness!\"';
  }

  @override
  String remindSincap1(String name) {
    return '$name is thirsty! A sip of water before the nuts?';
  }

  @override
  String remindSincap2(String name) {
    return '$name: \"A little water break before I climb the tree!\"';
  }

  @override
  String remindAslan1(String name) {
    return '$name is thirsty! A sip of water before the roar?';
  }

  @override
  String remindAslan2(String name) {
    return '$name: \"The brave lion wants a cool sip!\"';
  }

  @override
  String remindGeyik1(String name) {
    return '$name is thirsty! A cool sip of water in the forest?';
  }

  @override
  String remindGeyik2(String name) {
    return '$name: \"Let’s take a little break by the stream.\"';
  }

  @override
  String remindInek1(String name) {
    return '$name is thirsty! Moo, want a sip of water?';
  }

  @override
  String remindInek2(String name) {
    return '$name: \"I walked through the meadow, now it’s water time!\"';
  }

  @override
  String remindKoyun1(String name) {
    return '$name is thirsty! Baa, want a sip of water?';
  }

  @override
  String remindKoyun2(String name) {
    return '$name: \"A fluffy break, a sip of water!\"';
  }

  @override
  String remindMaymun1(String name) {
    return '$name is thirsty! Ooh ooh, want a sip of water?';
  }

  @override
  String remindMaymun2(String name) {
    return '$name: \"A little water break before the banana!\"';
  }

  @override
  String remindBoga1(String name) {
    return '$name is thirsty! A sip of water to stay strong?';
  }

  @override
  String remindBoga2(String name) {
    return '$name: \"A little sip, a big burst of energy!\"';
  }

  @override
  String remindSusamuru1(String name) {
    return '$name is thirsty! We’re swimming, so shall we have a sip too?';
  }

  @override
  String remindSusamuru2(String name) {
    return '$name: \"Water is my best friend, have some too!\"';
  }

  @override
  String remindFok1(String name) {
    return '$name is thirsty! A sip of water on the ice?';
  }

  @override
  String remindFok2(String name) {
    return '$name: \"A little break, a fresh sip!\"';
  }

  @override
  String remindBalina1(String name) {
    return '$name is thirsty! A tiny sip in the big sea?';
  }

  @override
  String remindBalina2(String name) {
    return '$name: \"Whooosh! It’s sip-of-water time.\"';
  }

  @override
  String remindKarpuz1(String name) {
    return '$name is thirsty! Want a cool, juicy sip?';
  }

  @override
  String remindKarpuz2(String name) {
    return '$name: \"A water break with a taste of summer!\"';
  }

  @override
  String remindLimon1(String name) {
    return '$name is thirsty! Want a fresh sip of water?';
  }

  @override
  String remindLimon2(String name) {
    return '$name: \"A sip of water and a big smile!\"';
  }

  @override
  String remindAvokado1(String name) {
    return '$name is thirsty! Want a sip of water?';
  }

  @override
  String remindAvokado2(String name) {
    return '$name: \"A creamy break, a cool sip!\"';
  }

  @override
  String remindDondurma1(String name) {
    return '$name is thirsty! A sip of water before I melt?';
  }

  @override
  String remindDondurma2(String name) {
    return '$name: \"Water is so good after ice cream!\"';
  }

  @override
  String remindSonbahar1(String name) {
    return '$name is thirsty! A sip of water among the leaves?';
  }

  @override
  String remindSonbahar2(String name) {
    return '$name: \"A warm day, a cool sip!\"';
  }

  @override
  String remindKurbaga1(String name) {
    return '$name is thirsty! Ribbit, want a sip of water?';
  }

  @override
  String remindKurbaga2(String name) {
    return '$name: \"A little water break before I jump!\"';
  }

  @override
  String remindFallback1(String name) {
    return '$name is thirsty! Want a sip of water?';
  }

  @override
  String remindFallback2(String name) {
    return '$name wants a little water break.';
  }

  @override
  String remindFallback3(String name) {
    return 'Water time! $name wants to drink with you.';
  }

  @override
  String remindRetry1(String name) {
    return 'No rush! $name will wait for a sip whenever you’re ready.';
  }

  @override
  String remindRetry2(String name) {
    return '$name is still a little thirsty. A tiny sip is enough!';
  }

  @override
  String remindRetry3(String name) {
    return 'When you have a moment, a sip for $name, okay?';
  }

  @override
  String get undo => 'Undo';

  @override
  String get entryDeletedToast => 'Entry deleted';

  @override
  String get glassRemovedToast => 'Removed a glass';

  @override
  String get reminderOffCard => 'No reminders coming for now';

  @override
  String get startupErrorTitle => 'HydroSen could not start';

  @override
  String get startupErrorBody =>
      'Something went wrong while starting. Close the app completely and reopen it; if it persists, tap Try again.';

  @override
  String get startupErrorRetry => 'Try again';

  @override
  String get privacyTitle => 'Privacy Policy';

  @override
  String get privacySubtitle => 'Offline tracking, optional weather';

  @override
  String get privacyBody =>
      'Hydration tracking works offline. Live weather is optional. No GPS is used. If you select a city and enable weather, Open-Meteo receives the city centre coordinates and sees your IP address. Drink logs are never sent. You can disable weather in Profile → Weather.\n\nPublished URL:\nhttps://rectus21.github.io/hydrosen/privacy.html';

  @override
  String get privacyCopyUrl => 'Copy link';

  @override
  String get privacyUrlCopied => 'Privacy policy link copied.';
}
