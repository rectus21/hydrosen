import 'package:hydrosen/domain/weather.dart';
// flutter run -d chrome -t tool/iphone_preview.dart
import 'package:hydrosen/domain/occasion.dart';

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:hydrosen/app/app.dart';
import 'package:hydrosen/features/home/records_section.dart';
import 'package:hydrosen/app/brand_motion.dart';
import 'package:hydrosen/app/scene_light.dart';
import 'package:hydrosen/app/font_setup.dart';
import 'package:hydrosen/data/settings_repository.dart';
import 'package:hydrosen/data/streak_repository.dart';
import 'package:hydrosen/domain/streak.dart';
import 'package:hydrosen/domain/badges.dart';
import 'package:hydrosen/data/water_repository.dart';
import 'package:hydrosen/domain/app_language.dart';
import 'package:hydrosen/domain/app_settings.dart';
import 'package:hydrosen/domain/water_entry.dart';
import 'package:hydrosen/features/badges/badge_medallion.dart';
import 'package:hydrosen/features/thermos/celebrations/fx_sprites.dart';
import 'package:hydrosen/features/thermos/device_tilt.dart';
import 'package:hydrosen/features/thermos/illustrated_artwork.dart';
import 'package:hydrosen/features/thermos/thermos_theme.dart';
import 'package:hydrosen/features/thermos/wolf_artwork.dart';
import 'package:sensors_plus/sensors_plus.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  setUpBundledFonts();
  runApp(
    MaterialApp(
      title: 'HydroSen • iPhone önizlemesi',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.cyan,
          brightness: Brightness.dark,
        ),
      ),
      home: const Preview(),
    ),
  );
}

class Preview extends StatefulWidget {
  const Preview({super.key, this.query});
  final Map<String, String>? query;
  @override
  State<Preview> createState() => _PreviewState();
}

class _PreviewState extends State<Preview> {
  double angle = 0;
  late final query = widget.query ?? Uri.base.queryParameters;
  late double hour = query['panda'] == '2' || query['night'] == '1' ? 23 : 13;
  late final settings = _PreviewSettings(
    ThermosTheme.byId(query['theme'] ?? 'panda'),
    () {
      if (mounted) setState(() {});
    },
    shape: query['shape'] == 'slim' ? ThermosShape.slim : ThermosShape.chubby,
    styled: styleDemo,
    occasion: Occasion.decode(query['event']),
  );
  bool? motion;
  late final bool styleDemo = query['style'] == '1';
  late final badges = BadgeArt.load();
  late final bool welcome = query['welcome'] == '1';
  late final bool moodDemo = query['mood'] == '1';
  late final bool rewardsDemo = query['rewards'] == '1';
  late final bool goalDemo =
      moodDemo ||
      query.containsKey('theme') ||
      const {'1', '2'}.contains(query['panda']);
  final themes = [...ThermosTheme.all]
    ..sort((a, b) => a.name.compareTo(b.name));
  static const demoMl = [2100, 1500, 2250, 1200, 2000, 1800, 2400, 950, 1750];
  late final bool missions = query['missions'] == '1';
  late final bool weekly = query['weekly'] == '1';
  late bool showingWeek = weekly;
  WeekReport demoWeek() {
    final now = DateTime.now();
    final monday = DateUtils.addDaysToDate(now, 1 - now.weekday - 7);
    return WeekReport(
      monday,
      {
        for (int i = 1; i <= 60; i++)
          DateUtils.addDaysToDate(now, -i): demoMl[i % demoMl.length],
      },
      2000,
      now,
    );
  }

  late Widget app = sampleApp();

  Stream<AccelerometerEvent> samples() =>
      Stream.periodic(const Duration(milliseconds: 50), (_) {
        final a = angle * math.pi / 180;
        return AccelerometerEvent(
          -9.81 * math.sin(a),
          9.81 * math.cos(a),
          0,
          DateTime.now(),
        );
      });

  InMemoryStreakRepository _demoStreak() {
    final today = dayOf(DateTime.now());
    if (rewardsDemo || styleDemo) {
      final days = [
        for (var i = styleDemo ? 8 : 6; i > 0; i--)
          DateUtils.addDaysToDate(today, -i),
      ];
      final badges = {
        Badges.firstEntryId: days.first,
        Badges.firstGoalId: days.first,
        's3': days[2],
        if (styleDemo) 's7': days[6],
      };
      return InMemoryStreakRepository(
        StreakData(
          start: days.first,
          through: days.last,
          goalDays: days.toSet(),
          best: days.length,
          badges: badges,
          celebrated: badges.keys.toSet(),
        ),
      );
    }
    return InMemoryStreakRepository(
      StreakData(
        start: today,
        through: prevDay(today),
        badges: {Badges.firstEntryId: today},
        celebrated: const {Badges.firstEntryId},
      ),
    );
  }

  Widget sampleApp() {
    final sample = MotionSource(
      samples: samples,
      child: HydroSenApp(
        weatherDemo: SkyWeather.values
            .where((w) => w.name == query['weather'])
            .firstOrNull,
        key: UniqueKey(),
        showWelcome: welcome,
        settingsRepository: settings,
        streakRepository:
            goalDemo || rewardsDemo || styleDemo || query['habits'] == '1'
            ? _demoStreak()
            : null,
        repository: InMemoryWaterRepository([
          if (query['overview'] == '1') ...[
            for (int day = 1; day <= 7; day++)
              for (int hour = 0; hour < 24; hour += 4)
                WaterEntry(
                  id: day * 100 + hour,
                  amountMl: 150 + day * 15,
                  time: DateTime(
                    DateTime.now().year,
                    DateTime.now().month,
                    DateTime.now().day - day,
                    hour,
                  ),
                ),
            for (int i = 0; i < 4; i++)
              WaterEntry(
                id: 10 + i,
                amountMl: [300, 400, 250, 400][i],
                time: DateTime.now().subtract(
                  Duration(
                    minutes:
                        (DateTime.now().hour * 60 + DateTime.now().minute) *
                        (3 - i) ~/
                        4,
                  ),
                ),
              ),
          ] else if (query['habits'] == '1')
            for (var day = 1; day <= 8; day++)
              for (final minute in [490, 555, 620, 750, 845, 940, 1110, 1190])
                WaterEntry(
                  id: day * 2000 + minute,
                  amountMl: 175,
                  time: DateUtils.addDaysToDate(
                    DateTime.now(),
                    -day,
                  ).add(Duration(minutes: minute)),
                )
          else if (rewardsDemo || styleDemo)
            for (var i = 1; i <= (styleDemo ? 8 : 6); i++)
              WaterEntry(
                id: 10 + i,
                amountMl: 2000,
                time: DateUtils.addDaysToDate(DateTime.now(), -i),
              )
          else if (query['stats'] == '1' || weekly)
            for (var i = 1; i <= 60; i++)
              WaterEntry(
                id: 100 + i,
                amountMl: demoMl[i % demoMl.length],
                time: DateUtils.addDaysToDate(
                  DateTime.now(),
                  -i,
                ).add(const Duration(hours: 12)),
              ),
          if (!moodDemo && !welcome && query['overview'] != '1')
            WaterEntry(
              id: 1,
              amountMl: query['jade'] == '1'
                  ? 1200
                  : missions
                  ? 1600
                  : goalDemo || rewardsDemo
                  ? 1800
                  : 800,
              time: missions && DateTime.now().hour >= 1
                  ? DateTime.now().subtract(const Duration(hours: 1))
                  : DateTime.now(),
            ),
        ]),
        prepareTheme: (id) async {
          await Future.wait([
            badges,
            if (id == 'kurt')
              WolfArtwork.load()
            else
              IllustratedArtwork.loadTheme(id),
            FxSprites.loadTheme(id),
          ]);
        },
      ),
    );

    return welcome || query['launch'] == '1'
        ? HydroLaunch(key: UniqueKey(), child: sample)
        : sample;
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final enabled = motion ?? !media.disableAnimations;
    final wide = media.size.width >= 760;
    const safe = EdgeInsets.only(top: 59, bottom: 34);
    const white = Color(0xFFE5F7FF);
    final phone = FittedBox(
      fit: BoxFit.contain,
      child: Container(
        width: 417,
        height: 876,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.black,
          border: Border.all(color: const Color(0xff91aab9), width: 2),
          borderRadius: BorderRadius.circular(63),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(53),
          child: Stack(
            fit: StackFit.expand,
            children: [
              MediaQuery(
                data: media.copyWith(
                  size: const Size(393, 852),
                  padding: safe,
                  viewPadding: safe,
                  disableAnimations: !enabled,
                ),
                child: showingWeek
                    ? WeeklyReview(
                        report: demoWeek(),
                        onClose: () => setState(() => showingWeek = false),
                      )
                    : SceneLight(hour: hour, child: app),
              ),
              Positioned(
                top: 11,
                left: 0,
                right: 0,
                child: IgnorePointer(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      const SizedBox(
                        width: 72,
                        child: Center(
                          child: Text(
                            '9:41',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              shadows: [Shadow(blurRadius: 6)],
                            ),
                          ),
                        ),
                      ),
                      Container(
                        width: 122,
                        height: 37,
                        decoration: BoxDecoration(
                          color: Colors.black,
                          borderRadius: BorderRadius.circular(22),
                        ),
                      ),
                      const SizedBox(
                        width: 72,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Icon(Icons.signal_cellular_alt, size: 19),
                            Icon(Icons.wifi, size: 18),
                            RotatedBox(
                              quarterTurns: 1,
                              child: Icon(Icons.battery_full, size: 21),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                bottom: 9,
                left: 130,
                right: 130,
                child: IgnorePointer(
                  child: Container(
                    height: 5,
                    decoration: BoxDecoration(
                      color: white,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    final panel = SizedBox(
      width: wide ? 286 : 380,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (wide) ...[
            const Text(
              'HydroSen',
              style: TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.bold,
                color: white,
              ),
            ),
            const Text(
              'iPhone 15  ·  393 × 852  ·  Web',
              style: TextStyle(color: Color(0xff89d9ef)),
            ),
            const SizedBox(height: 28),
            Text(
              query['jade'] == '1'
                  ? 'Karakter seçip cama işlenen motifleri ve metal halkaları incele. Termosu yana sürükleyerek ışığı değiştir. “İç” düğmesine dokununca camda yükselen parıltıyı izle.'
                  : query['talk'] == '1'
                  ? 'Karakter birkaç saniye konuşur. Yeni bir karakter seçerek farklı bir sesleniş görebilirsin. 200 ml ekle ve kutlamadan sonra tekrar bak.'
                  : query.containsKey('weather')
                  ? 'Örnek hava efekti gösteriliyor. Canlı hava durumu için Profil → Hava durumu bölümünden şehir seç. GPS kullanılmaz.'
                  : query['idle'] == '1'
                  ? 'Karakteri seç ve birkaç saniye dokunmadan izle. İlk hareketten sonra başka bir tepki için bekleyebilir veya karakteri değiştirebilirsin.'
                  : query['overview'] == '1'
                  ? 'Günlük özeti görmek için telefonun sol üstündeki 1350 ml alanına dokun. Kayıtlar sekmesinde geçmiş bir haftaya geçip Bugün düğmesini deneyebilirsin.'
                  : query.containsKey('event')
                  ? 'Profil → Özel günler bölümünden diğer sahneleri dene. Kaydet ve Günlük sekmesine dön.'
                  : query['habits'] == '1'
                  ? 'Hatırlatıcı sekmesinde Akıllı aralık seçeneğini aç. Sekiz günlük örnek kayıtlarla planı inceleyebilirsin. Bildirimleri açman gerekmez.'
                  : query['play'] == '1'
                  ? 'Karaktere dokun. Başını yatay okşa veya gövdesinde hızlıca sağa, sola ve tekrar sağa sürükle. Fareyle denerken sol tuşu basılı tut.'
                  : styleDemo
                  ? "Profil → Aksesuarlar bölümünden dört aksesuarı takabilir, buz kristalini deneyebilirsin."
                  : missions
                  ? 'Sol üstteki yıldıza dokun. Termosa dönüp +2 bardak ekle, ardından görevlerini tekrar aç.'
                  : weekly
                  ? 'Son tamamlanan haftanın örnek özeti. Bir güne dokunarak miktarı gör. Tekrar oynatmak için sağ üstteki oka dokun.'
                  : welcome
                  ? 'Günlük hedefini ve su içme sıklığını belirle. Sonra karakterini seç.'
                  : moodDemo
                  ? '“+2 bardak” ile 400 ml ekle. Yudumdan sonra ifade 3 saniye kalır. Hedefe ulaşınca sevinç devam eder.'
                  : goalDemo
                  ? 'Karakteri ve saati seç, sonra “İç” düğmesine dokun. Her seçimde 1800 ml ile başlarsın.'
                  : 'Gündüz yaprakları ve bulutları izle. Kayan yıldızlar için Gece’yi seç.',
              style: TextStyle(color: white, height: 1.5, fontSize: 16),
            ),
            const SizedBox(height: 24),
          ],
          if (goalDemo) ...[
            DropdownButtonFormField<ThermosTheme>(
              initialValue: settings.current.theme,
              isExpanded: true,
              menuMaxHeight: 320,
              dropdownColor: const Color(0xff173846),
              decoration: const InputDecoration(
                labelText: 'Karakter',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              items: [
                for (final theme in themes)
                  DropdownMenuItem(value: theme, child: Text(theme.name)),
              ],
              onChanged: (value) {
                if (value == null) return;
                settings.current = settings.current.copyWith(theme: value);
                reset();
              },
            ),
            const SizedBox(height: 12),
          ],
          Center(
            child: SegmentedButton<double>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: 13, label: Text('Gündüz')),
                ButtonSegment(value: 19, label: Text('Akşam')),
                ButtonSegment(value: 23, label: Text('Gece')),
              ],
              selected: {hour},
              onSelectionChanged: (values) => setState(() {
                hour = values.first;
                if (goalDemo && !moodDemo) app = sampleApp();
              }),
            ),
          ),
          if (wide) const SizedBox(height: 16),
          Row(
            children: [
              Text(
                'Eğim  ${angle.round()}°',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: white,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => setState(() => angle = 0),
                child: const Text('Düz tut'),
              ),
              if (!wide)
                IconButton(
                  tooltip: 'Başa dön',
                  onPressed: reset,
                  icon: const Icon(Icons.restart_alt),
                ),
              if (!wide) Switch(value: enabled, onChanged: toggle),
            ],
          ),
          Slider(
            min: -16,
            max: 16,
            divisions: 32,
            value: angle,
            onChanged: enabled ? (v) => setState(() => angle = v) : null,
          ),
          if (wide) ...[
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Hareketler'),
              value: enabled,
              onChanged: toggle,
            ),
            const Divider(height: 36),
            OutlinedButton.icon(
              onPressed: reset,
              icon: const Icon(Icons.restart_alt),
              label: Text(
                missions
                    ? 'Görevleri yeniden başlat'
                    : weekly
                    ? 'Haftalık özete dön'
                    : welcome
                    ? 'Tanıtımı yeniden başlat'
                    : moodDemo
                    ? '0 ml ile yeniden başla'
                    : goalDemo
                    ? (query['jade'] == '1'
                          ? '1200 ml ile yeniden başla'
                          : '1800 ml ile yeniden başla')
                    : '800 ml ile yeniden başla',
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Deneme kayıtları sayfa yenilenince silinir.',
              style: TextStyle(color: Color(0xff9ebbc9), fontSize: 13),
            ),
          ],
        ],
      ),
    );
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(-.35, -.3),
            radius: 1,
            colors: [Color(0xff1d4353), Color(0xff081521)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(wide ? 24 : 6),
              child: wide
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(child: phone),
                        const SizedBox(width: 52),
                        SingleChildScrollView(child: panel),
                      ],
                    )
                  : Column(
                      children: [
                        Expanded(child: phone),
                        panel,
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }

  void reset() => setState(() {
    angle = 0;
    showingWeek = weekly;
    app = sampleApp();
  });
  void toggle(bool value) => setState(() {
    motion = value;
    angle = 0;
  });
}

// The phone's Theme tab and the preview controls share one selection.
// Recreating the demo water log must not reload the character from the URL.
class _PreviewSettings implements SettingsRepository {
  _PreviewSettings(
    ThermosTheme theme,
    this.onThemeChanged, {
    ThermosShape shape = ThermosShape.chubby,
    bool styled = false,
    Occasion occasion = Occasion.auto,
  }) : current = AppSettings(
         shape: shape,
         occasions: OccasionSettings(mode: occasion),
         accessories: styled ? {theme.id: 'bow'} : const {},
         theme: theme,
         language: AppLanguage.tr,
       );

  AppSettings current;
  final VoidCallback onThemeChanged;

  @override
  Future<AppSettings> load() async => current;

  @override
  Future<void> save(AppSettings settings) async {
    final changed = current.theme != settings.theme;
    current = settings;
    if (changed) onThemeChanged();
  }
}
