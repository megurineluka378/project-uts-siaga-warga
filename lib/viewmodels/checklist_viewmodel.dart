import 'package:flutter/foundation.dart';

import '../config/constants.dart';
import '../models/checklist_item.dart';
import '../services/database_service.dart';

class ChecklistViewModel extends ChangeNotifier {
  final DatabaseService db;
  ChecklistViewModel(this.db);

  List<ChecklistItem> items = [];

  int get doneCount => items.where((i) => i.isDone).length;

  Future<void> load() async {
    items = await db.loadChecklist();
    notifyListeners();
  }

  /// Returns an error message, or null when the item was added.
  Future<String?> add(String raw) async {
    final title = raw.trim();
    if (title.isEmpty) return 'Nama item tidak boleh kosong';
    if (title.length > AppConfig.maxChecklistTitle) {
      return 'Nama item maksimal ${AppConfig.maxChecklistTitle} karakter';
    }
    await db.addChecklistItem(title);
    await load();
    return null;
  }

  Future<void> toggle(ChecklistItem item) async {
    await db.setChecklistDone(item.id!, !item.isDone);
    await load();
  }

  Future<void> remove(ChecklistItem item) async {
    await db.deleteChecklistItem(item.id!);
    await load();
  }
}
