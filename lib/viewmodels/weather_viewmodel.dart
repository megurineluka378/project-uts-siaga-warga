import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../config/constants.dart';
import '../models/forecast.dart';
import '../repositories/weather_repository.dart';

class WeatherViewModel extends ChangeNotifier {
  final WeatherRepository repo;
  WeatherViewModel(this.repo);

  Forecast? forecast;
  bool loading = false;
  String? errorMessage;
  String? infoMessage;
  DateTime? _lastRefresh;
  String? _code;

  bool get isStale =>
      forecast != null && DateTime.now().difference(forecast!.fetchedAt) > AppConfig.staleAfter;

  /// Offline-first: show the cache first, then try the network.
  Future<void> load(String code) async {
    _code = code;
    forecast = await repo.readCache(code);
    errorMessage = null;
    infoMessage = null;
    notifyListeners();
    await refresh(manual: false);
  }

  Future<void> refresh({bool manual = true}) async {
    final code = _code;
    if (code == null || loading) return;
    final last = _lastRefresh;
    if (manual && last != null && DateTime.now().difference(last) < AppConfig.minRefreshInterval) {
      infoMessage = 'Tunggu beberapa detik sebelum memperbarui lagi.';
      notifyListeners();
      return;
    }
    loading = true;
    errorMessage = null;
    infoMessage = null;
    notifyListeners();
    try {
      forecast = await repo.refresh(code);
      _lastRefresh = DateTime.now();
      infoMessage = 'Prakiraan berhasil diperbarui dari BMKG.';
    } on ArgumentError {
      errorMessage = 'Kode wilayah tidak valid. Pilih wilayah yang benar.';
    } on TimeoutException {
      errorMessage = _fallbackMessage('Permintaan ke BMKG melebihi batas waktu.');
    } on SocketException {
      errorMessage = _fallbackMessage('Anda sedang offline.');
    } on http.ClientException {
      errorMessage = _fallbackMessage('Koneksi ke BMKG gagal.');
    } on FormatException {
      errorMessage = _fallbackMessage('Data terbaru belum dapat dibaca.');
    } catch (e) {
      debugPrint('refresh error: ${e.runtimeType}');
      errorMessage = _fallbackMessage('Tidak dapat mengambil data terbaru.');
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  String _fallbackMessage(String reason) {
    final f = forecast;
    if (f == null) {
      return '$reason Prakiraan belum pernah diunduh. Sambungkan internet untuk memuat data BMKG.';
    }
    return '$reason Menampilkan data tersimpan pukul ${_hhmm(f.fetchedAt)}.';
  }

  static String _hhmm(DateTime d) =>
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

  void clear() {
    forecast = null;
    errorMessage = null;
    infoMessage = null;
    _code = null;
    notifyListeners();
  }
}
