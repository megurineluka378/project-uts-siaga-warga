import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'viewmodels/region_viewmodel.dart';
import 'viewmodels/weather_viewmodel.dart';
import 'views/ai_assistant_screen.dart';
import 'views/checklist_screen.dart';
import 'views/forecast_detail_screen.dart';
import 'views/home_screen.dart';
import 'views/region_selection_screen.dart';
import 'views/settings_screen.dart';
import 'widgets/status_banner.dart';

class SiagaWargaApp extends StatelessWidget {
  const SiagaWargaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SIAGA WARGA',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0B5FA5)),
      ),
      home: const _Root(),
    );
  }
}

class _Root extends StatelessWidget {
  const _Root();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RegionViewModel>();
    if (!vm.loaded) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (vm.selected == null) return const RegionSelectionScreen();
    return const MainShell();
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;
  bool _offline = false;
  String? _loadedCode;
  StreamSubscription<List<ConnectivityResult>>? _sub;

  @override
  void initState() {
    super.initState();
    Connectivity().checkConnectivity().then(_onConnectivity);
    _sub = Connectivity().onConnectivityChanged.listen(_onConnectivity);
  }

  void _onConnectivity(List<ConnectivityResult> r) {
    final offline = r.isEmpty || r.every((e) => e == ConnectivityResult.none);
    if (!mounted) return;
    final wasOffline = _offline;
    setState(() => _offline = offline);
    if (wasOffline && !offline) context.read<WeatherViewModel>().refresh(manual: false);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final code = context.select<RegionViewModel, String?>((v) => v.selected?.code);
    if (code != null && code != _loadedCode) {
      _loadedCode = code;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.read<WeatherViewModel>().load(code);
      });
    }

    final pages = <Widget>[
      HomeScreen(goToTab: (i) => setState(() => _tab = i)),
      const ForecastDetailScreen(),
      const SiagaScreen(),
      const AiAssistantScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('SIAGA WARGA'),
        actions: [
          IconButton(
            tooltip: 'Pengaturan',
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_offline)
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: StatusBanner('Anda sedang offline. Informasi cuaca terakhir mungkin sudah berubah.',
                  kind: BannerKind.warning),
            ),
          Expanded(child: pages[_tab]),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Beranda'),
          NavigationDestination(icon: Icon(Icons.cloud_outlined), selectedIcon: Icon(Icons.cloud), label: 'Cuaca'),
          NavigationDestination(icon: Icon(Icons.checklist), label: 'Siaga'),
          NavigationDestination(icon: Icon(Icons.auto_awesome_outlined), selectedIcon: Icon(Icons.auto_awesome), label: 'AI'),
        ],
      ),
    );
  }
}
