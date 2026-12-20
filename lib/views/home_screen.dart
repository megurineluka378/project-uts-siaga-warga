import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../viewmodels/checklist_viewmodel.dart';
import '../viewmodels/region_viewmodel.dart';
import '../viewmodels/weather_viewmodel.dart';
import '../widgets/status_banner.dart';
import '../widgets/weather_card.dart';

class HomeScreen extends StatelessWidget {
  final void Function(int tab) goToTab;
  const HomeScreen({super.key, required this.goToTab});

  @override
  Widget build(BuildContext context) {
    final region = context.watch<RegionViewModel>().selected;
    final w = context.watch<WeatherViewModel>();
    final c = context.watch<ChecklistViewModel>();
    final f = w.forecast;
    final cur = f?.current;

    return RefreshIndicator(
      onRefresh: () => w.refresh(),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Wilayah: ${region?.name ?? '-'}', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(f == null
              ? 'Data terakhir: belum ada'
              : 'Data terakhir: ${DateFormat('dd/MM/yyyy HH:mm').format(f.fetchedAt)}  •  Sumber: BMKG'),
          const SizedBox(height: 12),
          if (w.errorMessage != null) StatusBanner(w.errorMessage!, kind: BannerKind.warning),
          if (w.errorMessage == null && w.infoMessage != null) StatusBanner(w.infoMessage!),
          if (w.isStale)
            const StatusBanner('Data tersimpan sudah lama. Periksa informasi resmi sebelum mengambil keputusan.',
                kind: BannerKind.warning),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('PRAKIRAAN TERDEKAT', style: Theme.of(context).textTheme.labelLarge),
                  const SizedBox(height: 12),
                  if (cur != null)
                    WeatherCard(cur)
                  else if (w.loading)
                    const Center(child: CircularProgressIndicator())
                  else
                    const Text('Prakiraan belum tersedia.'),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      OutlinedButton(onPressed: () => goToTab(1), child: const Text('Lihat prakiraan 3 hari')),
                      const SizedBox(width: 8),
                      if (w.loading && cur != null)
                        const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('KESIAPSIAGAAN', style: Theme.of(context).textTheme.labelLarge),
                  const SizedBox(height: 8),
                  Text('Checklist: ${c.doneCount} dari ${c.items.length} selesai'),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(value: c.items.isEmpty ? 0 : c.doneCount / c.items.length),
                  const SizedBox(height: 12),
                  OutlinedButton(onPressed: () => goToTab(2), child: const Text('Buka checklist')),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Prakiraan cuaca bukan prediksi tinggi banjir. Untuk peringatan dan arahan resmi, rujuk BMKG, BPBD, atau petugas setempat.',
            style: TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }
}
