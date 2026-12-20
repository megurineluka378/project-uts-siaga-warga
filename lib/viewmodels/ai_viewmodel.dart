import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/forecast.dart';
import '../services/ai_service.dart';
import '../services/database_service.dart';

class AiViewModel extends ChangeNotifier {
  static const consentKey = 'ai_consent_at';

  final AiService ai;
  final DatabaseService db;
  AiViewModel(this.ai, this.db);

  bool loading = false;
  String? answer;
  String? error;
  bool hasConsent = false;

  Future<void> loadConsent() async {
    hasConsent = await db.getSetting(consentKey) != null;
    notifyListeners();
  }

  Future<void> grantConsent() async {
    await db.setSetting(consentKey, DateTime.now().toIso8601String());
    hasConsent = true;
    notifyListeners();
  }

  Future<void> withdrawConsent() async {
    await db.deleteSetting(consentKey);
    hasConsent = false;
    answer = null;
    notifyListeners();
  }

  Future<void> explain({
    required String areaName,
    required ForecastEntry entry,
    required String? analysisDate,
    required bool isStale,
  }) async {
    if (!hasConsent || loading) return;
    loading = true;
    error = null;
    answer = null;
    notifyListeners();
    try {
      final prompt = AiService.buildUserPrompt(
        areaName: areaName,
        entry: entry,
        analysisDate: analysisDate,
        isStale: isStale,
      );
      answer = await ai.explain(prompt);
    } on StateError catch (e) {
      error = e.message;
    } on TimeoutException {
      error = 'Layanan AI tidak merespons. Gunakan panduan offline.';
    } on SocketException {
      error = 'Tidak ada koneksi internet. Gunakan panduan offline.';
    } on http.ClientException {
      error = 'Koneksi ke layanan AI gagal. Gunakan panduan offline.';
    } on FormatException {
      error = 'Jawaban AI tidak lolos pemeriksaan keamanan. Gunakan panduan offline.';
    } catch (e) {
      debugPrint('ai error: ${e.runtimeType}');
      error = 'Layanan AI sedang tidak tersedia. Gunakan panduan offline.';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  void clearAnswer() {
    answer = null;
    error = null;
    notifyListeners();
  }
}
