import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/checklist_item.dart';

class DatabaseService {
  static const _defaultChecklist = [
    'Air minum dan makanan tahan lama',
    'Obat pribadi dan P3K',
    'Senter dan baterai',
    'Dokumen penting dalam wadah kedap air',
    'Power bank dan kabel',
    'Pakaian dan perlengkapan anak',
    'Nomor kontak darurat setempat',
  ];

  Database? _db;

  Future<Database> get db async => _db ??= await _open();

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), 'siaga_warga.db');
    return openDatabase(path, version: 1, onCreate: (d, _) async {
      await d.execute('CREATE TABLE selected_region(id INTEGER PRIMARY KEY CHECK (id = 1), region_code TEXT NOT NULL, region_name TEXT NOT NULL, updated_at TEXT NOT NULL)');
      await d.execute('CREATE TABLE forecast_cache(region_code TEXT PRIMARY KEY, payload_json TEXT NOT NULL, fetched_at TEXT NOT NULL, analysis_date TEXT)');
      await d.execute('CREATE TABLE checklist_item(id INTEGER PRIMARY KEY AUTOINCREMENT, title TEXT NOT NULL, is_done INTEGER NOT NULL DEFAULT 0, updated_at TEXT NOT NULL)');
      await d.execute('CREATE TABLE app_settings(key TEXT PRIMARY KEY, value TEXT NOT NULL)');
      await _seedChecklist(d);
    });
  }

  Future<void> _seedChecklist(DatabaseExecutor d) async {
    final now = DateTime.now().toIso8601String();
    for (final t in _defaultChecklist) {
      await d.insert('checklist_item', {'title': t, 'is_done': 0, 'updated_at': now});
    }
  }

  // Region
  Future<void> saveRegion(String code, String name) async {
    final d = await db;
    await d.insert(
      'selected_region',
      {'id': 1, 'region_code': code, 'region_name': name, 'updated_at': DateTime.now().toIso8601String()},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Map<String, Object?>?> loadRegion() async {
    final rows = await (await db).query('selected_region', limit: 1);
    return rows.isEmpty ? null : rows.first;
  }

  // Forecast cache
  Future<void> saveForecastCache(String code, String payloadJson, String? analysisDate) async {
    await (await db).insert(
      'forecast_cache',
      {
        'region_code': code,
        'payload_json': payloadJson,
        'fetched_at': DateTime.now().toIso8601String(),
        'analysis_date': analysisDate,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Map<String, Object?>?> readForecastCache(String code) async {
    final rows = await (await db).query('forecast_cache', where: 'region_code = ?', whereArgs: [code], limit: 1);
    return rows.isEmpty ? null : rows.first;
  }

  Future<void> clearForecastCache() async => (await db).delete('forecast_cache');

  // Checklist
  Future<List<ChecklistItem>> loadChecklist() async {
    final rows = await (await db).query('checklist_item', orderBy: 'id ASC');
    return rows.map(ChecklistItem.fromMap).toList();
  }

  Future<void> addChecklistItem(String title) async {
    await (await db).insert('checklist_item', {'title': title, 'is_done': 0, 'updated_at': DateTime.now().toIso8601String()});
  }

  Future<void> setChecklistDone(int id, bool done) async {
    await (await db).update(
      'checklist_item',
      {'is_done': done ? 1 : 0, 'updated_at': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteChecklistItem(int id) async {
    await (await db).delete('checklist_item', where: 'id = ?', whereArgs: [id]);
  }

  // Settings
  Future<String?> getSetting(String key) async {
    final rows = await (await db).query('app_settings', where: 'key = ?', whereArgs: [key], limit: 1);
    return rows.isEmpty ? null : rows.first['value'] as String;
  }

  Future<void> setSetting(String key, String value) async {
    await (await db).insert('app_settings', {'key': key, 'value': value}, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> deleteSetting(String key) async {
    await (await db).delete('app_settings', where: 'key = ?', whereArgs: [key]);
  }

  /// Removes region, checklist and consent; restores the default checklist.
  Future<void> clearUserData() async {
    final d = await db;
    await d.transaction((txn) async {
      await txn.delete('selected_region');
      await txn.delete('checklist_item');
      await txn.delete('app_settings');
      await _seedChecklist(txn);
    });
  }
}
