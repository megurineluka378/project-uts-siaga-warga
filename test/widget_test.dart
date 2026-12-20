import 'package:flutter_test/flutter_test.dart';
import 'package:siaga_warga/config/constants.dart';
import 'package:siaga_warga/models/forecast.dart';
import 'package:siaga_warga/services/ai_service.dart';

void main() {
  final sample = {
    'lokasi': {'desa': 'Kemayoran', 'kecamatan': 'Kemayoran', 'kotkab': 'Jakarta Pusat'},
    'data': [
      {
        'cuaca': [
          [
            {
              'local_datetime': '2026-12-19 10:00:00',
              'weather_desc': 'Berawan',
              't': 32,
              'hu': 67,
              'ws': 3.1,
              'wd': 'W',
              'tcc': 90,
              'vs_text': null,
              'analysis_date': '2026-12-19T00:00:00',
            }
          ]
        ]
      }
    ]
  };

  test('parses BMKG payload', () {
    final f = Forecast.fromBmkgJson(sample, DateTime(2026, 12, 19));
    expect(f.days.single.single.weatherDesc, 'Berawan');
    expect(f.days.single.single.visibility, isNull);
    expect(f.analysisDate, '2026-12-19T00:00:00');
  });

  test('rejects unexpected payload', () {
    expect(() => Forecast.fromBmkgJson({'x': 1}, DateTime.now()), throwsFormatException);
  });

  test('region code validation', () {
    expect(AppConfig.regionCodePattern.hasMatch('31.71.03.1001'), isTrue);
    expect(AppConfig.regionCodePattern.hasMatch('3171031001'), isFalse);
  });

  test('AI output validation', () {
    expect(AiService.validateOutput('Prakiraan hujan. Sumber: BMKG.'), isTrue);
    expect(AiService.validateOutput(''), isFalse);
    expect(AiService.validateOutput('Tidak ada sumber.'), isFalse);
  });
}
