import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../viewmodels/ai_viewmodel.dart';
import '../viewmodels/weather_viewmodel.dart';
import '../widgets/status_banner.dart';
import '../widgets/weather_card.dart';
import 'guide_screen.dart';

class AiAssistantScreen extends StatelessWidget {
  const AiAssistantScreen({super.key});

  Future<void> _ask(BuildContext context) async {
    final ai = context.read<AiViewModel>();
    final w = context.read<WeatherViewModel>();
    final f = w.forecast;
    final cur = f?.current;
    if (f == null || cur == null) return;

    if (!ai.hasConsent) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Kirim data ke layanan AI?'),
          content: const Text(
            'Ringkasan prakiraan cuaca publik (nama kelurahan/kecamatan, deskripsi cuaca, waktu, suhu, kelembapan, angin) akan dikirim ke layanan AI eksternal (OpenRouter) untuk dijelaskan. '
            'Tidak ada nama, kontak, alamat rumah, atau lokasi GPS yang dikirim. Persetujuan dapat ditarik di Pengaturan.',
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Tolak')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Setuju')),
          ],
        ),
      );
      if (ok != true) return;
      await ai.grantConsent();
    }
    await ai.explain(
      areaName: f.regionName,
      entry: cur,
      analysisDate: f.analysisDate,
      isStale: w.isStale,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ai = context.watch<AiViewModel>();
    final w = context.watch<WeatherViewModel>();
    final cur = w.forecast?.current;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Data prakiraan yang digunakan', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        if (cur == null)
          const StatusBanner('Belum ada data prakiraan. Muat prakiraan BMKG terlebih dahulu.')
        else
          Card(child: Padding(padding: const EdgeInsets.all(12), child: WeatherCard(cur))),
        const SizedBox(height: 8),
        FilledButton.icon(
          onPressed: (cur == null || ai.loading) ? null : () => _ask(context),
          icon: const Icon(Icons.auto_awesome),
          label: const Text('Jelaskan dengan AI'),
        ),
        const SizedBox(height: 16),
        if (ai.loading) const Center(child: CircularProgressIndicator()),
        if (ai.error != null) ...[
          StatusBanner(ai.error!, kind: BannerKind.error),
          Text('Panduan offline', style: Theme.of(context).textTheme.titleMedium),
          for (final e in GuideScreen.sections.entries) ...[
            const SizedBox(height: 8),
            Text(e.key, style: const TextStyle(fontWeight: FontWeight.w600)),
            for (final l in e.value) Text('•  $l'),
          ],
        ],
        if (ai.answer != null)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Dibuat AI - bukan peringatan resmi', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  SelectableText(ai.answer!),
                ],
              ),
            ),
          ),
        const SizedBox(height: 12),
        const Text('Catatan: AI bukan sumber peringatan. Sumber data cuaca tetap BMKG.',
            style: TextStyle(fontSize: 12)),
      ],
    );
  }
}
