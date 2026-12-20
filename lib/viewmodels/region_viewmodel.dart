import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/region.dart';
import '../services/database_service.dart';

class RegionViewModel extends ChangeNotifier {
  final DatabaseService db;
  RegionViewModel(this.db);

  List<Province> provinces = [];
  SelectedRegion? selected;
  bool loaded = false;

  Future<void> init() async {
    final raw = await rootBundle.loadString('assets/regions.json');
    provinces = (jsonDecode(raw) as List).map((e) => Province.fromJson(e as Map<String, dynamic>)).toList();
    final row = await db.loadRegion();
    if (row != null) {
      selected = SelectedRegion(code: row['region_code'] as String, name: row['region_name'] as String);
    }
    loaded = true;
    notifyListeners();
  }

  Future<void> select(String code, String name) async {
    await db.saveRegion(code, name);
    selected = SelectedRegion(code: code, name: name);
    notifyListeners();
  }

  void reset() {
    selected = null;
    notifyListeners();
  }
}
