import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/constants.dart';

class BmkgService {
  final http.Client _client;
  BmkgService([http.Client? client]) : _client = client ?? http.Client();

  /// Returns the decoded BMKG JSON object.
  /// Throws [ArgumentError] for an invalid code, [Exception] for HTTP errors,
  /// [FormatException] for malformed JSON, and timeout/socket errors from `http`.
  Future<Map<String, dynamic>> fetchRaw(String regionCode) async {
    if (!AppConfig.regionCodePattern.hasMatch(regionCode)) {
      throw ArgumentError('Format kode wilayah tidak valid.');
    }
    final uri = Uri.https(AppConfig.bmkgHost, '${AppConfig.bmkgPath}/$regionCode');
    final res = await _client.get(uri).timeout(AppConfig.requestTimeout);
    if (res.statusCode != 200) {
      throw Exception('Server BMKG mengembalikan status ${res.statusCode}.');
    }
    final decoded = jsonDecode(utf8.decode(res.bodyBytes));
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Respons BMKG bukan objek JSON.');
    }
    return decoded;
  }
}
