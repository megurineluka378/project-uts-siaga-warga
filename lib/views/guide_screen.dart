import 'package:material_ui/material_ui.dart';

class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key});

  static const sections = <String, List<String>>{
    'Sebelum hujan ekstrem': [
      'Periksa saluran air di sekitar rumah.',
      'Simpan dokumen penting dalam wadah kedap air.',
      'Siapkan obat dan kebutuhan khusus anggota keluarga.',
      'Isi daya ponsel dan power bank.',
    ],
    'Saat terjadi genangan': [
      'Hindari arus air dan kabel listrik.',
      'Ikuti arahan petugas setempat.',
      'Jangan menerobos jalan yang tergenang.',
    ],
    'Setelah hujan reda': [
      'Pastikan kondisi sekitar aman sebelum beraktivitas.',
      'Periksa informasi terbaru dari kanal resmi.',
    ],
  };

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final e in sections.entries) ...[
          Text(e.key, style: t.titleMedium),
          const SizedBox(height: 4),
          for (final line in e.value)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [const Text('•  '), Expanded(child: Text(line))],
              ),
            ),
          const SizedBox(height: 16),
        ],
        const Text('Panduan tersimpan di perangkat. Informasi bersifat umum dan bukan peringatan resmi.',
            style: TextStyle(fontSize: 12)),
      ],
    );
  }
}
