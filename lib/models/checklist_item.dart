class ChecklistItem {
  final int? id;
  final String title;
  final bool isDone;

  ChecklistItem({this.id, required this.title, this.isDone = false});

  ChecklistItem copyWith({bool? isDone}) =>
      ChecklistItem(id: id, title: title, isDone: isDone ?? this.isDone);

  factory ChecklistItem.fromMap(Map<String, Object?> m) => ChecklistItem(
        id: m['id'] as int,
        title: m['title'] as String,
        isDone: (m['is_done'] as int) == 1,
      );
}
