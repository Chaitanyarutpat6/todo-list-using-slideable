class ToDoModel {
  String title;
  String description;
  String date;
  int id;
  ToDoModel({
    this.id = 0,
    required this.title,
    required this.description,
    required this.date,
  });

  factory ToDoModel.fromMap(Map<String, dynamic> map) {
    return ToDoModel(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      date: map['date'],
    );
  }

  Map<String, dynamic> toTodoMap() {
    return {'id': id, 'title': title, 'description': description, 'date': date};
  }
  Map<String, dynamic> toMapWithoutId() {
    return {
      'title': title,
      'description': description,
      'date': date,
    };
  }
}
