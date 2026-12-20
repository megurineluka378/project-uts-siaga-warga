import 'dart:convert';

import '../models/forecast.dart';
import '../services/bmkg_service.dart';
import '../services/database_service.dart';

class WeatherRepository {
  final BmkgService bmkg;
  final DatabaseService db;
  WeatherRepository(this.bmkg, this.db);

  Future<Forecast?> readCache(String code) async {
    final row = await db.readForecastCache(code);
    if (row == null) return null;
    try {
      return Forecast.fromBmkgJson(
        jsonDecode(row['payload_json'] as String) as Map<String, dynamic>,
        DateTime.parse(row['fetched_at'] as String),
      );
    } on FormatException {
      return null;
    }
  }

  /// Fetches, validates, then stores the response. An old cache is kept if anything fails.
  Future<Forecast> refresh(String code) async {
    final raw = await bmkg.fetchRaw(code);
    final forecast = Forecast.fromBmkgJson(raw, DateTime.now());
    await db.saveForecastCache(code, jsonEncode(raw), forecast.analysisDate);
    return forecast;
  }
}
