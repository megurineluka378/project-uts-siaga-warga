class ForecastEntry {
  final DateTime localTime;
  final String weatherDesc;
  final num? temperature;
  final num? humidity;
  final num? windSpeed;
  final String? windDir;
  final num? cloudCover;
  final String? visibility;
  final String? analysisDate;

  ForecastEntry({
    required this.localTime,
    required this.weatherDesc,
    this.temperature,
    this.humidity,
    this.windSpeed,
    this.windDir,
    this.cloudCover,
    this.visibility,
    this.analysisDate,
  });

  factory ForecastEntry.fromJson(Map<String, dynamic> j) => ForecastEntry(
        localTime: DateTime.parse((j['local_datetime'] as String).replaceFirst(' ', 'T')),
        weatherDesc: (j['weather_desc'] as String?) ?? 'tidak tersedia',
        temperature: j['t'] as num?,
        humidity: j['hu'] as num?,
        windSpeed: j['ws'] as num?,
        windDir: j['wd'] as String?,
        cloudCover: j['tcc'] as num?,
        visibility: j['vs_text'] as String?,
        analysisDate: j['analysis_date'] as String?,
      );
}

class Forecast {
  final String regionName;
  final List<List<ForecastEntry>> days;
  final DateTime fetchedAt;

  Forecast({required this.regionName, required this.days, required this.fetchedAt});

  String? get analysisDate {
    for (final d in days) {
      for (final e in d) {
        if (e.analysisDate != null) return e.analysisDate;
      }
    }
    return null;
  }

  ForecastEntry? get current {
    final all = days.expand((d) => d).toList();
    if (all.isEmpty) return null;
    final now = DateTime.now();
    all.sort((a, b) => a.localTime.difference(now).abs().compareTo(b.localTime.difference(now).abs()));
    return all.first;
  }

  /// Parses the BMKG payload. Throws [FormatException] if the shape is unexpected.
  factory Forecast.fromBmkgJson(Map<String, dynamic> json, DateTime fetchedAt) {
    try {
      final lokasi = json['lokasi'] as Map<String, dynamic>;
      final data = (json['data'] as List).first as Map<String, dynamic>;
      final cuaca = data['cuaca'] as List;
      final days = cuaca
          .map((day) => (day as List)
              .map((e) => ForecastEntry.fromJson(e as Map<String, dynamic>))
              .toList())
          .toList();
      if (days.isEmpty) throw const FormatException('Data prakiraan kosong');
      final name = '${lokasi['desa']}, ${lokasi['kecamatan']}, ${lokasi['kotkab']}';
      return Forecast(regionName: name, days: days, fetchedAt: fetchedAt);
    } on FormatException {
      rethrow;
    } catch (e) {
      throw FormatException('Format respons BMKG tidak dikenali: $e');
    }
  }
}
