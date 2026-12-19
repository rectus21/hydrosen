import 'package:flutter/material.dart';

import '../../app/frosted_panel.dart';
import '../../app/hydro_toast.dart';
import '../../domain/reminder_planner.dart';
import '../../l10n/l10n.dart';
import '../../services/reminder_scheduler.dart';
import '../home/reminder_controller.dart';
import 'reminder_notifier.dart';
import '../thermos/thermos_theme.dart';
import 'message_preview.dart';
import 'habit_card.dart';

/// Hatırlatıcı sekmesi: açma/kapama, uyanık saatler, aralık, akıllı ayarlar
/// ve tarayıcı bildirimi izni.
class ReminderSection extends StatefulWidget {
  const ReminderSection({
    super.key,
    required this.controller,
    this.webNotifier,
    this.theme,
    this.name,
    this.scheduler,
  });

  final ReminderController controller;
  final ThermosTheme? theme;
  final String? name;

  /// Tarayıcı bildirim kanalı; verilmezse izin satırı gösterilmez.
  final ReminderNotifier? webNotifier;

  /// Telefon bildirimi servisi; verilmez ya da desteklenmezse (web, test) ilgili
  /// satır gösterilmez.
  final ReminderScheduler? scheduler;

  @override
  State<ReminderSection> createState() => _ReminderSectionState();
}

class _ReminderSectionState extends State<ReminderSection> {
  ReminderController get c => widget.controller;
  ReminderPermission? _permission;
  ReminderPermission? _phonePermission;

  @override
  void initState() {
    super.initState();
    _permission = widget.webNotifier?.permission;
    _loadPhonePermission();
  }

  ReminderScheduler? get _phone {
    final s = widget.scheduler;
    return s != null && s.supported ? s : null;
  }

  Future<void> _loadPhonePermission() async {
    final s = _phone;
    if (s == null) return;
    final p = await s.permission();
    if (mounted) setState(() => _phonePermission = p);
  }

  /// Hatırlatıcı açılırken telefon bildirim iznini ister (Android 13+, iOS).
  Future<void> _toggle(bool value) async {
    await c.configure(active: value);
    final s = _phone;
    if (!value || s == null) return;
    final p = await s.requestPermission();
    if (mounted) setState(() => _phonePermission = p);
  }

  Future<void> _askPermission() async {
    final n = widget.webNotifier;
    if (n == null) return;
    final result = await n.requestPermission();
    if (mounted) setState(() => _permission = result);
  }

  Future<void> _pickTime(BuildContext context, bool start) async {
    final minute = start ? c.startMinute : c.endMinute;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minute ~/ 60, minute: minute % 60),
      helpText: start
          ? context.l10n.reminderStartHelp
          : context.l10n.reminderEndHelp,
    );
    if (picked == null || !context.mounted) return;
    final value = picked.hour * 60 + picked.minute;
    final error = start
        ? ReminderPlanner.validateWindow(value, c.endMinute, context.l10n)
        : ReminderPlanner.validateWindow(c.startMinute, value, context.l10n);
    if (error != null) {
      HydroToast.show(
        context,
        message: error,
        icon: Icons.error_outline,
        tone: HydroToastTone.error,
      );
      return;
    }
    if (start) {
      await c.configure(start: value);
    } else {
      await c.configure(end: value);
    }
  }

  /// Açıldıktan sonra henüz hiç hatırlatma gelmediyse "İlk hatırlatma".
  bool get _isFirst =>
      c.enabledAt != null &&
      DateUtils.isSameDay(c.enabledAt!, c.now) &&
      c.sentToday == 0;

  String _nextText(AppLocalizations l, ReminderPlan plan) {
    final at = plan.at;
    if (at == null) return l.nextReminderNone;
    final now = c.now;
    if (!at.isAfter(now)) return l.nextReminderNow;
    final today = DateUtils.isSameDay(at, now);
    final time = _clock(at);
    if (_isFirst) {
      return today ? l.firstReminderAt(time) : l.firstReminderTomorrow(time);
    }
    return today ? l.nextReminderAt(time) : l.nextReminderTomorrow(time);
  }

  String _nextHint(AppLocalizations l, ReminderPlan plan) =>
      switch (plan.reason) {
        ReminderQuiet.goalReached => l.hintGoalReached,
        ReminderQuiet.capReached => l.hintCapReached,
        ReminderQuiet.endOfDay => l.hintEndOfDay,
        ReminderQuiet.invalidWindow => l.hintInvalidWindow,
        ReminderQuiet.none =>
          plan.kind == ReminderKind.retry ? l.hintRetry : l.hintNormal,
      };

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final planner = c.planner;
    final plan = c.planWith(planner);
    final perm = _permission;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SceneTitle(l.reminderTitle),
            if (widget.theme != null && widget.name != null) ...[
              const SizedBox(height: 12),
              MessagePreview(
                theme: widget.theme!,
                name: widget.name!,
                now: c.now,
              ),
            ],
            const SizedBox(height: 12),
            FrostedPanel(
              child: Column(
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    // Başlık anahtarın gerçek durumunu söyler.
                    title: Text(
                      c.enabled ? l.reminderOn : l.reminderOff,
                      key: const ValueKey('reminder-switch-title'),
                    ),
                    subtitle: Text(l.reminderOnSub),
                    value: c.enabled,
                    onChanged: _toggle,
                  ),
                  HabitCard(
                    habits: planner.habits,
                    onChanged: (value) => c.configure(adaptiveValue: value),
                  ),
                  const SizedBox(height: 6),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.wb_sunny_outlined),
                    title: Text(l.reminderStart),
                    trailing: _ClockValue(_minuteClock(c.startMinute)),
                    onTap: () => _pickTime(context, true),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.nights_stay_outlined),
                    title: Text(l.reminderEnd),
                    trailing: _ClockValue(_minuteClock(c.endMinute)),
                    onTap: () => _pickTime(context, false),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<int>(
                    isExpanded: true,
                    initialValue: c.intervalMinute,
                    decoration: InputDecoration(
                      labelText: c.adaptive
                          ? (l.localeName.startsWith('tr')
                                ? 'En kısa aralık'
                                : 'Minimum interval')
                          : l.reminderInterval,
                      prefixIcon: const Icon(Icons.schedule_outlined),
                    ),
                    items: [
                      DropdownMenuItem(value: 30, child: Text(l.interval30)),
                      DropdownMenuItem(value: 60, child: Text(l.interval60)),
                      DropdownMenuItem(value: 90, child: Text(l.interval90)),
                      DropdownMenuItem(value: 120, child: Text(l.interval120)),
                      DropdownMenuItem(value: 180, child: Text(l.interval180)),
                    ],
                    onChanged: (value) {
                      if (value != null) c.configure(interval: value);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            FrostedPanel(
              child: ListTile(
                key: const ValueKey('next-reminder'),
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.notifications_active_outlined),
                title: Text(c.enabled ? _nextText(l, plan) : l.reminderOffCard),
                subtitle: Text(
                  c.enabled ? _nextHint(l, plan) : l.reminderOffHint,
                ),
              ),
            ),
            const SizedBox(height: 12),
            FrostedPanel(
              child: Column(
                children: [
                  SwitchListTile(
                    key: const ValueKey('stop-at-goal'),
                    contentPadding: EdgeInsets.zero,
                    title: Text(l.stopAtGoal),
                    subtitle: Text(l.stopAtGoalSub),
                    value: c.stopAtGoal,
                    onChanged: (value) => c.configure(stopAtGoalValue: value),
                  ),
                  const Divider(),
                  ListTile(
                    key: const ValueKey('daily-cap'),
                    contentPadding: EdgeInsets.zero,
                    title: Text(l.dailyMax),
                    subtitle: Text(l.dailyCapCount(c.dailyCap)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          key: const ValueKey('daily-cap-minus'),
                          tooltip: l.decrease,
                          icon: const Icon(Icons.remove_circle_outline),
                          onPressed: c.dailyCap > ReminderPlanner.minDailyCap
                              ? () => c.configure(cap: c.dailyCap - 1)
                              : null,
                        ),
                        SizedBox(
                          width: 24,
                          child: Text(
                            '${c.dailyCap}',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        IconButton(
                          key: const ValueKey('daily-cap-plus'),
                          tooltip: l.increase,
                          icon: const Icon(Icons.add_circle_outline),
                          onPressed: c.dailyCap < ReminderPlanner.maxDailyCap
                              ? () => c.configure(cap: c.dailyCap + 1)
                              : null,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (_phone != null) ...[
              FrostedPanel(
                key: const ValueKey('phone-notification'),
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.phone_android_outlined),
                  title: Text(l.phoneNotifications),
                  subtitle: Text(switch (_phonePermission) {
                    ReminderPermission.granted => l.phoneNotifGranted,
                    ReminderPermission.denied => l.phoneNotifDenied,
                    _ => l.phoneNotifAsk,
                  }),
                ),
              ),
              const SizedBox(height: 12),
            ],
            if (perm != null && perm != ReminderPermission.unsupported) ...[
              const SizedBox(height: 12),
              FrostedPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.web_asset_outlined),
                      title: Text(l.browserNotifications),
                      subtitle: Text(switch (perm) {
                        ReminderPermission.granted => l.browserNotifGranted,
                        ReminderPermission.denied => l.browserNotifDenied,
                        _ => l.browserNotifAsk,
                      }),
                    ),
                    if (perm == ReminderPermission.notAsked)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: FilledButton.icon(
                          key: const ValueKey('ask-notification'),
                          onPressed: _askPermission,
                          icon: const Icon(Icons.notifications_outlined),
                          label: Text(l.allowNotifications),
                        ),
                      ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            FrostedPanel(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Text(
                _phone != null ? l.reminderFooterPhone : l.reminderFooterWeb,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Saat değeri: dokunulabilir olduğu belli olsun diye hap içinde, en az 14 sp.
class _ClockValue extends StatelessWidget {
  const _ClockValue(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleSmall
            ?.copyWith(fontSize: 14, fontWeight: FontWeight.w800),
      ),
    );
  }
}

String _minuteClock(int value) =>
    '${(value ~/ 60).toString().padLeft(2, '0')}:${(value % 60).toString().padLeft(2, '0')}';

String _clock(DateTime t) => _minuteClock(t.hour * 60 + t.minute);
