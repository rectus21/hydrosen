import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/daily_missions.dart';
import '../../l10n/l10n.dart';
import '../settings/settings_controller.dart';
import 'water_controller.dart';

const _ink = Color(0xff0b3046),
    _mint = Color(0xff8ef5db),
    _gold = Color(0xffffd064);

class MissionButton extends StatelessWidget {
  const MissionButton({super.key, required this.water, required this.settings});
  final WaterController water;
  final SettingsController settings;
  DailyMissions get progress =>
      DailyMissions(water.todayEntries, water.now, water.goalMl);
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([water, settings]),
    builder: (context, _) {
      final count = progress.stars;
      final tr = context.l10n.localeName.startsWith('tr');
      final still = MediaQuery.disableAnimationsOf(context);
      return Tooltip(
        message: tr ? 'Günlük görevler' : 'Daily missions',
        child: TextButton(
          key: const ValueKey('missions-open'),
          style: TextButton.styleFrom(
            backgroundColor: _ink,
            foregroundColor: Colors.white,
            minimumSize: const Size(0, 38),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            shape: const StadiumBorder(side: BorderSide(color: Colors.white38)),
          ),
          onPressed: !water.loaded || !settings.loaded
              ? null
              : () => showDialog<void>(
                  useRootNavigator: false,
                  context: context,
                  barrierColor: const Color(0x99052130),
                  builder: (ctx) => ListenableBuilder(
                    listenable: Listenable.merge([water, settings]),
                    builder: (ctx, _) => MissionCard(
                      data: progress,
                      id: settings.theme.id,
                      name: settings.bottleNameL(ctx.l10n),
                    ),
                  ),
                ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              TweenAnimationBuilder<double>(
                key: ValueKey(count),
                duration: Duration(milliseconds: still ? 0 : 600),
                tween: Tween(begin: 0, end: 1),
                builder: (_, v, child) => Transform.scale(
                  scale: 1 + .26 * math.sin(math.pi * v),
                  child: child,
                ),
                child: const Icon(Icons.star_rounded, size: 22, color: _gold),
              ),
              const SizedBox(width: 4),
              Text(
                '$count/3',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class MissionCard extends StatelessWidget {
  const MissionCard({
    super.key,
    required this.data,
    required this.id,
    required this.name,
  });
  final DailyMissions data;
  final String id, name;
  @override
  Widget build(BuildContext context) {
    final tr = context.l10n.localeName.startsWith('tr');
    String t(String a, String b) => tr ? a : b;
    final scene = const {'kurbaga', 'sonbahar'}.contains(id) ? 'klasik' : id;
    final all = data.stars == 3;
    final message = all
        ? t('Üç yıldız da senin!', 'All three stars are yours!')
        : data.reached
        ? t('Bugünkü hedefine ulaştın!', 'You reached today’s goal!')
        : data.started
        ? t('Birlikte ilerliyoruz!', 'We’re making progress!')
        : t('Bugün birlikte başlayalım!', 'Let’s start the day together!');
    final still = MediaQuery.disableAnimationsOf(context);
    return Dialog(
      key: const ValueKey('missions-card'),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
      clipBehavior: Clip.antiAlias,
      backgroundColor: const Color(0xfff2fafb),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 395),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  Positioned.fill(
                    child: Image.asset(
                      'assets/scenes/$scene.png',
                      fit: BoxFit.cover,
                      excludeFromSemantics: true,
                    ),
                  ),
                  const Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0x18062b40),
                            Color(0x10062b40),
                            Color(0xf4092c44),
                          ],
                          stops: [0, .42, 1],
                        ),
                      ),
                    ),
                  ),
                  Column(
                    children: [
                      const SizedBox(height: 13),
                      Container(
                        decoration: BoxDecoration(
                          color: _ink,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 7,
                        ),
                        child: Text(
                          t('Günlük görevler', 'Daily missions'),
                          style: const TextStyle(
                            fontSize: 15,
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      _StarArc(id: id, stars: data.stars, still: still),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 15),
                        child: Text(
                          name,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            shadows: [Shadow(color: _ink, blurRadius: 8)],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(15, 14, 15, 16),
                child: Column(
                  children: [
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: _ink,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _Task(
                      icon: Icons.water_drop_rounded,
                      title: t('İlk yudum', 'First sip'),
                      detail: t(
                        'Bugünün ilk kaydını yap.',
                        'Log your first drink today.',
                      ),
                      done: data.started,
                    ),
                    _Task(
                      icon: Icons.schedule_rounded,
                      title: t('Güne yay', 'Spread it out'),
                      detail: t(
                        'En az 1 saat arayla iki kayıt.',
                        'Two entries at least an hour apart.',
                      ),
                      done: data.spaced,
                    ),
                    _Task(
                      icon: Icons.flag_rounded,
                      title: t('Günlük hedef', 'Daily goal'),
                      detail: '${data.total} / ${data.goal} ml',
                      done: data.reached,
                      progress: data.goal > 0
                          ? (data.total / data.goal).clamp(0, 1)
                          : 0,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      t(
                        'Görevler gece yarısı yenilenir.',
                        'Missions reset at midnight.',
                      ),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xff486470),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        key: const ValueKey('missions-close'),
                        style: FilledButton.styleFrom(
                          backgroundColor: _ink,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(0, 50),
                        ),
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(
                          t('Termosa dön', 'Back to bottle'),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Task extends StatelessWidget {
  const _Task({
    required this.icon,
    required this.title,
    required this.detail,
    required this.done,
    this.progress,
  });
  final IconData icon;
  final String title, detail;
  final bool done;
  final double? progress;
  @override
  Widget build(BuildContext context) => Semantics(
    checked: done,
    child: Container(
      decoration: BoxDecoration(
        color: done ? const Color(0xffddf6ee) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: done ? const Color(0xffa1dfcf) : const Color(0xffd9e9ed),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            icon,
            color: done ? const Color(0xff007359) : const Color(0xff247296),
            size: 23,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: _ink,
                  ),
                ),
                Text(
                  detail,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xff345362),
                  ),
                ),
                if (progress != null) ...[
                  const SizedBox(height: 6),
                  LinearProgressIndicator(
                    value: progress,
                    backgroundColor: const Color(0xffd2e7eb),
                    color: const Color(0xff007f76),
                    borderRadius: BorderRadius.circular(6),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 5),
          Icon(
            done ? Icons.check_circle_rounded : Icons.circle_outlined,
            color: done ? const Color(0xff007359) : const Color(0xff73909c),
            size: 22,
          ),
        ],
      ),
    ),
  );
}

class _StarArc extends StatelessWidget {
  const _StarArc({required this.id, required this.stars, required this.still});
  final String id;
  final int stars;
  final bool still;
  @override
  Widget build(BuildContext context) {
    final pose = stars == 3 ? (id == 'kurt' ? 'howl' : 'happy') : 'normal';
    return TweenAnimationBuilder<double>(
      key: ValueKey((id, stars)),
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: still ? 0 : 1150),
      curve: Curves.linear,
      child: Image.asset(
        'assets/caps/${id}_$pose.png',
        width: 104,
        height: 104,
        excludeFromSemantics: true,
      ),
      builder: (_, v, face) => Semantics(
        label: '$stars / 3',
        child: SizedBox(
          height: 145,
          width: 210,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned(
                bottom: 0,
                child: Transform.translate(
                  offset: Offset(0, -5 * math.sin(v * math.pi)),
                  child: face,
                ),
              ),
              for (int i = 0; i < 3; i++)
                Positioned(
                  top: i == 1 ? 1 : 18,
                  left: 34 + i * 54.0,
                  child: Transform.scale(
                    scale: i >= stars
                        ? 1
                        : Curves.easeOutBack.transform(
                            ((v - i * .22) / .5).clamp(0, 1),
                          ),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: _ink.withValues(alpha: .86),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: i < stars
                              ? _gold
                              : _mint.withValues(alpha: .55),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: Icon(
                          i < stars
                              ? Icons.star_rounded
                              : Icons.star_border_rounded,
                          color: i < stars ? _gold : Colors.white70,
                          size: 24,
                        ),
                      ),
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
