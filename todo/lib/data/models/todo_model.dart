enum TodoStatus { pending, completed }

class TodoModel {
  final String id;
  final int? userId;
  final String title;
  final String description;
  TodoStatus status;
  final DateTime createdAt;
  final bool isFromApi;

  TodoModel({
    required this.id,
    this.userId,
    required this.title,
    this.description = '',
    this.status = TodoStatus.pending,
    DateTime? createdAt,
    this.isFromApi = false,
  }) : createdAt = createdAt ?? DateTime.now();

  factory TodoModel.fromApi(Map<String, dynamic> json) {
    return TodoModel(
      id: json['id'].toString(),

      userId: json['userId'] is int
          ? json['userId'] as int
          : int.tryParse(json['userId'].toString()),

      title: (json['title'] ?? '').toString().trim(),

      description: '',
      status: json['completed'] == true
          ? TodoStatus.completed
          : TodoStatus.pending,
      isFromApi: true,
      createdAt: DateTime.now(),
    );
  }

  factory TodoModel.fromLocal(Map<String, dynamic> json) {
    return TodoModel(
      id: json['id'].toString(),

      userId: null,

      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),

      status: json['status'] == 'completed'
          ? TodoStatus.completed
          : TodoStatus.pending,

      isFromApi: false,

      createdAt: _parseDate(json['createdAt']),
    );
  }

  static DateTime _parseDate(dynamic value) {
    try {
      if (value == null) return DateTime.now();
      return DateTime.parse(value.toString());
    } catch (_) {
      return DateTime.now();
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  TodoModel copyWith({String? title, String? description, TodoStatus? status}) {
    return TodoModel(
      id: id,
      userId: userId,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      createdAt: createdAt,
      isFromApi: isFromApi,
    );
  }
}
