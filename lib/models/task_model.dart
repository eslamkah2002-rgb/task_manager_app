class Task {
  int? id; // SQLite ID
  String title;
  String description;
  bool isCompleted;
  String? firebaseId; // جديد: لتخزين ID الفيربيز

  Task({
    this.id,
    required this.title,
    required this.description,
    this.isCompleted = false,
    this.firebaseId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'isCompleted': isCompleted ? 1 : 0,
      'firebaseId': firebaseId,
    };
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      isCompleted: map['isCompleted'] == 1,
      firebaseId: map['firebaseId'],
    );
  }
}
