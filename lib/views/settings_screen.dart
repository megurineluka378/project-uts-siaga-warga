import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../services/database_service.dart';
import '../viewmodels/ai_viewmodel.dart';
import '../viewmodels/checklist_viewmodel.dart';
import '../viewmodels/region_viewmodel.dart';
import '../viewmodels/weather_viewmodel.dart';
import 'region_selection_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<bool> _confirm(BuildContext context, String title, String body) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Hapus')),
        ],
      ),
    );
    return ok == true;
  }

  void _info(BuildContext context, String title, String body) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(child: Text(body)),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Tutup'))],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final region = context.watch<RegionViewModel>().selected;
    final ai = context.watch<AiViewModel>();
    final db = context.read<DatabaseService>();
    final messenger = ScaffoldMessenger.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        children: [
          ListTile(
            title: const Text('Wilayah pantauan'),
            subtitle: Text(region?.name ?? '-'),
            trailing: const Text('Ubah'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const RegionSelectionScreen(canGoBack: true)),
            ),
          ),
          ListTile(
            title: const Text('Persetujuan kirim data ke AI'),
            subtitle: Text(ai.hasConsent ? 'Diberikan' : 'Belum diberikan'),
            trailing: ai.hasConsent
                ? TextButton(onPressed: () => ai.withdrawConsent(), child: const Text('Tarik'))
                : null,
          ),
          const Divider(),
          ListTile(
            title: const Text('Tentang sumber BMKG'),
            onTap: () => _info(context, 'Sumber data BMKG',
                'Prakiraan cuaca bersumber dari Data Terbuka BMKG (Badan Meteorologi, Klimatologi, dan Geofisika) untuk tingkat kelurahan/desa, diperbarui dua kali sehari. Prakiraan cuaca bukan prediksi tinggi banjir.'),
          ),
          ListTile(
            title: const Text('Tentang penggunaan AI'),
            onTap: () => _info(context, 'Penggunaan AI',
                'Fitur Asisten Siaga memakai AI generatif untuk menjelaskan prakiraan BMKG dalam bahasa sederhana. AI dapat keliru dan bukan sumber peringatan resmi. Hanya data cuaca publik yang dikirim, setelah Anda setuju.'),
          ),
          ListTile(
            title: const Text('Kebijakan privasi'),
            onTap: () => _info(context, 'Kebijakan privasi',
                'Aplikasi tidak memerlukan akun dan tidak memakai GPS, kontak, kamera, atau mikrofon. Data yang disimpan di perangkat: wilayah pilihan, cache prakiraan, checklist, dan status persetujuan AI. Anda dapat menghapus semuanya kapan saja dari menu ini.'),
          ),
          const Divider(),
          ListTile(
            title: const Text('Hapus cache prakiraan'),
            onTap: () async {
              if (!await _confirm(context, 'Hapus cache prakiraan?', 'Data prakiraan tersimpan akan dihapus.')) return;
              await db.clearForecastCache();
              if (!context.mounted) return;
              context.read<WeatherViewModel>().clear();
              messenger.showSnackBar(const SnackBar(content: Text('Cache prakiraan dihapus.')));
            },
          ),
          ListTile(
            title: const Text('Hapus checklist dan wilayah'),
            onTap: () async {
              if (!await _confirm(context, 'Hapus data lokal?',
                  'Wilayah, checklist, dan persetujuan AI akan dihapus. Checklist dikembalikan ke daftar awal.')) {
                return;
              }
              if (!context.mounted) return;
              final weather = context.read<WeatherViewModel>();
              final checklist = context.read<ChecklistViewModel>();
              final aiVm = context.read<AiViewModel>();
              final regionVm = context.read<RegionViewModel>();
              final nav = Navigator.of(context);
              await db.clearUserData();
              await db.clearForecastCache();
              weather.clear();
              await checklist.load();
              await aiVm.loadConsent();
              regionVm.reset();
              nav.popUntil((r) => r.isFirst);
            },
          ),
        ],
      ),
    );
  }
}
