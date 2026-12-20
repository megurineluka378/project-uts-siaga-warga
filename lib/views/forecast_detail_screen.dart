import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../viewmodels/weather_viewmodel.dart';
import '../widgets/status_banner.dart';
import '../widgets/weather_card.dart';

class ForecastDetailScreen extends StatelessWidget {
  const ForecastDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final w = context.watch<WeatherViewModel>();
    final f = w.forecast;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(f?.regionName ?? 'Prakiraan belum tersedia', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 12),
        if (w.errorMessage != null) StatusBanner(w.errorMessage!, kind: BannerKind.warning),
        if (f == null && !w.loading)
          const StatusBanner('Prakiraan belum pernah diunduh. Sambungkan internet untuk memuat data BMKG.'),
        if (f != null)
          for (final day in f.days) ...[
            if (day.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8, bottom: 4),
                child: Text(DateFormat('EEEE, d MMMM yyyy').format(day.first.localTime),
                    style: Theme.of(context).textTheme.titleSmall),
              ),
            for (final e in day)
              Card(
                child: ListTile(
                  leading: Icon(weatherIcon(e.weatherDesc)),
                  title: Text('${DateFormat('HH:mm').format(e.localTime)}  •  ${e.weatherDesc}'),
                  subtitle: Text(
                      'Suhu ${fmt(e.temperature, ' °C')} • Lembap ${fmt(e.humidity, ' %')}\nAngin ${fmt(e.windSpeed, ' km/jam')} ${e.windDir ?? ''} • Awan ${fmt(e.cloudCover, ' %')}'),
                  isThreeLine: true,
                ),
              ),
          ],
        const SizedBox(height: 12),
        const Text('Sumber: BMKG'),
        Text('Analisis: ${f?.analysisDate ?? '-'}'),
        Text('Diambil: ${f == null ? '-' : DateFormat('dd/MM/yyyy HH:mm').format(f.fetchedAt)}'),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: w.loading ? null : () => w.refresh(),
          icon: w.loading
              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.refresh),
          label: const Text('Perbarui sekarang'),
        ),
      ],
    );
  }
}
