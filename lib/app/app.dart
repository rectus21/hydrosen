import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../data/settings_repository.dart';
import '../data/streak_repository.dart';
import '../domain/app_language.dart';
import '../l10n/l10n.dart';
import '../data/water_repository.dart';
import '../features/backup/backup_io_base.dart';
import '../services/reminder_scheduler.dart';
import '../services/widget_bridge.dart';
import '../features/home/home_screen.dart';
import '../features/thermos/thermos_theme.dart';
import '../features/settings/settings_controller.dart';
import 'app_look.dart';
import 'welcome.dart';
import '../domain/weather.dart';

class HydroSenApp extends StatefulWidget {
  const HydroSenApp({
    super.key,
    this.repository,
    this.showWelcome = false,
    this.weatherDemo,
    this.prepareTheme,
    this.settingsRepository,
    this.streakRepository,
    this.widgetBridge,
    this.backupIo,
    this.reminderScheduler,
  });

  /// Verilmezse cihazda kalıcı depolama kullanılır; testler sahte bir depo verir.
  final bool showWelcome;
  final SkyWeather? weatherDemo;
  final WaterRepository? repository;
  final Future<void> Function(String id)? prepareTheme;
  final SettingsRepository? settingsRepository;

  /// Verilmezse: depo de varsayılansa cihazda, değilse (test) bellekte tutulur.
  final StreakRepository? streakRepository;

  /// Ana ekran widget köprüsü; verilmezse boş (şimdilik hiçbir şey yapmaz).
  final WidgetBridge? widgetBridge;

  /// Yedek dosya kanalı (testler için); verilmezse platformunki.
  final BackupFileIO? backupIo;

  /// Telefon bildirimi servisi; verilmezse boş (web ve testler).
  final ReminderScheduler? reminderScheduler;

  @override
  State<HydroSenApp> createState() => _HydroSenAppState();
}

class _HydroSenAppState extends State<HydroSenApp> {
  late bool _welcome = widget.showWelcome;
  late final SettingsController _settings;
  late final WaterRepository _repository;
  late final StreakRepository _streakRepository;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? SharedPrefsWaterRepository();
    _streakRepository =
        widget.streakRepository ??
        widget.streakRepository ??
        (widget.repository == null
            ? SharedPrefsStreakRepository()
            : InMemoryStreakRepository());
    _settings = SettingsController(
      prepareTheme: widget.prepareTheme,
      repository: widget.settingsRepository ?? SharedPrefsSettingsRepository(),
    );
    _settings.load().then((_) {
      final requested = Uri.base.queryParameters['tema'];
      if (mounted &&
          const {
            'kurt',
            'boga',
            'bulut',
            'kaplan',
            'panda',
            'baykus',
            'tilki',
            'civciv',
            'deve',
            'zurafa',
            'tavsan',
            'penguen',
            'ejderha',
            'sincap',
            'aslan',
            'ayi',
            'kirpi',
            'astronot',
            'kardanadam',
            'kopek',
            'klasik',
            'cilek',
            'tekboynuz',
            'kamp',
            'susamuru',
            'fok',
            'balina',
            'okyanus',
            'ahtapot',
            'kaktus',
            'koala',
            'fil',
            'rakun',
            'geyik',
            'inek',
            'koyun',
            'maymun',
            'robot',
            'korsan',
            'gece',
            'sihirbaz',
            'maviejderha',
            'karpuz',
            'limon',
            'avokado',
            'dondurma',
            'yesilelma',
            'futbol',
            'basketbol',
            'voleybol',
            'kedi',
            'pofuduk',
            'karaejderha',
            'yarisarabasi',
          }.contains(requested)) {
        _settings.setTheme(ThermosTheme.byId(requested!));
      }
    });
  }

  @override
  void dispose() {
    _settings.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Tema seçilince yalnız termos değil tüm uygulama (renkler, arka plan,
    // yazı tipleri) değişir.
    return ListenableBuilder(
      listenable: _settings,
      builder: (context, home) => MaterialApp(
        onGenerateTitle: (context) => context.l10n.appTitle,
        debugShowCheckedModeBanner: false,
        theme: AppLook.of(_settings.theme).themeData,
        // Dil: seçim sistemse cihaz dilinden (tr -> Türkçe, diğerleri
        // İngilizce); anında uygulanır.
        locale: _settings.language.locale,
        supportedLocales: AppLanguage.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        localeListResolutionCallback: (locales, supported) =>
            resolveAppLocale(locales),
        builder: (context, child) {
          // Bağlamsız boyama kodu (kutlama yazıları) için etkin dil.
          ActiveL10n.current = context.l10n;
          return child ?? const SizedBox.shrink();
        },
        home: !_welcome
            ? home
            : !_settings.loaded
            ? const Scaffold(body: Center(child: CircularProgressIndicator()))
            : Welcome(
                settings: _settings,
                onDone: () => setState(() => _welcome = false),
              ),
      ),
      child: HomeScreen(
        weatherDemo: widget.weatherDemo,
        repository: _repository,
        streakRepository: _streakRepository,
        settings: _settings,
        widgetBridge: widget.widgetBridge,
        backupIo: widget.backupIo,
        reminderScheduler: widget.reminderScheduler,
      ),
    );
  }
}
