import 'package:flutter/material.dart';

import '../../app/hydro_sheet.dart';
import '../../domain/badges.dart';
import '../../domain/streak.dart';
import '../../l10n/l10n.dart';
import '../home/theme_catalog.dart';
import '../thermos/thermos_theme.dart';

class StreakRewards extends StatelessWidget {
  const StreakRewards({
    super.key,
    required this.theme,
    required this.status,
    required this.earned,
    this.characterName,
  });
  final String? characterName;
  final ThermosTheme theme;
  final StreakStatus status;
  final Map<String, DateTime> earned;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final frames = Badges.all.where((b) => b.isStreak);
    final latest = frames.where((b) => earned.containsKey(b.id)).lastOrNull;
    final next = Badges.all.where((b) => !earned.containsKey(b.id)).firstOrNull;
    final days = next?.days;
    final progress = next == null
        ? 1.0
        : days == null
        ? 0.0
        : (status.current / days).clamp(0.0, 1.0);
    final message = next == null
        ? l.allBadgesEarned
        : days == null
        ? next.hintOf(l)
        : '${l.nextBadge} · ${next.titleOf(l)} · ${l.badgeDaysLeft((days - status.current).clamp(0, days))}';
    return Material(
      borderRadius: BorderRadius.circular(26),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xff174d59), Color(0xff102840), Color(0xff242546)],
          ),
        ),
        child: InkWell(
          key: const ValueKey('streak-rewards'),
          onTap: () => HydroSheet.show<void>(
            context: context,
            builder: (_) =>
                _Gallery(rewards: this, initial: latest ?? frames.first),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: DefaultTextStyle(
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _Portrait(theme: theme, badge: latest, size: 78),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${l.streakRewards}  ·  ${l.badgeStreakTitle(status.current)}',
                              style: const TextStyle(color: Color(0xff99ece2)),
                            ),
                            Text(
                              characterName ??
                                  l.themeName(theme.id, fallback: theme.name),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              '${l.statBestStreak} · ${l.badgeStreakTitle(status.best)}',
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: Colors.white,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(message),
                  const SizedBox(height: 9),
                  TweenAnimationBuilder<double>(
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 650),
                    curve: Curves.easeOutCubic,
                    tween: Tween(begin: 0, end: progress),
                    builder: (_, v, child) => LinearProgressIndicator(
                      value: v,
                      minHeight: 7,
                      borderRadius: BorderRadius.circular(8),
                      color: const Color(0xffffcf74),
                      backgroundColor: Colors.white24,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Portrait extends StatelessWidget {
  const _Portrait({
    required this.theme,
    required this.badge,
    required this.size,
  });
  final ThermosTheme theme;
  final BadgeDef? badge;
  final double size;

  @override
  Widget build(BuildContext context) {
    final accent = switch (badge?.days) {
      3 => const Color(0xffeb8e57),
      7 => const Color(0xff32d9bc),
      15 => const Color(0xff93bcf4),
      30 => const Color(0xffac86ff),
      60 => const Color(0xffffbd25),
      100 => const Color(0xffff7498),
      180 => const Color(0xff7381ff),
      365 => const Color(0xff74edff),
      _ => const Color(0xff98abb7),
    };
    final gold = Color.lerp(accent, Colors.white, .78)!;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: SweepGradient(
                  colors: [accent, gold, accent, gold, accent],
                ),
                boxShadow: [
                  BoxShadow(
                    color: accent.withValues(alpha: .34),
                    blurRadius: 18,
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.all(size * .065),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(width: 2, color: const Color(0xff152b40)),
                  gradient: RadialGradient(colors: [gold, accent]),
                ),
                child: ThemeCap(theme: theme, initialSize: size * .4),
              ),
            ),
            if (badge != null)
              Align(
                alignment: const Alignment(0, 1.12),
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xff102840),
                    border: Border.all(color: gold),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding: EdgeInsets.symmetric(
                    horizontal: size * .09,
                    vertical: 1,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.star_rounded, size: size * .17, color: accent),
                      Text(
                        '${badge!.days}',
                        textScaler: TextScaler.noScaling,
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: size * .15,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Gallery extends StatefulWidget {
  const _Gallery({required this.rewards, required this.initial});
  final StreakRewards rewards;
  final BadgeDef initial;
  @override
  State<_Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<_Gallery> {
  late BadgeDef selected = widget.initial;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final rewards = widget.rewards;
    final date = rewards.earned[selected.id];
    final text = Theme.of(context).textTheme;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 0, 22, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(l.frameCollection, style: text.titleLarge),
                ),
                const CloseButton(),
              ],
            ),
            const SizedBox(height: 14),
            AnimatedSwitcher(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 260),
              child: KeyedSubtree(
                key: ValueKey(selected.id),
                child: _Portrait(
                  theme: rewards.theme,
                  badge: selected,
                  size: 132,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Semantics(
              liveRegion: true,
              child: Text(
                '${selected.titleOf(l)} · ${date == null ? l.framePreview : l.frameUnlocked}',
                style: text.titleMedium,
              ),
            ),
            Text(
              date == null
                  ? selected.hintOf(l)
                  : MaterialLocalizations.of(context).formatMediumDate(date),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 18),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final b in Badges.all.where((b) => b.isStreak))
                  ChoiceChip(
                    key: ValueKey('frame-${b.id}'),
                    showCheckmark: false,
                    avatar: Icon(
                      rewards.earned.containsKey(b.id)
                          ? Icons.check_circle_rounded
                          : Icons.lock_outline_rounded,
                      size: 16,
                    ),
                    label: Text(b.titleOf(l)),
                    selected: selected == b,
                    onSelected: (_) => setState(() => selected = b),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              l.frameRule,
              textAlign: TextAlign.center,
              style: text.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
