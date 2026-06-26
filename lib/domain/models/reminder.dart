import 'package:equatable/equatable.dart';

class Reminder extends Equatable {
  final int? id;
  final String title;
  final String? description;
  final DateTime dateTime;
  final int? categoryId;
  final Priority priority;
  final bool isCompleted;
  final DateTime? completedAt;
  final DateTime createdAt;

  const Reminder({
    this.id,
    required this.title,
    this.description,
    required this.dateTime,
    this.categoryId,
    this.priority = Priority.medium,
    this.isCompleted = false,
    this.completedAt,
    required this.createdAt,
  });

  Reminder copyWith({
    int? id,
    String? title,
    String? description,
    DateTime? dateTime,
    int? categoryId,
    Priority? priority,
    bool? isCompleted,
    DateTime? completedAt,
    DateTime? createdAt,
  }) {
    return Reminder(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      dateTime: dateTime ?? this.dateTime,
      categoryId: categoryId ?? this.categoryId,
      priority: priority ?? this.priority,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: completedAt ?? this.completedAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'date_time': dateTime.millisecondsSinceEpoch,
      'category_id': categoryId,
      'priority': priority.name,
      'is_completed': isCompleted ? 1 : 0,
      'completed_at': completedAt?.millisecondsSinceEpoch,
      'created_at': createdAt.millisecondsSinceEpoch,
    };
  }

  factory Reminder.fromMap(Map<String, dynamic> map) {
    return Reminder(
      id: map['id'] as int?,
      title: map['title'] as String,
      description: map['description'] as String?,
      dateTime: DateTime.fromMillisecondsSinceEpoch(map['date_time'] as int),
      categoryId: map['category_id'] as int?,
      priority: Priority.values.firstWhere(
        (e) => e.name == map['priority'],
        orElse: () => Priority.medium,
      ),
      isCompleted: map['is_completed'] == 1,
      completedAt: map['completed_at'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['completed_at'] as int)
          : null,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        dateTime,
        categoryId,
        priority,
        isCompleted,
        completedAt,
        createdAt,
      ];
}

enum Priority {
  low,
  medium,
  high,
}
