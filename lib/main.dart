import 'package:material_ui/material_ui.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'repositories/weather_repository.dart';
import 'services/ai_service.dart';
import 'services/bmkg_service.dart';
import 'services/database_service.dart';
import 'viewmodels/ai_viewmodel.dart';
import 'viewmodels/checklist_viewmodel.dart';
import 'viewmodels/region_viewmodel.dart';
import 'viewmodels/weather_viewmodel.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');
  final db = DatabaseService();

  runApp(
    MultiProvider(
      providers: [
        Provider<DatabaseService>.value(value: db),
        ChangeNotifierProvider(create: (_) => RegionViewModel(db)..init()),
        ChangeNotifierProvider(create: (_) => WeatherViewModel(WeatherRepository(BmkgService(), db))),
        ChangeNotifierProvider(create: (_) => ChecklistViewModel(db)..load()),
        ChangeNotifierProvider(create: (_) => AiViewModel(AiService(), db)..loadConsent()),
      ],
      child: const SiagaWargaApp(),
    ),
  );
}
