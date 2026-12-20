import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/region.dart';
import '../viewmodels/region_viewmodel.dart';

class RegionSelectionScreen extends StatefulWidget {
  final bool canGoBack;
  const RegionSelectionScreen({super.key, this.canGoBack = false});

  @override
  State<RegionSelectionScreen> createState() => _RegionSelectionScreenState();
}

class _RegionSelectionScreenState extends State<RegionSelectionScreen> {
  Province? province;
  City? city;
  District? district;
  Village? village;

  Widget _dropdown<T>(String label, List<T> items, T? value, String Function(T) name, ValueChanged<T?> onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: DropdownButtonFormField<T>(
        isExpanded: true,
        initialValue: value,
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
        items: items.map((e) => DropdownMenuItem(value: e, child: Text(name(e)))).toList(),
        onChanged: items.isEmpty ? null : onChanged,
      ),
    );
  }

  Future<void> _save() async {
    final v = village!;
    final vm = context.read<RegionViewModel>();
    final nav = Navigator.of(context);
    await vm.select(v.code, '${v.name}, ${district!.name}, ${city!.name}');
    if (widget.canGoBack && nav.canPop()) nav.pop();
  }

  @override
  Widget build(BuildContext context) {
    final provinces = context.watch<RegionViewModel>().provinces;
    return Scaffold(
      appBar: widget.canGoBack ? AppBar(title: const Text('Ubah wilayah')) : null,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            if (!widget.canGoBack) ...[
              const SizedBox(height: 24),
              Text('SIAGA WARGA', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              const Text('Pantau cuaca dan siapkan keluarga'),
              const SizedBox(height: 32),
            ],
            _dropdown<Province>('Provinsi', provinces, province, (e) => e.name,
                (v) => setState(() { province = v; city = null; district = null; village = null; })),
            _dropdown<City>('Kota/Kabupaten', province?.cities ?? [], city, (e) => e.name,
                (v) => setState(() { city = v; district = null; village = null; })),
            _dropdown<District>('Kecamatan', city?.districts ?? [], district, (e) => e.name,
                (v) => setState(() { district = v; village = null; })),
            _dropdown<Village>('Kelurahan/Desa', district?.villages ?? [], village, (e) => e.name,
                (v) => setState(() => village = v)),
            FilledButton(onPressed: village == null ? null : _save, child: const Text('Simpan wilayah')),
            const SizedBox(height: 16),
            const Text('Wilayah disimpan di perangkat ini. Aplikasi tidak memakai GPS.',
                textAlign: TextAlign.center),
            const SizedBox(height: 8),
            const Text('Daftar wilayah pada versi UTS ini terbatas pada beberapa kelurahan sebagai contoh.',
                textAlign: TextAlign.center, style: TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
