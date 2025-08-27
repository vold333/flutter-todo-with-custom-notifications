class Task {
  final int id;
  String text;
  bool isComplete;
  DateTime dueDateTime;

  /// New fields
  String category; // e.g., "Personal", "Work", "Game"
  String priority; // "normal" or "high"

  Task({
    required this.id,
    required this.text,
    required this.dueDateTime,
    this.isComplete = false,
    this.category = "All", // default
    this.priority = "normal", // default
  });

  factory Task.fromJson(Map<String, dynamic> json) => Task(
        id: json['id'] as int,
        text: json['text'] as String,
        dueDateTime: DateTime.parse(json['dueDateTime'] as String),
        isComplete: json['isComplete'] as bool? ?? false,
        category: json['category'] as String? ?? "All",
        priority: json['priority'] as String? ?? "normal",
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'dueDateTime': dueDateTime.toIso8601String(),
        'isComplete': isComplete,
        'category': category,
        'priority': priority,
      };
}
