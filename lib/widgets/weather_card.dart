import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../models/forecast.dart';

String fmt(num? v, String unit) => v == null ? '--' : '$v$unit';

IconData weatherIcon(String desc) {
  final d = desc.toLowerCase();
  if (d.contains('petir')) return Icons.thunderstorm;
  if (d.contains('hujan')) return Icons.grain;
  if (d.contains('kabut') || d.contains('asap')) return Icons.foggy;
  if (d.contains('cerah') && !d.contains('berawan')) return Icons.wb_sunny;
  return Icons.cloud;
}

class WeatherCard extends StatelessWidget {
  final ForecastEntry entry;
  const WeatherCard(this.entry, {super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Row(
      children: [
        Icon(weatherIcon(entry.weatherDesc), size: 48),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(entry.weatherDesc, style: t.titleLarge),
              Text(DateFormat('EEE, d MMM HH:mm').format(entry.localTime), style: t.bodySmall),
              const SizedBox(height: 4),
              Text(
                'Suhu ${fmt(entry.temperature, ' °C')}  •  Lembap ${fmt(entry.humidity, ' %')}  •  Angin ${fmt(entry.windSpeed, ' km/jam')}',
              ),
            ],
          ),
        ),
      ],
    );
  }
}
