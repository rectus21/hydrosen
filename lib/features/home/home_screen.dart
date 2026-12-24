import 'occasion_scene.dart';
import '../../domain/accessory.dart';

import 'dart:async';

import 'daily_missions.dart';
import 'daily_overview.dart';
import 'character_speech.dart';
import '../../services/weather_controller.dart';
import '../../domain/weather.dart';
import '../../app/hydro_sheet.dart';
import '../thermos/celebrations/scene_motifs.dart';
import '../thermos/celebrations/panda_moment.dart';
import '../../app/scene_light.dart';

import 'package:flutter/material.dart';

import '../../app/brand_motion.dart';

import 'package:flutter/services.dart' show HapticFeedback;

import '../../services/pour_sound.dart';

import '../../app/app_look.dart';
import '../../app/hydro_toast.dart';
import '../../app/rolling_number.dart';
import '../../data/streak_repository.dart';
import '../../data/water_repository.dart';
import '../../domain/app_settings.dart';
import '../../domain/drink_type.dart';
import '../../domain/saved_container.dart';
import '../../l10n/l10n.dart';
import '../badges/badge_popup.dart';
import '../badges/streak_line.dart';

import 'dart:math' as math;

import '../settings/settings_controller.dart';
import '../settings/settings_screen.dart';
import '../thermos/celebration_overlay.dart';
import '../thermos/device_tilt.dart';
import '../thermos/illustrated_artwork.dart';
import '../thermos/thermos_painter.dart' show designRect;
import '../thermos/thermos_theme.dart';
import '../thermos/thermos_view.dart';
import 'drink_widgets.dart';
import 'home_sections.dart';
import 'quick_glass_buttons.dart';
import '../../domain/reminder_messages.dart';
import '../reminder/reminder_banner.dart';
import '../reminder/reminder_notifier.dart';
import '../reminder/web_notifier.dart';
import 'reminder_controller.dart';
import 'resin_button.dart';
import 'water_controller.dart';
import '../../services/reminder_scheduler.dart';
import '../../services/widget_bridge.dart';
import '../../services/native_widget_bridge.dart';

import '../backup/backup_io_base.dart';
import '../backup/backup_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.repository,
    required this.settings,
    this.streakRepository,
    this.weatherDemo,
    this.widgetBridge,
    this.backupIo,
    this.reminderScheduler,
  });

  final WaterRepository repository;
  final SkyWeather? weatherDemo;
  final StreakRepository? streakRepository;
  final SettingsController settings;

  /// Ana ekran widget köprüsü (varsayılan: boş).
  final WidgetBridge? widgetBridge;
  final BackupFileIO? backupIo;

  /// Telefon bildirimi servisi (varsayılan: boş; yalnız uygulamanın kendisi
  /// Android/iOS'ta gerçeğini verir).
  final ReminderScheduler? reminderScheduler;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  final _pourSound = PourSound();
  late final _weather = WeatherController(
    remember: widget.repository is SharedPrefsWaterRepository,
    demo: widget.weatherDemo,
  );

  late final WaterController _controller;
  late final ReminderController _reminder;
  late final ReminderNotifier _webNotifier = createWebNotifier();
  late final ReminderDelivery _delivery;
  late final ReminderScheduler _scheduler =
      widget.reminderScheduler ?? ReminderScheduler.none();
  late final WidgetSnapshotPublisher _widgetPublisher;
  NativeWidgetBridge? _nativeWidget;
  void _connectWidget() {
    if (!_controller.loaded || !widget.settings.loaded) return;
    _controller.removeListener(_connectWidget);
    widget.settings.removeListener(_connectWidget);
    _nativeWidget?.attach(() async {
      if (!mounted) return;
      setState(() => _selectedTab = 0);
      await _controller.add(widget.settings.glassMl);
    });
  }

  late final BackupService _backup;
  final _scroll = ScrollController();
  final _speech = SpeechMemory();
  final _intro = ValueNotifier<double?>(null);
  final _thermosKey = GlobalKey();
  int _selectedTab = 0;
  Timer? _midnight;
  void _scheduleMidnight() {
    _midnight?.cancel();
    final now = _controller.now;
    _midnight = Timer(
      DateTime(now.year, now.month, now.day + 1).difference(now),
      () {
        if (!mounted) return;
        _controller.refresh();
        _scheduleMidnight();
        // Yeni gün: açıkken bugünün bildirimleri kurulu kalmasın.
        _syncNotifications();
      },
    );
  }

  @override
  void initState() {
    super.initState();
    final state = WidgetsBinding.instance.lifecycleState;
    _weather.setActive(state == null || state == AppLifecycleState.resumed);
    unawaited(_weather.load());
    _controller = WaterController(
      repository: widget.repository,
      goalMl: widget.settings.goalMl,
      streakRepository: widget.streakRepository,
    )..load();
    _scheduleMidnight();
    WidgetsBinding.instance.addObserver(this);
    _delivery = ReminderDelivery([
      InAppReminderNotifier(_showBanner),
      _webNotifier,
    ]);
    _reminder = ReminderController(
      onDue: _showReminder,
      contextProvider: _reminderContext,
      historyProvider: () => _controller.reminderHistory,
    );
    _reminder.load().then((_) => _onForeground());
    if (_scheduler.supported) {
      // Telefon: değişiklikler arka plana geçerken sisteme yansır.
      _reminder.addListener(_syncNotifications);
      _controller.addListener(_syncNotifications);
      widget.settings.addListener(_syncNotifications);
    }
    widget.settings.addListener(_syncGoal);
    if (widget.widgetBridge case final NativeWidgetBridge native) {
      _nativeWidget = native;
      _controller.addListener(_connectWidget);
      widget.settings.addListener(_connectWidget);
      _connectWidget();
    }
    _widgetPublisher = WidgetSnapshotPublisher(
      localized: _nativeWidget != null,
      water: _controller,
      settings: widget.settings,
      bridge: widget.widgetBridge ?? const NoopWidgetBridge(),
    );
    _backup = BackupService(
      water: _controller,
      settings: widget.settings,
      reminder: _reminder,
    );
  }

  /// Hatırlatıcının bilmesi gereken bugünkü durum: son kayıt ve hedef.
  ReminderContext _reminderContext() {
    final today = _controller.todayEntries;
    return ReminderContext(
      lastDrink: today.isEmpty ? null : today.first.time,
      goalReached:
          _controller.goalMl > 0 && _controller.totalMl >= _controller.goalMl,
    );
  }

  void _showReminder() {
    if (!mounted) return;
    final theme = widget.settings.theme;
    final kind = _reminder.lastKind;
    final l = context.l10n;
    _delivery.deliver(
      ReminderMessage(
        title: l.notificationTitle,
        body: ReminderMessages.atTime(
          at: _reminder.now,
          themeId: theme.id,
          name: widget.settings.bottleNameL(l),
          kind: kind,
          index: _reminder.sentToday - 1,
          l10n: l,
        ),
        themeId: theme.id,
        kind: kind,
      ),
    );
  }

  void _showBanner(ReminderMessage message) {
    if (!mounted) return;
    showReminderBanner(context, message, widget.settings.theme);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _weather.setActive(state == AppLifecycleState.resumed);
    // Gece yarısı geçmiş olabilir: seriyi yeni güne getir.
    if (state == AppLifecycleState.resumed) {
      _controller.refresh();
      _scheduleMidnight();
      _nativeWidget?.checkPending();
      _onForeground();
    } else if (state != AppLifecycleState.inactive) {
      _syncNotifications();
    }
  }

  /// Cihaz dili değişince (dil "sistem" ise) bildirim metinleri yenilenir.
  @override
  void didChangeLocales(List<Locale>? locales) {
    _widgetPublisher.refresh();
    _syncNotifications();
  }

  bool get _inForeground {
    final s = WidgetsBinding.instance.lifecycleState;
    return s == null || s == AppLifecycleState.resumed;
  }

  /// Uygulama öne gelince: arka planda sistemin gösterdiği hatırlatmaları say,
  /// bugünün bekleyen sistem bildirimlerini sil (uygulama açıkken banner
  /// gösterir).
  Future<void> _onForeground() async {
    if (!_scheduler.supported || !mounted) return;
    _reminder.paused = false;
    final permission = await _scheduler.permission();
    if (!mounted) return;
    // Beklerken uygulama yine arka plana geçmiş olabilir.
    if (permission == ReminderPermission.granted && _inForeground) {
      _reminder.catchUp();
    }
    _syncNotifications();
  }

  /// Güncel durumdan sistem bildirimlerini yeniden kurar (her su kaydında,
  /// ayar değişiminde, öne gelirken ve arka plana geçerken). Uygulama açıkken
  /// yalnız sonraki günler kurulur; kapatılsa da hatırlatma kalır.
  void _syncNotifications() {
    if (!_scheduler.supported || !mounted || !_reminder.loaded) return;
    final foreground = _inForeground;
    if (!foreground) _reminder.paused = true;
    final ctx = _reminderContext();
    final theme = widget.settings.theme;
    final l = context.l10n;
    _scheduler.sync(
      futureDaysOnly: foreground,
      enabled: _reminder.enabled,
      title: l.notificationTitle,
      channelName: l.notificationChannelName,
      channelDescription: l.notificationChannelDescription,
      planner: _reminder.planner,
      now: _reminder.now,
      lastDrink: ctx.lastDrink,
      goalReached: ctx.goalReached,
      state: _reminder.dayState,
      bodyFor: (item) => ReminderMessages.atTime(
        at: item.at,
        themeId: theme.id,
        name: widget.settings.bottleNameL(l),
        kind: item.kind,
        index: item.index,
        l10n: l,
      ),
    );
  }

  void _syncGoal() => _controller.goalMl = widget.settings.goalMl;

  void _openSettings() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SettingsScreen(controller: widget.settings),
      ),
    );
  }

  @override
  void dispose() {
    HydroToast.dismiss();
    WidgetsBinding.instance.removeObserver(this);
    widget.settings.removeListener(_syncGoal);
    if (_scheduler.supported) {
      _reminder.removeListener(_syncNotifications);
      _controller.removeListener(_syncNotifications);
      widget.settings.removeListener(_syncNotifications);
    }
    _weather.dispose();
    _pourSound.dispose();
    _midnight?.cancel();
    _intro.dispose();
    _controller.removeListener(_connectWidget);
    widget.settings.removeListener(_connectWidget);
    _nativeWidget?.detach();
    _widgetPublisher.dispose();
    _controller.dispose();
    _reminder.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _addCustom() async {
    final value = await showDialog<CustomAmountResult>(
      context: context,
      builder: (context) =>
          CustomAmountDialog(containers: widget.settings.containers),
    );
    if (!mounted || value == null) return;
    // Önce günlük ekranı kurulsun. Böylece termos artışı ve hedefe
    // geçişi görür; kutlama profil sekmesinde kaybolmaz.
    setState(() => _selectedTab = 0);
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    HapticFeedback.lightImpact();
    await _recordDrink(value.amountMl, drink: value.drink);
  }

  void _addGlasses(int n) {
    unawaited(_recordDrink(widget.settings.glassMl * n));
  }

  Future<void> _recordDrink(int amount, {DrinkType drink = DrinkType.water}) {
    // add updates the daily tally and goal counter before its first await.
    // Keep playback in the originating tap so browsers allow the sound.
    final before = _controller.celebrations;
    final save = _controller.add(amount, drink: drink);
    unawaited(_pourSound.play(
      drink.countedMl(amount),
      enabled: widget.settings.waterSound,
      goalTheme: _controller.celebrations > before ? widget.settings.theme.id : null,
    ));
    return save;
  }

  /// Kaldırılan şeyi geri koyan "Geri al" balonunun süresi.
  static const _undoDuration = Duration(seconds: 4);

  void _showUndo(String message, Future<void> Function() restore) {
    HydroToast.show(
      context,
      key: const ValueKey('undo-toast'),
      message: message,
      icon: Icons.undo_rounded,
      duration: _undoDuration,
      actionLabel: context.l10n.undo,
      onAction: () => restore(),
    );
  }

  Future<void> _removeGlass() async {
    final result = await _controller.removeAmountTracked(
      widget.settings.glassMl,
    );
    if (result.removed == 0 || !mounted) return;
    _showUndo(
      context.l10n.glassRemovedToast,
      () => _controller.restoreEntries(result.originals),
    );
  }

  Future<void> _deleteEntry(int id) async {
    final removed = await _controller.removeTracked(id);
    if (removed == null || !mounted) return;
    _showUndo(
      context.l10n.entryDeletedToast,
      () => _controller.restoreEntries([removed]),
    );
  }

  Color _barForeground(BuildContext context) {
    if (SceneLight.isNight(context)) return Colors.white;
    final luma = IllustratedArtwork.topLuma[widget.settings.theme.id];
    final dark = luma == null
        ? Theme.of(context).extension<ClayColors>()?.look.isDark ?? false
        : luma < 0.45;
    return dark ? Colors.white : const Color(0xFF102B40);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _weather,
      builder: (context, child) => ThemeBackdrop(
        weather: _selectedTab == 0 ? _weather.sky : null,
        thermosKey: _thermosKey,
        scroll: _scroll,
        child: child!,
      ),
      child: Stack(
        children: [
          if (_selectedTab == 0)
            Positioned.fill(
              child: ListenableBuilder(
                listenable: Listenable.merge([
                  widget.settings,
                  _controller,
                  _intro,
                ]),
                builder: (context, _) {
                  final event = widget.settings.settings.occasions.on(
                    _controller.now,
                  );
                  if (event == null || _intro.value != null) {
                    return const SizedBox.shrink();
                  }
                  return OccasionScene(event);
                },
              ),
            ),
          Positioned.fill(
            child: IgnorePointer(
              child: ValueListenableBuilder<double?>(
                valueListenable: _intro,
                builder: (context, t, _) {
                  if (t == null || _selectedTab != 0) {
                    return const SizedBox.shrink();
                  }
                  final still =
                      MediaQuery.disableAnimationsOf(context) &&
                      !widget.settings.animatedCelebrations;
                  final theme = widget.settings.theme;
                  if (theme.id != 'panda') {
                    return sceneLightWash(
                      theme,
                      still ? .5 : t,
                      SceneLight.isNight(context),
                    );
                  }
                  return PandaMoment.light(
                    still ? .5 : t,
                    night: SceneLight.isNight(context),
                  );
                },
              ),
            ),
          ),
          Scaffold(
            backgroundColor: Colors.transparent,
            appBar: _selectedTab == 0
                ? null
                : AppBar(
                    flexibleSpace: ListenableBuilder(
                      listenable: widget.settings,
                      builder: (context, _) {
                        final luma = IllustratedArtwork
                            .topLuma[widget.settings.theme.id];
                        if (luma == null) return const SizedBox.shrink();
                        // Başlığın arkasına zıt renkli yumuşak perde: orta tonlu
                        // sahnelerde de okunur kalır.
                        final scrim = SceneLight.isNight(context) || luma < 0.45
                            ? 0xFF000000
                            : 0xFFFFFFFF;
                        return DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Color(scrim).withValues(alpha: 0.5),
                                Color(scrim).withValues(alpha: 0),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    title: ListenableBuilder(
                      listenable: widget.settings,
                      builder: (context, _) {
                        final fg = _barForeground(context);
                        return DecoratedBox(
                          decoration: _glass(fg, 24),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(11, 6, 15, 6),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.water_drop_rounded,
                                  size: 21,
                                  color: fg == Colors.white
                                      ? Theme.of(context).colorScheme.primary
                                      : const Color(0xFF0678AD),
                                ),
                                const SizedBox(width: 5),
                                Flexible(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      'HydroSen',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleLarge
                                          ?.copyWith(
                                            fontSize: 20,
                                            height: 1.22,
                                            letterSpacing: -0.65,
                                            fontWeight: FontWeight.w900,
                                            color: fg,
                                          ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    actions: [
                      ListenableBuilder(
                        listenable: widget.settings,
                        builder: (context, _) {
                          final fg = _barForeground(context);
                          return Padding(
                            padding: const EdgeInsets.only(right: 10),
                            child: IconButton(
                              tooltip: context.l10n.tooltipSettings,
                              icon: DecoratedBox(
                                decoration: _glass(fg, 24),
                                child: Padding(
                                  padding: const EdgeInsets.all(8),
                                  child: Icon(
                                    Icons.settings_outlined,
                                    color: fg,
                                    size: 21,
                                  ),
                                ),
                              ),
                              onPressed: _openSettings,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
            body: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: SafeArea(
                    child: PageArrival(
                      page: _selectedTab,
                      child: ListenableBuilder(
                        listenable: Listenable.merge([
                          _controller,
                          widget.settings,
                          _reminder,
                        ]),
                        builder: (context, _) =>
                            !_controller.loaded || !widget.settings.loaded
                            ? const Center(child: CircularProgressIndicator())
                            : _selectedTab == 1
                            ? RecordsSection(
                                controller: _controller,
                                containers: widget.settings.containers,
                                onDelete: _deleteEntry,
                              )
                            : _selectedTab == 2
                            ? ReminderSection(
                                theme: widget.settings.theme,
                                name: widget.settings.bottleNameL(context.l10n),
                                controller: _reminder,
                                webNotifier: _webNotifier,
                                scheduler: _scheduler,
                              )
                            : _selectedTab == 3
                            ? ThemeSection(
                                settings: widget.settings,
                                onOpenSettings: _openSettings,
                              )
                            : _selectedTab == 4
                            ? ProfileSection(
                                weather: _weather,
                                onCustom: _addCustom,
                                onThemes: () =>
                                    setState(() => _selectedTab = 3),
                                settings: widget.settings,
                                controller: _controller,
                                onOpenSettings: _openSettings,
                                backup: _backup,
                                backupIo: widget.backupIo,
                              )
                            : Center(
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 560,
                                  ),
                                  child: LayoutBuilder(
                                    builder: (context, viewport) => ListView(
                                      clipBehavior: Clip.none,
                                      controller: _scroll,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                      ),
                                      children: [
                                        if (_controller.saveFailed)
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              bottom: 12,
                                            ),
                                            child: Column(
                                              children: [
                                                Text(
                                                  context
                                                      .l10n
                                                      .recordsSaveFailed,
                                                  textAlign: TextAlign.center,
                                                  style: TextStyle(
                                                    color:
                                                        (Theme.of(context)
                                                                    .extension<
                                                                      ClayColors
                                                                    >()
                                                                    ?.look
                                                                    .scheme ??
                                                                Theme.of(
                                                                  context,
                                                                ).colorScheme)
                                                            .error,
                                                  ),
                                                ),
                                                if (_controller.canRetrySave)
                                                  TextButton.icon(
                                                    key: const ValueKey(
                                                      'retry-water-save',
                                                    ),
                                                    icon: const Icon(
                                                      Icons.refresh_rounded,
                                                    ),
                                                    onPressed:
                                                        _controller.retrySave,
                                                    label: Text(
                                                      context
                                                          .l10n
                                                          .startupErrorRetry,
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ),
                                        _ThermosSection(
                                          accessory: widget.settings.settings
                                              .accessoryFor(
                                                widget.settings.theme.id,
                                                _controller.earnedBadges,
                                              ),
                                          intro: _intro,
                                          availableHeight: viewport.maxHeight,
                                          thermosKey: _thermosKey,
                                          controller: _controller,
                                          shape: widget.settings.shape,
                                          theme: widget.settings.theme,
                                          animatedCelebrations: widget
                                              .settings
                                              .animatedCelebrations,
                                          celebrationText:
                                              ReminderMessages.celebration(
                                                widget
                                                    .settings
                                                    .customBottleName,
                                                l10n: context.l10n,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                      ),
                    ),
                  ),
                ),
                if (_selectedTab == 0)
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(9, 6, 9, 0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            ListenableBuilder(
                              listenable: Listenable.merge([
                                _controller,
                                widget.settings,
                              ]),
                              builder: (context, _) => _DailyAmount(
                                glassMl: widget.settings.glassMl,
                                controller: _controller,
                                ink: _barForeground(context),
                              ),
                            ),
                            Expanded(
                              child: ListenableBuilder(
                                listenable: Listenable.merge([
                                  _controller,
                                  widget.settings,
                                  _weather,
                                ]),
                                builder: (context, _) {
                                  if (!_controller.loaded ||
                                      !widget.settings.loaded ||
                                      !widget.settings.characterSpeech) {
                                    return const SizedBox.shrink();
                                  }
                                  return CharacterSpeech(
                                    memory: _speech,
                                    theme: widget.settings.theme,
                                    total: _controller.totalMl,
                                    goal: _controller.goalMl,
                                    glass: widget.settings.glassMl,
                                    last: _controller
                                        .todayEntries
                                        .firstOrNull
                                        ?.time,
                                    blocked:
                                        _controller.pendingBadges.isNotEmpty ||
                                        (_weather.loading &&
                                            _speech.shown == null),
                                    intro: _intro,
                                    weather: _weather.sky,
                                    temperature: _weather.temperatureC,
                                  );
                                },
                              ),
                            ),
                            MissionButton(
                              water: _controller,
                              settings: widget.settings,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            bottomNavigationBar: ListenableBuilder(
              listenable: Listenable.merge([_controller, widget.settings]),
              builder: (context, _) => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_selectedTab == 0 &&
                      _controller.loaded &&
                      widget.settings.loaded)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 4, 12, 2),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 560),
                          child: QuickGlassButtons(
                            key: const ValueKey('daily-control-card'),
                            foreground: SceneLight.isNight(context)
                                ? Colors.white
                                : const Color(0xff103944),
                            glassMl: widget.settings.glassMl,
                            onAdd: _addGlasses,
                            onRemove: _controller.totalMl > 0
                                ? _removeGlass
                                : null,
                          ),
                        ),
                      ),
                    ),
                  _BottomTabs(
                    themeId: widget.settings.theme.id,
                    selected: _selectedTab,
                    onSelected: (index) {
                      if (index != 0) _intro.value = null;
                      setState(() => _selectedTab = index);
                    },
                  ),
                ],
              ),
            ),
          ),
          // Kutlama her sekmenin ve alt çubuğun üstünde, dokunuşu engellemeden.
          Positioned.fill(
            child: BadgePopupHost(controller: _controller, intro: _intro),
          ),
        ],
      ),
    );
  }
}

/// Hafif bir kenar ışığıyla kapak ve manzaranın tonunu koruyan cam yüzey.
BoxDecoration _glass(Color foreground, double radius) {
  final dark = foreground == Colors.white;
  return BoxDecoration(
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: Colors.white.withValues(alpha: dark ? .25 : .8)),
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: dark
          ? const [Color(0xDF183049), Color(0xBC0C192D)]
          : const [Color(0xEDFFFFFF), Color(0xC6EFF9FF)],
    ),
    boxShadow: const [
      BoxShadow(color: Color(0x21102643), blurRadius: 18, offset: Offset(0, 5)),
    ],
  );
}

class _DailyAmount extends StatelessWidget {
  const _DailyAmount({
    required this.controller,
    required this.ink,
    required this.glassMl,
  });
  final int glassMl;
  final WaterController controller;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final total = controller.totalMl;
    final goal = controller.goalMl;
    final label = l.amountOfGoal(total, goal);
    return Semantics(
      label: label,
      hint: l.streakSemantics(streakLineText(controller.streak, l)),
      button: true,
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: _glass(ink, 21),
          child: InkWell(
            key: const ValueKey('daily-amount'),
            borderRadius: BorderRadius.circular(21),
            onTap: () => HydroSheet.show<void>(
              context: context,
              builder: (_) =>
                  DailyOverviewSheet(water: controller, glassMl: glassMl),
            ),
            child: ExcludeSemantics(
              child: SizedBox(
                width: 62,
                height: 61,
                child: Padding(
                  padding: const EdgeInsets.all(5),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedIntText(
                          value: total,
                          format: (v) => '$v',
                          style: TextStyle(
                            color: ink,
                            fontSize: 21,
                            fontWeight: FontWeight.w900,
                            height: 1.15,
                          ),
                        ),
                        Text(
                          '/ ${l.mlValue(goal)}',
                          style: TextStyle(
                            color: ink,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomTabs extends StatelessWidget {
  const _BottomTabs({
    required this.selected,
    required this.onSelected,
    required this.themeId,
  });

  final String themeId;
  Color _ink(BuildContext context) =>
      SceneLight.isNight(context) ||
          (IllustratedArtwork.bottomLuma[themeId] ?? .8) < .45
      ? Colors.white
      : const Color(0xFF102B40);

  final int selected;
  final ValueChanged<int> onSelected;

  static List<String> _labels(AppLocalizations l) => [
    l.navDaily,
    l.navRecords,
    l.navReminder,
    l.navTheme,
    l.navProfile,
  ];
  static const _icons = [
    Icons.today_outlined,
    Icons.receipt_long_outlined,
    Icons.notifications_outlined,
    Icons.palette_outlined,
    Icons.person_outline,
  ];
  static const _selectedIcons = [
    Icons.today,
    Icons.receipt_long,
    Icons.notifications,
    Icons.palette,
    Icons.person,
  ];

  /// Seçili sekme, su düğmesinin rengini ve dolu simgesini kullanır.
  Widget _tabBody(BuildContext context, int i) {
    final sel = selected == i;
    final ink = _ink(context);
    final dark = ink == Colors.white;
    final active = dark
        ? const Color(0xFFBAE8FF)
        : ResinColors.of(context, ResinTone.primary).bottom;
    final fg = sel ? active : ink.withValues(alpha: .84);
    final body = Container(
      height: 54,
      alignment: Alignment.center,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(sel ? _selectedIcons[i] : _icons[i], size: 22, color: fg),
          const SizedBox(height: 2),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                _labels(context.l10n)[i],
                maxLines: 1,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontWeight: sel ? FontWeight.w800 : FontWeight.w700,
                  color: fg,
                ),
              ),
            ),
          ),
        ],
      ),
    );
    return AnimatedContainer(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: active.withValues(alpha: sel ? (dark ? .18 : .12) : 0),
        borderRadius: BorderRadius.circular(20),
      ),
      child: body,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: DecoratedBox(
        decoration: _glass(_ink(context), 24).copyWith(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Container(
          key: const ValueKey('bottom-tabs'),
          padding: EdgeInsets.fromLTRB(
            5,
            5,
            5,
            5 + MediaQuery.paddingOf(context).bottom,
          ),
          child: Row(
            children: [
              for (var i = 0; i < _icons.length; i++)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: selected == i,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(22),
                      onTap: () => onSelected(i),
                      child: _tabBody(context, i),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Özel miktar penceresinin sonucu: ham miktar ve içecek türü.
class CustomAmountResult {
  const CustomAmountResult(this.amountMl, this.drink);

  final int amountMl;
  final DrinkType drink;
}

/// Özel miktar penceresi: miktar, kayıtlı kap düğmeleri ve içecek türü.
/// Metin denetleyicisini kendi ömrüyle yönetir; böylece pencere kapanma
/// animasyonu sürerken denetleyici erken atılmaz.
class CustomAmountDialog extends StatefulWidget {
  const CustomAmountDialog({
    super.key,
    this.containers = AppSettings.defaultContainers,
  });

  static const maxMl = SavedContainer.maxMl;

  final List<SavedContainer> containers;

  @override
  State<CustomAmountDialog> createState() => _CustomAmountDialogState();
}

class _CustomAmountDialogState extends State<CustomAmountDialog> {
  final _text = TextEditingController();
  DrinkType _drink = DrinkType.water;
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _submit() {
    final v = parseAmount(_text.text, max: CustomAmountDialog.maxMl);
    if (v == null) {
      setState(
        () => _error = context.l10n.amountRangeError(CustomAmountDialog.maxMl),
      );
      return;
    }
    Navigator.pop(context, CustomAmountResult(v, _drink));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      title: Text(context.l10n.customAmountTitle),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              key: const ValueKey('custom-amount-input'),
              controller: _text,
              autofocus: true,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: context.l10n.exampleAmount200,
                errorText: _error,
              ),
              onChanged: (_) => setState(() => _error = null),
              onSubmitted: (_) => _submit(),
            ),
            FieldLabel(context.l10n.myContainers),
            ContainerChips(
              containers: widget.containers,
              onPick: (c) => setState(() {
                _text.text = '${c.ml}';
                _error = null;
              }),
            ),
            FieldLabel(context.l10n.drinkTypeLabel),
            DrinkChips(
              selected: _drink,
              onSelected: (d) => setState(() => _drink = d),
            ),
            CountedHint(amountText: _text.text, drink: _drink),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.l10n.cancel),
        ),
        FilledButton(onPressed: _submit, child: Text(context.l10n.add)),
      ],
    );
  }
}

class _ThermosSection extends StatefulWidget {
  final ValueNotifier<double?> intro;

  const _ThermosSection({
    required this.intro,
    required this.availableHeight,
    required this.thermosKey,
    required this.controller,
    required this.shape,
    required this.theme,
    this.accessory,
    required this.animatedCelebrations,
    required this.celebrationText,
  });

  final bool animatedCelebrations;
  final String celebrationText;
  final double availableHeight;
  final GlobalKey thermosKey;
  final WaterController controller;
  final ThermosShape shape;
  final ThermosTheme theme;
  final Accessory? accessory;

  @override
  State<_ThermosSection> createState() => _ThermosSectionState();
}

class _ThermosSectionState extends State<_ThermosSection> {
  /// Kutlama ilerlemesi: overlay yazar, termos kapak hareketi için okur.
  ValueNotifier<double?> get _celebrationT => widget.intro;

  /// Döngü evresi (hedef aşıldıkça): birikimli tur sayısı, yoksa null.
  final _celebrationLoop = ValueNotifier<double?>(null);

  WaterController get controller => widget.controller;
  ThermosShape get shape => widget.shape;
  ThermosTheme get theme => widget.theme;

  @override
  void dispose() {
    _celebrationLoop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Fit the visible cap and base rather than the transparent painter margins.
        final baseHeight = math.min(
          600.0,
          constraints.maxWidth * designRect.height / designRect.width,
        );
        final height = math.max(baseHeight * .50, widget.availableHeight);
        if (baseHeight == 0) return const SizedBox.shrink();
        final capTop = switch (theme.id) {
          'zurafa' => shape == ThermosShape.chubby ? 42.0 : 20.0,
          'panda' when shape == ThermosShape.chubby => 42.0,
          'klasik' => 38.0,
          _ => shape == ThermosShape.slim ? 0.0 : 16.0,
        };
        const base = 470.0;
        final unit = math.min(
          math.max(1.0, height - 8) / (base - capTop),
          (constraints.maxWidth + 8) / 252,
        );
        final scale = unit * designRect.height / baseHeight;
        final shift = (designRect.height - capTop - base) * unit / 2;
        return SizedBox(
          height: height,
          child: OverflowBox(
            minHeight: baseHeight,
            maxHeight: baseHeight,
            minWidth: 0,
            child: Transform.translate(
              offset: Offset(0, shift),
              child: Transform.scale(
                scale: scale,
                child: SizedBox(
                  height: baseHeight,
                  width: baseHeight * designRect.width / designRect.height,
                  child: _thermosStack(scale),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _thermosStack(double scale) {
    final controller = widget.controller;
    final shape = widget.shape;
    final theme = widget.theme;
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        ThermosView(
          key: widget.thermosKey,
          accessory: widget.accessory,
          motion:
              context
                  .dependOnInheritedWidgetOfExactType<MotionSource>()
                  ?.samples ??
              phoneMotion,
          progress: controller.progress,
          goalMl: controller.goalMl,
          totalMl: controller.totalMl,
          celebrations: controller.celebrations,
          shape: shape,
          theme: theme,
          happy: controller.progress >= 1,
          celebrationT: _celebrationT,
          celebrationLoop: _celebrationLoop,
          animatedCelebrations: widget.animatedCelebrations,
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: ValueListenableBuilder<double?>(
                valueListenable: _celebrationT,
                builder: (context, phase, child) =>
                    phase == null ? child! : const SizedBox.shrink(),
                child: Align(
                  alignment: const Alignment(-.052, .37),
                  child: FractionallySizedBox(
                    widthFactor: shape == ThermosShape.chubby ? .15 : .11,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: AnimatedIntText(
                        value: controller.goalMl == 0
                            ? 0
                            : (controller.totalMl * 100 / controller.goalMl)
                                  .round(),
                        format: context.l10n.percentValue,
                        style: TextStyle(
                          color: SceneLight.isNight(context)
                              ? Colors.white
                              : const Color(0xff073959),
                          fontWeight: FontWeight.w900,
                          fontSize: 27,
                          shadows: [
                            Shadow(
                              color: SceneLight.isNight(context)
                                  ? Colors.black87
                                  : Colors.white,
                              blurRadius: 5,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: CelebrationOverlay(
            trigger: controller.celebrations,
            theme: theme,
            shape: shape,
            progress: _celebrationT,
            looping: controller.progress >= 1,
            loopProgress: _celebrationLoop,
            animated: widget.animatedCelebrations,
            bannerText: widget.celebrationText,
            bannerScale: math.min(
              1.0,
              (MediaQuery.sizeOf(context).width - 32) / (268 * scale),
            ),
          ),
        ),
      ],
    );
  }
}

/// Ana ekrandaki termosun büyütme katsayısı (1.0 = ChatGPT sürümünün ilk hâli).
const double kThermosZoom = 1.375;

/// Zürafa temasında termos büyütme katsayısı (uzun boyunlu kapak için).
const double kZurafaThermosZoom = 1.15;

/// Şişenin aşağı kayma oranı (taban yüksekliğinin kesri).
const double kThermosDrop = 0.16;
