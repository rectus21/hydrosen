import 'package:flutter/material.dart';

import '../../domain/occasion.dart';
import '../../l10n/l10n.dart';
import '../settings/settings_controller.dart';
import 'occasion_scene.dart';

const _ink = Color(0xff143452);
const _accent = Color(0xff6045ad);
const _icons = [
  Icons.auto_awesome_rounded,
  Icons.block_rounded,
  Icons.cake_rounded,
  Icons.celebration_rounded,
  Icons.local_florist_rounded,
  Icons.wb_sunny_rounded,
  Icons.eco_rounded,
  Icons.ac_unit_rounded,
];

class OccasionTile extends StatelessWidget {
  const OccasionTile({super.key, required this.settings});
  final SettingsController settings;
  @override
  Widget build(BuildContext context) {
    final tr = context.l10n.localeName.startsWith('tr');
    final mode = settings.settings.occasions.mode;
    return Material(
      color: const Color(0xffefeaff),
      clipBehavior: Clip.antiAlias,
      borderRadius: BorderRadius.circular(22),
      child: ListTile(
        leading: SizedBox(
          width: 54,
          child: Icon(_icons[mode.index], color: _accent, size: 30),
        ),
        title: Text(
          tr ? 'Özel günler' : 'Special days',
          style: const TextStyle(color: _ink, fontWeight: FontWeight.w800),
        ),
        subtitle: Text(
          tr ? mode.tr : mode.en,
          style: const TextStyle(color: _accent),
        ),
        trailing: const Icon(Icons.chevron_right_rounded, color: _accent),
        onTap: () => showDialog<void>(
          context: context,
          useRootNavigator: false,
          builder: (_) => _Picker(settings),
        ),
      ),
    );
  }
}

class _Picker extends StatefulWidget {
  const _Picker(this.settings);
  final SettingsController settings;
  @override
  State<_Picker> createState() => _PickerState();
}

class _PickerState extends State<_Picker> {
  late final initial = widget.settings.settings.occasions;
  late Occasion mode = initial.mode;
  late int birthday = initial.birthday;
  bool saving = false, failed = false;
  Future<void> save() async {
    setState(() => saving = true);
    final ok = await widget.settings.setOccasions(
      OccasionSettings(mode: mode, birthday: birthday),
    );
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context);
      return;
    }
    setState(() {
      failed = true;
      saving = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n.localeName.startsWith('tr');
    String t(String a, String b) => tr ? a : b;
    final id = widget.settings.theme.id;
    final scene = const {'kurbaga', 'sonbahar'}.contains(id) ? 'klasik' : id;
    final now = DateTime.now();
    final event = OccasionSettings(mode: mode, birthday: birthday).on(now);
    final month = birthday ~/ 100;
    final day = birthday % 100;
    final months = tr
        ? const [
            'Ocak',
            'Şubat',
            'Mart',
            'Nisan',
            'Mayıs',
            'Haziran',
            'Temmuz',
            'Ağustos',
            'Eylül',
            'Ekim',
            'Kasım',
            'Aralık',
          ]
        : const [
            'January',
            'February',
            'March',
            'April',
            'May',
            'June',
            'July',
            'August',
            'September',
            'October',
            'November',
            'December',
          ];
    int days(int m) => DateTime.utc(2000, m + 1, 0).day;
    return Dialog(
      insetPadding: const EdgeInsets.all(14),
      backgroundColor: const Color(0xfffcfbff),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 410),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 164,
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
                    if (event != null)
                      Positioned.fill(child: OccasionScene(event)),
                    Positioned(
                      bottom: 6,
                      child: Image.asset(
                        'assets/caps/${id}_normal.png',
                        width: 115,
                        height: 115,
                      ),
                    ),
                    Positioned(
                      right: 6,
                      top: 6,
                      child: IconButton.filledTonal(
                        tooltip: MaterialLocalizations.of(context)
                            .closeButtonTooltip,
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: _ink,
                        ),
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      t('Özel günler', 'Special days'),
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 21,
                        color: _ink,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final item in Occasion.values)
                          ChoiceChip(
                            key: ValueKey(item),
                            label: Text(t(item.tr, item.en)),
                            avatar: Icon(
                              _icons[item.index],
                              size: 17,
                              color: item == mode ? Colors.white : _accent,
                            ),
                            labelStyle: TextStyle(
                              color: item == mode ? Colors.white : _ink,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                            showCheckmark: false,
                            side: BorderSide.none,
                            backgroundColor: const Color(0xffeeeafb),
                            selectedColor: _accent,
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                            selected: item == mode,
                            onSelected: (_) => setState(() => mode = item),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      switch (mode) {
                        Occasion.auto => t(
                          'Doğum gününde, 31 Aralık ve 1 Ocak’ta, ayrıca mart, haziran, eylül ve aralık aylarının ilk günü açılır.',
                          'Appears on your birthday, Dec 31, Jan 1 and the first day of March, June, September and December.',
                        ),
                        Occasion.off => t(
                          'Özel gün efektleri kapalı.',
                          'Special effects are off.',
                        ),
                        _ => t(
                          'Bu sahne her gün görünür. Tarihe göre değişmesi için Otomatik’i seç.',
                          'Shown every day. Select Automatic to follow the calendar.',
                        ),
                      },
                      style: const TextStyle(
                        color: Color(0xff425777),
                        fontSize: 13,
                        height: 1.3,
                      ),
                    ),
                    if (mode == Occasion.auto) ...[
                      const SizedBox(height: 10),
                      if (birthday == 0)
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: _accent,
                          ),
                          onPressed: () => setState(
                            () => birthday = now.month * 100 + now.day,
                          ),
                          icon: const Icon(Icons.cake_outlined),
                          label: Text(
                            t('Doğum günümü ekle', 'Add my birthday'),
                          ),
                        )
                      else ...[
                        Text(
                          t('Doğum günüm', 'My birthday'),
                          style: const TextStyle(
                            color: _ink,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Theme(
                          data: ThemeData.light(),
                          child: Row(
                            children: [
                              Expanded(
                                flex: 2,
                                child: DropdownButton<int>(
                                  isExpanded: true,
                                  value: day,
                                  items: [
                                    for (int d = 1; d <= days(month); d++)
                                      DropdownMenuItem(
                                        value: d,
                                        child: Text('$d'),
                                      ),
                                  ],
                                  onChanged: (d) {
                                    if (d != null) {
                                      setState(
                                        () => birthday = month * 100 + d,
                                      );
                                    }
                                  },
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                flex: 4,
                                child: DropdownButton<int>(
                                  isExpanded: true,
                                  value: month,
                                  items: [
                                    for (int m = 1; m <= 12; m++)
                                      DropdownMenuItem(
                                        value: m,
                                        child: Text(months[m - 1]),
                                      ),
                                  ],
                                  onChanged: (m) {
                                    if (m != null) {
                                      setState(
                                        () => birthday =
                                            m * 100 + day.clamp(1, days(m)),
                                      );
                                    }
                                  },
                                ),
                              ),
                              IconButton(
                                tooltip: t('Tarihi sil', 'Clear date'),
                                icon: const Icon(Icons.delete_outline_rounded),
                                onPressed: () => setState(() => birthday = 0),
                              ),
                            ],
                          ),
                        ),
                        if (birthday == 229)
                          Text(
                            t(
                              'Artık yıl dışında 28 Şubat’ta kutlanır.',
                              'Celebrated on Feb 28 in non-leap years.',
                            ),
                            style: const TextStyle(color: _ink),
                          ),
                      ],
                    ],
                    if (failed)
                      Text(
                        t(
                          'Kaydedilemedi. Tekrar dene.',
                          'Save failed. Try again.',
                        ),
                        style: const TextStyle(color: Colors.red),
                      ),
                    const SizedBox(height: 10),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: _accent,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(0, 48),
                      ),
                      onPressed: saving ? null : save,
                      child: Text(t('Kaydet', 'Save')),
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
