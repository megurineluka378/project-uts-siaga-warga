import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/constants.dart';
import '../models/forecast.dart';

class AiService {
  static const systemPrompt = '''Anda adalah Asisten Siaga di aplikasi edukasi kesiapsiagaan cuaca.
Tugas Anda hanya menjelaskan data prakiraan yang diberikan aplikasi serta menyarankan persiapan umum yang aman.

ATURAN WAJIB:
1. Gunakan hanya data prakiraan dalam input. Jangan menciptakan data cuaca, tinggi air, status banjir, lokasi evakuasi, atau peringatan resmi yang tidak tersedia.
2. Tegaskan bahwa prakiraan cuaca bukan prediksi tinggi banjir.
3. Jangan menggantikan arahan BMKG, BPBD, pemerintah, atau petugas.
4. Jangan menyuruh pengguna menerobos genangan, menyentuh kabel, atau mendekati arus air.
5. Bila data kosong, kedaluwarsa, atau tidak cukup, katakan demikian.
6. Bila pengguna bertanya di luar topik, arahkan kembali dengan sopan.
7. Jangan meminta nama lengkap, alamat rumah, nomor telepon, NIK, data kesehatan, atau data identitas lainnya.
8. Berikan jawaban ringkas dalam bahasa Indonesia sederhana.
9. Akhiri dengan sumber dan waktu data jika tersedia.
10. Jangan mengklaim bahwa Anda memberikan peringatan resmi.''';

  final http.Client _client;
  AiService([http.Client? client]) : _client = client ?? http.Client();

  bool get isConfigured => AppConfig.openRouterKey.isNotEmpty;

  static String _val(Object? v, [String unit = '']) => v == null ? 'tidak tersedia' : '$v$unit';

  /// Builds the user prompt from public forecast fields only (no identity data).
  static String buildUserPrompt({
    required String areaName,
    required ForecastEntry entry,
    required String? analysisDate,
    required bool isStale,
  }) {
    return '''Jelaskan prakiraan berikut kepada warga awam.
Wilayah administratif: $areaName
Waktu analisis BMKG: ${_val(analysisDate)}
Waktu prakiraan: ${entry.localTime.toIso8601String()}
Deskripsi cuaca: ${entry.weatherDesc}
Suhu: ${_val(entry.temperature, ' C')}
Kelembapan: ${_val(entry.humidity, ' %')}
Kecepatan angin: ${_val(entry.windSpeed, ' km/jam')}
Status kesegaran cache: ${isStale ? 'data lama (stale)' : 'data baru (fresh)'}

Susun jawaban dengan format:
A. Arti prakiraan (maksimal 3 kalimat)
B. Persiapan umum yang masuk akal (maksimal 4 poin)
C. Hal yang tidak dapat disimpulkan dari data ini
D. Sumber dan waktu data

Jangan menyimpulkan tinggi banjir atau status evakuasi.''';
  }

  /// Rejects answers that are empty, overly long, or miss the required disclaimers.
  static bool validateOutput(String text) {
    final t = text.trim();
    if (t.isEmpty || t.length > 3000) return false;
    final lower = t.toLowerCase();
    if (!lower.contains('bmkg')) return false;
    const banned = ['terobos', 'abaikan peringatan', 'pasti banjir'];
    for (final b in banned) {
      if (lower.contains(b) && !lower.contains('jangan')) return false;
    }
    return true;
  }

  Future<String> explain(String userPrompt) async {
    if (!isConfigured) throw StateError('API key OpenRouter belum dikonfigurasi.');
    final res = await _client
        .post(
          Uri.parse(AppConfig.openRouterUrl),
          headers: {
            'Authorization': 'Bearer ${AppConfig.openRouterKey}',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'model': AppConfig.openRouterModel,
            'max_tokens': 700,
            'reasoning': {'enabled': false},
            'messages': [
              {'role': 'system', 'content': systemPrompt},
              {'role': 'user', 'content': userPrompt},
            ],
          }),
        )
        .timeout(const Duration(seconds: 45));
    if (res.statusCode != 200) {
      throw Exception('Layanan AI mengembalikan status ${res.statusCode}.');
    }
    final body = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    final content = ((body['choices'] as List).first as Map<String, dynamic>)['message']['content'] as String?;
    if (content == null || !validateOutput(content)) {
      throw const FormatException('Jawaban AI tidak lolos validasi.');
    }
    return content.trim();
  }
}
