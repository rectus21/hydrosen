import 'package:flutter/material.dart';

import '../../domain/accessory.dart';
import '../../domain/badges.dart';
import '../../l10n/l10n.dart';
import '../settings/settings_controller.dart';
import '../thermos/accessory_art.dart';
import 'water_controller.dart';

const _ink = Color(0xff103951);
const _teal = Color(0xff00796f);

class AccessoryTile extends StatelessWidget {
  const AccessoryTile({super.key, required this.settings, required this.water});
  final SettingsController settings;
  final WaterController water;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([water, settings]),
    builder: (context, _) {
      final tr = context.l10n.localeName.startsWith('tr');
      final earned = water.earnedBadges;
      final count = Accessory.values.where((a) => a.unlocked(earned)).length;
      final item = settings.settings.accessoryFor(settings.theme.id, earned);
      return Material(
        color: const Color(0xffddfaf3),
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          leading: CustomPaint(
            size: const Size(54, 38),
            painter: AccessoryArt(item ?? Accessory.bow),
          ),
          title: Text(
            tr ? 'Aksesuarlar' : 'Accessories',
            style: const TextStyle(color: _ink, fontWeight: FontWeight.w800),
          ),
          subtitle: Text(
            '$count / ${Accessory.values.length} ${tr ? "açıldı" : "unlocked"}',
            style: const TextStyle(color: _teal),
          ),
          trailing: const Icon(Icons.chevron_right_rounded, color: _teal),
          onTap: () => showDialog<void>(
            context: context,
            useRootNavigator: false,
            builder: (_) => _Wardrobe(settings: settings, water: water),
          ),
        ),
      );
    },
  );
}

class _Wardrobe extends StatefulWidget {
  const _Wardrobe({required this.settings, required this.water});
  final SettingsController settings;
  final WaterController water;
  @override
  State<_Wardrobe> createState() => _WardrobeState();
}

class _WardrobeState extends State<_Wardrobe> {
  late final id = widget.settings.theme.id;
  late final worn = widget.settings.settings.accessoryFor(
    id,
    widget.water.earnedBadges,
  );
  late Accessory? selected = worn;
  bool saving = false, failed = false;

  Future<void> apply() async {
    setState(() => saving = true);
    final ok = await widget.settings.equip(selected, widget.water.earnedBadges);
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      saving = false;
      failed = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final tr = l.localeName.startsWith('tr');
    String t(String a, String b) => tr ? a : b;
    String label(Accessory? item) =>
        item == null ? t('Sade', 'None') : t(item.tr, item.en);
    final scene = const {'kurbaga', 'sonbahar'}.contains(id) ? 'klasik' : id;
    final item = selected;
    final earned = widget.water.earnedBadges;
    final locked = item != null && !item.unlocked(earned);
    final badge = item == null ? null : Badges.byId(item.badgeId);
    final duration = Duration(
      milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 350,
    );
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      backgroundColor: const Color(0xfff8fdfd),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 390),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 184,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned.fill(
                      child: Image.asset(
                        'assets/scenes/$scene.png',
                        fit: BoxFit.cover,
                        alignment: Alignment.topCenter,
                      ),
                    ),
                    Positioned(
                      top: 6,
                      child: Image.asset(
                        'assets/caps/${id}_normal.png',
                        width: 144,
                        height: 144,
                      ),
                    ),
                    if (item != null)
                      Positioned(
                        bottom: 6,
                        child: TweenAnimationBuilder<double>(
                          key: ValueKey(item),
                          duration: duration,
                          curve: Curves.easeOutBack,
                          tween: Tween(begin: 0.4, end: 1),
                          builder: (_, v, child) =>
                              Transform.scale(scale: v, child: child),
                          child: CustomPaint(
                            size: const Size(86, 52),
                            painter: AccessoryArt(item),
                          ),
                        ),
                      ),
                    Positioned(
                      top: 10,
                      right: 10,
                      child: IconButton.filledTonal(
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: _ink,
                        ),
                        tooltip: MaterialLocalizations.of(context)
                            .closeButtonTooltip,
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      label(item),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: _ink,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      failed
                          ? t(
                              'Kaydedilemedi. Tekrar dene.',
                              'Save failed. Try again.',
                            )
                          : locked
                          ? badge!.hintOf(l)
                          : badge == null
                          ? t('Aksesuarsız görünüm', 'Without accessories')
                          : badge.titleOf(l),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: _teal,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 16),
                    for (final row in const [
                      [null, Accessory.bow, Accessory.star],
                      [Accessory.leaf, Accessory.heart, Accessory.gem],
                    ])
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            for (final a in row)
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 3,
                                  ),
                                  child: Semantics(
                                    label: label(a),
                                    selected: a == item,
                                    button: true,
                                    child: Material(
                                      color: a == item
                                          ? const Color(0xffd6f7ef)
                                          : const Color(0xffeaf2f6),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                        side: BorderSide(
                                          color: a == item
                                              ? _teal
                                              : Colors.transparent,
                                          width: 2,
                                        ),
                                      ),
                                      clipBehavior: Clip.antiAlias,
                                      child: InkWell(
                                        onTap: saving
                                            ? null
                                            : () => setState(() {
                                                selected = a;
                                                failed = false;
                                              }),
                                        child: SizedBox(
                                          height: 78,
                                          child: Stack(
                                            alignment: Alignment.center,
                                            children: [
                                              if (a == null)
                                                const Icon(
                                                  Icons.block_rounded,
                                                  color: Color(0xff7392a4),
                                                  size: 29,
                                                )
                                              else
                                                CustomPaint(
                                                  size: const Size(64, 40),
                                                  painter: AccessoryArt(a),
                                                ),
                                              if (a == worn ||
                                                  (a != null &&
                                                      !a.unlocked(earned)))
                                                Positioned(
                                                  right: 6,
                                                  top: 5,
                                                  child: Icon(
                                                    a == worn
                                                        ? Icons
                                                              .check_circle_rounded
                                                        : Icons.lock_rounded,
                                                    color: a == worn
                                                        ? _teal
                                                        : _ink,
                                                    size: 15,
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
                          ],
                        ),
                      ),
                    const SizedBox(height: 6),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: _teal,
                        disabledBackgroundColor: const Color(0xffdfebee),
                        disabledForegroundColor: const Color(0xff496475),
                        minimumSize: const Size(0, 50),
                      ),
                      onPressed: locked || saving || item == worn
                          ? null
                          : apply,
                      child: Text(
                        locked
                            ? t('Kilitli', 'Locked')
                            : item == worn
                            ? t('Seçili', 'Selected')
                            : item == null
                            ? t('Çıkar', 'Remove')
                            : t('Tak', 'Equip'),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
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
