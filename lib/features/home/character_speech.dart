import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/weather.dart';
import '../../l10n/l10n.dart';
import '../thermos/thermos_theme.dart';

enum SpeechCue {
  morning,
  hello,
  night,
  breakTime,
  hot,
  rain,
  snow,
  close,
  goal,
  sip,
}

bool isNight(DateTime now) => now.hour < 6 || now.hour >= 21;

SpeechCue speechCue({
  required DateTime now,
  required DateTime? last,
  required int total,
  required int goal,
  required int glass,
  double? temperature,
  SkyWeather? weather,
  bool drank = false,
}) {
  final night = isNight(now);
  if (total >= goal) return SpeechCue.goal;
  if (total > 0 && goal - total <= glass) return SpeechCue.close;
  if (drank) return SpeechCue.sip;
  // Gece su içmeye çağrılmaz; iyi geceler selamı öncelikli.
  if (!night &&
      last != null &&
      now.difference(last) >= const Duration(hours: 2)) {
    return SpeechCue.breakTime;
  }
  if (!night && temperature != null && temperature >= 30) return SpeechCue.hot;
  if (weather == SkyWeather.snow) return SpeechCue.snow;
  if (weather == SkyWeather.rain || weather == SkyWeather.storm) {
    return SpeechCue.rain;
  }
  if (night) return SpeechCue.night;
  return now.hour < 12 ? SpeechCue.morning : SpeechCue.hello;
}

const voices = <String, (String, String)>{
  'klasik': ('Şıp şıp!', 'Drip drop!'),
  'panda': ('Bambu molası!', 'Bamboo break!'),
  'kopek': ('Hav hav!', 'Woof woof!'),
  'kedi': ('Miyav!', 'Meow!'),
  'pofuduk': ('Mırrr…', 'Purr…'),
  'tilki': ('Bir fikrim var!', 'Clever idea!'),
  'astronot': ('Merkez, tamam!', 'Roger that!'),
  'futbol': ('Pas sende!', 'Your pass!'),
  'basketbol': ('Potaya hazırız!', 'Ready to shoot!'),
  'voleybol': ('Servis sende!', 'Your serve!'),
  'tavsan': ('Hop hop!', 'Hoppity hop!'),
  'yesilelma': ('Kıtır kıtır!', 'Crunch crunch!'),
  'limon': ('Ekşi bir öpücük!', 'Zesty kisses!'),
  'cilek': ('Hey, tatlım!', 'Hey, sweetie!'),
  'kamp': ('Selam, doğa dostu!', 'Hey, camper!'),
  'ejderha': ('Alevler hazır!', 'Fire up!'),
  'karaejderha': ('Közler parlıyor!', 'Embers glow!'),
  'maviejderha': ('Buz nefesi!', 'Frost breath!'),
  'robot': ('Bip bop!', 'Beep boop!'),
  'korsan': ('Hey, kaptan!', 'Ahoy, captain!'),
  'tekboynuz': ('Işılda!', 'Sparkle!'),
  'yarisarabasi': ('Vınnn!', 'Vroom!'),
  'balina': ('Fısss!', 'Whoosh!'),
  'ahtapot': ('Sekiz kol hazır!', 'Eight arms ready!'),
  'okyanus': ('Dalga geliyor!', 'Wave incoming!'),
  'fil': ('Hortum hazır!', 'Trunk ready!'),
  'geyik': ('Orman sesleniyor!', 'The forest calls!'),
  'inek': ('Mööö!', 'Mooo!'),
  'kurt': ('Auuu!', 'Awooo!'),
  'koyun': ('Meee!', 'Baaa!'),
  'penguen': ('Buzda kayalım!', 'Slide with me!'),
  'sincap': ('Fındık molası!', 'Nut break!'),
  'susamuru': ('Şap şap!', 'Splish splash!'),
  'fok': ('Yüzgeç çak!', 'Flipper five!'),
  'ayi': ('Bal gibi!', 'Sweet as honey!'),
  'baykus': ('Hu huu!', 'Hoot hoot!'),
  'koala': ('Kocaman sarıldım!', 'Big koala hug!'),
  'kaktus': ('Dikenler havada!', 'Spikes up!'),
  'kaplan': ('Gırrr!', 'Grrr!'),
  'altinkral': ('Krala bir yudum!', 'A sip for the king!'),
  'bengal': ('Ormanda su molası!', 'Water break in the jungle!'),
  'kutupkurdu': ('Kuzeyden bir yudum!', 'A sip from the north!'),
  'demirboga': ('Gücünü tazele!', 'Reclaim your strength!'),
  'korates': ('Sıcacık bir selam!', 'A warm hello!'),
  'aslan': ('Kükreyelim!', 'Roar with me!'),
  'kardanadam': ('Buz gibiyim!', 'Frosty here!'),
  'karpuz': ('Serin bir dilim!', 'A cool slice!'),
  'dondurma': ('Erimeden geldim!', 'Still frosty!'),
  'avokado': ('Yeşil güç!', 'Green power!'),
  'civciv': ('Cik cik!', 'Chirp chirp!'),
  'bulut': ('Puf puf!', 'Poof poof!'),
  'gece': ('Yıldızım!', 'My little star!'),
  'rakun': ('Pati çak!', 'Paw five!'),
  'kirpi': ('Minik adımlarla!', 'Tiny steps!'),
  'deve': ('Vaha göründü!', 'Oasis ahead!'),
  'zurafa': ('Yukarıdan selam!', 'Hi from up here!'),
  'maymun': ('Dalına tutun!', 'Hang on tight!'),
  'sihirbaz': ('Abrakadabra!', 'Abracadabra!'),
  'boga': ('Tam güç!', 'Full power!'),
};

// Su içmeye çağıran selamların hedeften sonra ve gece kullanılan karşılığı.
const _calmVoices = <String, (String, String)>{
  'altinkral': ('Kraldan selam!', 'Royal greetings!'),
  'bengal': ('Ormandan selam!', 'Hello from the jungle!'),
  'kutupkurdu': ('Kuzeyden selam!', 'Hello from the north!'),
};

// Selamın alttaki satırı tekrarladığı durumlar.
const _cueVoices = <(String, SpeechCue), (String, String)>{
  ('panda', SpeechCue.breakTime): ('Bambu keyfi!', 'Bamboo time!'),
  ('sincap', SpeechCue.breakTime): ('Fındık keyfi!', 'Nutty hello!'),
  ('bengal', SpeechCue.breakTime): ('Ormandan selam!', 'Hello from the jungle!'),
  ('karpuz', SpeechCue.hot): ('Kıpkırmızı bir dilim!', 'A juicy slice!'),
  ('ayi', SpeechCue.night): ('Bal gibi!', 'Honey hugs!'),
};

String speechLine(String id, SpeechCue cue, bool tr, {bool night = false}) {
  final calm = night || cue == SpeechCue.goal || cue == SpeechCue.night;
  final voice =
      _cueVoices[(id, cue)] ??
      (calm ? _calmVoices[id] : null) ??
      voices[id] ??
      voices['klasik']!;
  final line = switch (cue) {
    SpeechCue.morning => ('Günaydın!', 'Good morning!'),
    SpeechCue.hello => ('Seni görmek güzel!', 'Good to see you!'),
    SpeechCue.night => ('İyi geceler!', 'Sweet dreams!'),
    SpeechCue.breakTime => ('Su molası verelim mi?', 'Water break?'),
    SpeechCue.hot => ('Biraz serinleyelim mi?', 'Let’s cool down!'),
    SpeechCue.rain => ('Yağmuru dinleyelim.', 'Listen to the rain.'),
    SpeechCue.snow => ('Kar yağıyor!', 'It’s snowing!'),
    SpeechCue.close => ('Hedefe az kaldı!', 'Almost there!'),
    SpeechCue.goal => ('Başardık!', 'We did it!'),
    SpeechCue.sip => ('Oh, ne güzel geldi!', 'Ah, refreshing!'),
  };
  return tr ? '${voice.$1}\n${line.$1}' : '${voice.$2}\n${line.$2}';
}

/// Shared across tab changes, scoped to this app session.
class SpeechMemory {
  DateTime? shown;
  String? character;
  SpeechCue? cue;
  bool allows(DateTime now, String id, SpeechCue next) {
    if (shown == null || id != character) return true;
    if (next != cue && (next == SpeechCue.goal || next == SpeechCue.close)) {
      return true;
    }
    return now.difference(shown!) >= const Duration(minutes: 30);
  }
}

class CharacterSpeech extends StatefulWidget {
  const CharacterSpeech({
    super.key,
    required this.memory,
    required this.theme,
    required this.total,
    required this.goal,
    required this.glass,
    required this.last,
    required this.blocked,
    required this.intro,
    this.weather,
    this.temperature,
    this.now = DateTime.now,
  });
  final SpeechMemory memory;
  final ThermosTheme theme;
  final int total, goal, glass;
  final DateTime? last;
  final bool blocked;
  final ValueNotifier<double?> intro;
  final SkyWeather? weather;
  final double? temperature;

  /// Saat; testlerde sahte olabilir.
  final DateTime Function() now;
  @override
  State<CharacterSpeech> createState() => _SpeechState();
}

class _SpeechState extends State<CharacterSpeech> with WidgetsBindingObserver {
  Timer? timer;
  SpeechCue? cue;
  bool night = false;
  bool drank = false;
  bool active = true;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _schedule();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    active = state == AppLifecycleState.resumed;
    timer?.cancel();
    if (active) {
      _schedule();
    } else {
      setState(() {
        cue = null;
        drank = false;
      });
    }
  }

  @override
  void didUpdateWidget(CharacterSpeech old) {
    super.didUpdateWidget(old);
    if (old.total != widget.total ||
        old.theme.id != widget.theme.id ||
        old.goal != widget.goal ||
        old.blocked != widget.blocked) {
      if (old.total != widget.total) drank = widget.total > old.total;
      cue = null;
      _schedule();
    }
  }

  void _schedule() {
    timer?.cancel();
    if (!active || widget.blocked) return;
    timer = Timer(const Duration(milliseconds: 850), _show);
  }

  void _show() {
    if (widget.intro.value != null) {
      _schedule();
      return;
    }
    if (ModalRoute.of(context)?.isCurrent == false) {
      // Pencere açık: mesajı düşürmeden biraz sonra yeniden dene.
      timer = Timer(const Duration(seconds: 3), _show);
      return;
    }
    final now = widget.now();
    final next = speechCue(
      now: now,
      last: widget.last,
      total: widget.total,
      goal: widget.goal,
      glass: widget.glass,
      temperature: widget.temperature,
      weather: widget.weather,
      drank: drank,
    );
    drank = false;
    final memory = widget.memory;
    if (!memory.allows(now, widget.theme.id, next)) {
      if (next == SpeechCue.breakTime) {
        // Mola vakti bekleme süresine denk geldi: süre dolunca göster.
        final end = memory.shown!.add(const Duration(minutes: 30));
        timer = Timer(end.difference(now), _show);
      } else {
        _waitForBreak();
      }
      return;
    }
    memory
      ..character = widget.theme.id
      ..shown = now
      ..cue = next;
    setState(() {
      cue = next;
      night = isNight(now);
    });
    timer = Timer(const Duration(seconds: 5), () {
      setState(() => cue = null);
      _waitForBreak();
    });
  }

  void _waitForBreak() {
    final last = widget.last;
    if (last == null || widget.total >= widget.goal - widget.glass) return;
    final wait = last.add(const Duration(hours: 2)).difference(widget.now());
    if (!wait.isNegative && wait > Duration.zero) timer = Timer(wait, _show);
  }

  @override
  void dispose() {
    timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Büyük yazı ayarında balon küçülmek yerine satır kırıp aşağı büyür;
  /// yalnız sözcük ya da yükseklik sığmazsa ölçeklenir.
  Widget _fit(String line, TextStyle style, Widget bubble) {
    final scaler = MediaQuery.textScalerOf(context);
    if (scaler.scale(14) <= 14) {
      return FittedBox(fit: BoxFit.scaleDown, child: bubble);
    }
    final painter = TextPainter(
      text: TextSpan(
        text: line,
        style: DefaultTextStyle.of(context).style.merge(style),
      ),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
    )..layout();
    final word = painter.minIntrinsicWidth.ceilToDouble() + 34;
    painter.dispose();
    return LayoutBuilder(
      builder: (context, box) => ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * .28,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: math.max(box.maxWidth, word),
            ),
            child: bubble,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.theme.deepWater;
    final current = cue;
    final reduce = MediaQuery.disableAnimationsOf(context);
    final tr = context.l10n.localeName.startsWith('tr');
    final style = TextStyle(
      fontSize: 14,
      height: 1.15,
      fontWeight: FontWeight.w800,
      color: Color.lerp(const Color(0xff112337), color, .32),
    );
    final line = current == null
        ? ''
        : speechLine(widget.theme.id, current, tr, night: night);
    return IgnorePointer(
      child: AnimatedSwitcher(
        duration: reduce ? Duration.zero : const Duration(milliseconds: 240),
        switchInCurve: Curves.easeOutCubic,
        transitionBuilder: (child, anim) => FadeTransition(
          opacity: anim,
          child: ScaleTransition(
            scale: Tween(begin: .9, end: 1.0).animate(anim),
            alignment: Alignment.bottomCenter,
            child: child,
          ),
        ),
        child: current == null
            ? null
            : Semantics(
                liveRegion: true,
                key: ValueKey(current),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: _fit(
                    line,
                    style,
                    Stack(
                      alignment: Alignment.bottomCenter,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(bottom: 5),
                          child: Container(
                            key: const ValueKey('character-speech'),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 15,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: Color.lerp(Colors.white, color, .035),
                              border: Border.all(
                                color: Colors.white,
                                width: 1.4,
                              ),
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: color.withValues(alpha: .18),
                                  blurRadius: 10,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Text(
                              line,
                              textAlign: TextAlign.center,
                              style: style,
                            ),
                          ),
                        ),
                        Transform.rotate(
                          angle: .785398,
                          child: ColoredBox(
                            color: Color.lerp(Colors.white, color, .035)!,
                            child: const SizedBox.square(dimension: 11),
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
