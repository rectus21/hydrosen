import 'package:flutter/material.dart';

import '../../app/hydro_sheet.dart';
import '../../domain/weather.dart';
import '../../l10n/l10n.dart';
import '../../services/weather_controller.dart';

class WeatherTile extends StatelessWidget {
  const WeatherTile(this.controller, {super.key});
  final WeatherController controller;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      final tr = context.l10n.localeName.startsWith('tr');
      final city = controller.city;
      final sky = controller.sky;
      final status = controller.loading
          ? (tr ? 'Güncelleniyor…' : 'Updating…')
          : controller.failed
          ? (tr ? 'Bağlantı yok' : 'Unavailable')
          : (tr ? sky?.tr : sky?.en) ?? '';
      return Material(
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        color: const Color(0xffdef5ff),
        child: ListTile(
          key: const ValueKey('weather-tile'),
          leading: const SizedBox(
            width: 54,
            child: Icon(
              Icons.cloud_outlined,
              size: 30,
              color: Color(0xff066483),
            ),
          ),
          title: Text(
            tr ? 'Hava durumu' : 'Weather',
            style: const TextStyle(
              color: Color(0xff143452),
              fontWeight: FontWeight.w800,
            ),
          ),
          subtitle: Text(
            city == null
                ? (tr ? 'Kapalı · Şehir seç' : 'Off · Choose city')
                : '${city.name} · $status',
            style: const TextStyle(color: Color(0xff135979)),
          ),
          trailing: const Icon(
            Icons.chevron_right_rounded,
            color: Color(0xff135979),
          ),
          onTap: () => HydroSheet.show<void>(
            context: context,
            builder: (_) => _WeatherPicker(controller),
          ),
        ),
      );
    },
  );
}

class _WeatherPicker extends StatefulWidget {
  const _WeatherPicker(this.controller);
  final WeatherController controller;
  @override
  State<_WeatherPicker> createState() => _WeatherPickerState();
}

class _WeatherPickerState extends State<_WeatherPicker> {
  final cities = WeatherCity.load();
  String filter = '';
  WeatherCity? choice;
  bool error = false;
  Future<void> save(WeatherCity? value) async {
    final ok = await widget.controller.select(value);
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context);
    } else {
      setState(() => error = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n.localeName.startsWith('tr');
    String t(String a, String b) => tr ? a : b;
    final service = widget.controller;
    final theme = Theme.of(context);
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: ListenableBuilder(
          listenable: service,
          builder: (context, _) => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  t('Canlı hava durumu', 'Live weather'),
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: 10),
                if (service.city case final city?) ...[
                  Text(city.label, style: theme.textTheme.titleMedium),
                  if (service.failed)
                    Text(
                      t(
                        'Hava bilgisi alınamadı. Normal arka plan kullanılıyor.',
                        'Weather unavailable. Using the regular background.',
                      ),
                    ),
                  Wrap(
                    spacing: 10,
                    children: [
                      if (service.failed)
                        TextButton(
                          onPressed: service.loading ? null : service.refresh,
                          child: Text(context.l10n.startupErrorRetry),
                        ),
                      TextButton.icon(
                        key: const ValueKey('weather-off'),
                        onPressed: service.saving ? null : () => save(null),
                        icon: const Icon(Icons.power_settings_new),
                        label: Text(
                          t(
                            'Kapat ve şehri kaldır',
                            'Turn off and remove city',
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                Text(
                  t(
                    'GPS kullanılmaz. Açarsan uygulama ön plandayken seçtiğin şehir merkezinin koordinatları Open-Meteo’ya gönderilir. Servis IP adresini görebilir. Su kayıtların paylaşılmaz.',
                    'No GPS. When enabled, the app sends the selected city centre coordinates to Open-Meteo while in the foreground. The provider can see your IP address. Drink logs stay private.',
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  key: const ValueKey('weather-search'),
                  autocorrect: false,
                  enableSuggestions: false,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    labelText: t('Şehir ara', 'Search cities'),
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: (q) => setState(() {
                    filter = WeatherCity.normalize(q);
                    choice = null;
                  }),
                ),
                FutureBuilder<List<WeatherCity>>(
                  future: cities,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Text(
                        t('Şehirler yüklenemedi.', 'Could not load cities.'),
                      );
                    }
                    if (!snapshot.hasData) {
                      return const LinearProgressIndicator();
                    }
                    final results = snapshot.data!
                        .where((c) => c.key.contains(filter))
                        .toList();
                    if (results.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          t('Listede bu şehir yok.', 'No matching city.'),
                        ),
                      );
                    }
                    return SizedBox(
                      height: 186,
                      child: ListView.builder(
                        key: ValueKey(filter),
                        itemCount: results.length,
                        itemBuilder: (context, i) {
                          final item = results[i];
                          return ListTile(
                            title: Text(item.label),
                            selected: item == choice,
                            trailing: item == choice
                                ? const Icon(Icons.check_circle)
                                : null,
                            onTap: () {
                              FocusScope.of(context).unfocus();
                              setState(() => choice = item);
                            },
                          );
                        },
                      ),
                    );
                  },
                ),
                if (error)
                  Text(
                    t(
                      'Tercihin kaydedilemedi. Tekrar dene.',
                      'Could not save your choice. Try again.',
                    ),
                  ),
                FilledButton(
                  key: const ValueKey('weather-enable'),
                  onPressed: choice == null || service.saving
                      ? null
                      : () => save(choice),
                  child: Text(
                    choice == null
                        ? t('Şehir seç', 'Choose a city')
                        : t(
                            '${choice!.name} için aç',
                            'Enable for ${choice!.name}',
                          ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  t(
                    'Hava verisi © Open-Meteo · open-meteo.com\nŞehirler © GeoNames · geonames.org · CC BY 4.0',
                    'Weather © Open-Meteo · open-meteo.com\nCities © GeoNames · geonames.org · CC BY 4.0',
                  ),
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
