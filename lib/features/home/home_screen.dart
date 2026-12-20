import 'occasion_scene.dart';
import '../../domain/accessory.dart';
import 'dart:async';

import 'daily_missions.dart';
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
import '../../domain/streak.dart';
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
    this.widgetBridge,
    this.backupIo,
    this.reminderScheduler,
  });

  final WaterRepository repository;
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
      if (!mounted || _controller.saveFailed) return;
      setState(() => _selectedTab = 0);
      await _controller.add(widget.settings.glassMl);
    });
  }

  late final BackupService _backup;
  final _scroll = ScrollController();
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
      },
    );
  }

  @override
  void initState() {
    super.initState();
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
  /// bekleyen sistem bildirimlerini sil (uygulama açıkken banner gösterir).
  Future<void> _onForeground() async {
    if (!_scheduler.supported || !mounted) return;
    _reminder.paused = false;
    if (await _scheduler.permission() == ReminderPermission.granted) {
      if (!mounted) return;
      _reminder.catchUp();
    }
    await _scheduler.cancelAll();
  }

  /// Uygulama arka plandayken: güncel durumdan sistem bildirimlerini yeniden
  /// kurar (her su kaydında, ayar değişiminde, arka plana geçerken).
  void _syncNotifications() {
    if (!_scheduler.supported || !mounted || !_reminder.loaded) return;
    if (_inForeground) return;
    _reminder.paused = true;
    final ctx = _reminderContext();
    final theme = widget.settings.theme;
    final l = context.l10n;
    _scheduler.sync(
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
    _pourSound.play(
      value.drink.countedMl(value.amountMl),
      enabled: widget.settings.waterSound,
    );
    await _controller.add(value.amountMl, drink: value.drink);
  }

  void _addGlasses(int n) {
    final amount = widget.settings.glassMl * n;
    _pourSound.play(amount, enabled: widget.settings.waterSound);
    _controller.add(amount);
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
    return ThemeBackdrop(
      thermosKey: _thermosKey,
      scroll: _scroll,
      child: Stack(
        children: [
          if (_selectedTab == 0)
            Positioned.fill(
              child: ListenableBuilder(
                listenable: Listenable.merge([widget.settings, _controller, _intro]),
                builder: (context, _) {
                  final event = widget.settings.settings.occasions.on(_controller.now);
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
            appBar: AppBar(
              flexibleSpace: ListenableBuilder(
                listenable: widget.settings,
                builder: (context, _) {
                  final luma =
                      IllustratedArtwork.topLuma[widget.settings.theme.id];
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
              centerTitle: _selectedTab == 0 ? false : null,
              title: _selectedTab == 0
                  ? MissionButton(water: _controller, settings: widget.settings)
                  : ListenableBuilder(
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
                                      padding: const EdgeInsets.all(16),
                                      children: [
                                        if (_controller.saveFailed)
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              bottom: 12,
                                            ),
                                            child: Text(
                                              context.l10n.recordsSaveFailed,
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                color:
                                                    (Theme.of(context)
                                                                .extension<
                                                                  ClayColors
                                                                >()
                                                                ?.look
                                                                .scheme ??
                                                            Theme.of(context)
                                                                .colorScheme)
                                                        .error,
                                              ),
                                            ),
                                          ),
                                        _ThermosSection(
                                          accessory: widget.settings.settings.accessoryFor(
                                            widget.settings.theme.id,
                                            _controller.earnedBadges,
                                          ),
                                          intro: _intro,
                                          availableHeight:
                                              viewport.maxHeight - 24,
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
                          child: _DailyControlCard(
                            controller: _controller,
                            themeId: widget.settings.theme.id,
                            glassMl: widget.settings.glassMl,
                            streak: _controller.streak,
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

class _DailyControlCard extends StatelessWidget {
  const _DailyControlCard({
    required this.controller,
    required this.themeId,
    required this.glassMl,
    required this.streak,
    required this.onAdd,
    required this.onRemove,
  });

  final StreakStatus streak;

  final WaterController controller;
  final String themeId;
  final int glassMl;
  final void Function(int glasses) onAdd;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final rawPercent = controller.goalMl == 0
        ? 0
        : (controller.totalMl / controller.goalMl * 100).round();
    final divisions = glassMl > 0 ? controller.goalMl / glassMl : 0.0;
    final dark =
        SceneLight.isNight(context) ||
        (IllustratedArtwork.bottomLuma[themeId] ?? .8) < .45;
    final fg = dark ? Colors.white : const Color(0xFF102B40);
    final water = ResinColors.of(context, ResinTone.primary);
    final accent = dark ? const Color(0xFFE3F6FF) : water.bottom;
    final fill = dark ? const Color(0xFF92E4FF) : water.top;
    return Container(
      key: const ValueKey('daily-control-card'),
      decoration: _glass(fg, 28),
      padding: const EdgeInsets.fromLTRB(12, 13, 12, 0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      flex: 6,
                      child: FittedBox(
                        alignment: Alignment.centerLeft,
                        fit: BoxFit.scaleDown,
                        child: AnimatedIntText(
                          value: controller.totalMl,
                          format: (ml) => l.amountOfGoal(ml, controller.goalMl),
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                fontSize: 23,
                                height: 1.16,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -.6,
                                color: fg,
                              ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      flex: 5,
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: AnimatedIntText(
                            value: rawPercent,
                            format: (p) => l.goalPercentText(p),
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: accent,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(end: controller.progress),
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 280),
                  curve: Curves.easeOutCubic,
                  builder: (_, val, _) => ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: Stack(
                      alignment: Alignment.centerLeft,
                      children: [
                        LinearProgressIndicator(
                          value: val,
                          minHeight: 9,
                          color: Colors.transparent,
                          backgroundColor: fg.withValues(alpha: .13),
                          stopIndicatorRadius: 0,
                          trackGap: 0,
                        ),
                        FractionallySizedBox(
                          widthFactor: val,
                          child: Container(
                            height: 9,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(99),
                              gradient: LinearGradient(
                                colors: [
                                  fill,
                                  dark
                                      ? Colors.white
                                      : Color.lerp(
                                          fill,
                                          const Color(0xFF19D9FC),
                                          .64,
                                        )!,
                                ],
                              ),
                            ),
                          ),
                        ),
                        // Bardak çizgileri gerçek ml oranındadır. Örneğin
                        // 300 ml bardakta hedefin son bölümü daha kısa olabilir.
                        if (divisions > 1 && divisions <= 20)
                          for (var i = 1; i < divisions; i++)
                            Positioned.fill(
                              child: Align(
                                alignment: Alignment(2 * i / divisions - 1, 0),
                                child: Container(
                                  width: 1.5,
                                  color: (dark ? Colors.black : Colors.white)
                                      .withValues(alpha: .65),
                                ),
                              ),
                            ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                StreakLine(status: streak, fg: fg, shadows: const []),
              ],
            ),
          ),
          const SizedBox(height: 12),
          QuickGlassButtons(
            foreground: fg,
            glassMl: glassMl,
            onAdd: onAdd,
            onRemove: onRemove,
          ),
          const SizedBox(height: 10),
        ],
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
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
        child: Container(
          key: const ValueKey('bottom-tabs'),
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
          decoration: _glass(_ink(context), 24),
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
        // Geniş ekranda termos önceki sürümden belirgin biçimde daha büyük;
        // telefonda ise sabit 600 px boşluk bırakmadan mevcut genişliği tam
        // kullanır. Tasarım oranı ressamın gerçek tuvaliyle aynı kalır.
        final naturalHeight =
            constraints.maxWidth * designRect.height / designRect.width;
        final baseHeight = naturalHeight.clamp(0.0, 600.0);
        // Gövde ve kutlamalar aynı tuvalde kalır. Kısa ekranda yalnız
        // görüntüyü küçült, çok kısa pencerede kaydırmaya izin ver.
        final zoom = widget.theme.id == 'zurafa'
            ? kZurafaThermosZoom
            : kThermosZoom;
        final height = widget.availableHeight.clamp(
          baseHeight * .5,
          baseHeight * 1.16,
        );
        final fit = baseHeight == 0 ? 1.0 : height / baseHeight;
        // Alt satırdan kazanılan alanı kullan. Uzun kulaklar ve ince
        // gövdenin daha yüksek kapağı için üstte hareket payı bırak.
        final compactCap = widget.theme == ThermosTheme.classic;
        final capScale = switch (widget.theme.id) {
          'klasik' => .96,
          'panda' when shape == ThermosShape.chubby => 1.028,
          'tavsan' || 'geyik' || 'fil' || 'kardanadam' => .81,
          _ => shape == ThermosShape.slim ? .82 : .86,
        };
        final drop = capScale > 1
            ? -.103
            : compactCap
            ? -.06
            : -.04;
        return SizedBox(
          height: height,
          child: OverflowBox(
            minHeight: baseHeight,
            maxHeight: baseHeight,
            child: Transform.translate(
              offset: Offset(0, height * drop),
              child: Transform.scale(
                scale: zoom * fit * capScale,
                child: SizedBox(
                  height: baseHeight,
                  width: constraints.maxWidth,
                  child: _thermosStack(),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _thermosStack() {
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
          child: CelebrationOverlay(
            trigger: controller.celebrations,
            theme: theme,
            shape: shape,
            progress: _celebrationT,
            looping: controller.progress >= 1,
            loopProgress: _celebrationLoop,
            animated: widget.animatedCelebrations,
            bannerText: widget.celebrationText,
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
