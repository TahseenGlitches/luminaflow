import 'package:flutter/foundation.dart';

/// Task model for LuminaFlow
@immutable
class TaskModel {
  final String id;
  final String title;
  final String? description;
  final DateTime? dueDate;
  final String priority; // 'high', 'medium', 'low'
  final bool isCompleted;
  final DateTime createdAt;
  final DateTime? completedAt;
  final List<SubtaskModel> subtasks;
  final String? recurrence; // 'daily', 'weekly', 'monthly', null
  final String? category;
  final int? estimatedMinutes;
  final List<String> tags;

  const TaskModel({
    required this.id,
    required this.title,
    this.description,
    this.dueDate,
    this.priority = 'medium',
    this.isCompleted = false,
    required this.createdAt,
    this.completedAt,
    this.subtasks = const [],
    this.recurrence,
    this.category,
    this.estimatedMinutes,
    this.tags = const [],
  });

  /// Create from Hive map
  factory TaskModel.fromMap(Map<dynamic, dynamic> map) {
    final subtasksList = (map['subtasks'] as List?)
        ?.map((s) => SubtaskModel.fromMap(s as Map))
        .toList() ?? [];
    final tagsList = (map['tags'] as List?)
        ?.map((t) => t.toString())
        .toList() ?? [];

    return TaskModel(
      id: map['id'] as String,
      title: map['title'] as String,
      description: map['description'] as String?,
      dueDate: map['dueDate'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['dueDate'] as int)
          : null,
      priority: map['priority'] as String? ?? 'medium',
      isCompleted: map['isCompleted'] as bool? ?? false,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int),
      completedAt: map['completedAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['completedAt'] as int)
          : null,
      subtasks: subtasksList,
      recurrence: map['recurrence'] as String?,
      category: map['category'] as String?,
      estimatedMinutes: map['estimatedMinutes'] as int?,
      tags: tagsList,
    );
  }

  /// Convert to Hive map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'dueDate': dueDate?.millisecondsSinceEpoch,
      'priority': priority,
      'isCompleted': isCompleted,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'completedAt': completedAt?.millisecondsSinceEpoch,
      'subtasks': subtasks.map((s) => s.toMap()).toList(),
      'recurrence': recurrence,
      'category': category,
      'estimatedMinutes': estimatedMinutes,
      'tags': tags,
    };
  }

  /// Copy with modifications
  TaskModel copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? dueDate,
    String? priority,
    bool? isCompleted,
    DateTime? createdAt,
    DateTime? completedAt,
    List<SubtaskModel>? subtasks,
    String? recurrence,
    String? category,
    int? estimatedMinutes,
    List<String>? tags,
    bool clearDueDate = false,
    bool clearCompletedAt = false,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
      priority: priority ?? this.priority,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
      completedAt: clearCompletedAt ? null : (completedAt ?? this.completedAt),
      subtasks: subtasks ?? this.subtasks,
      recurrence: recurrence ?? this.recurrence,
      category: category ?? this.category,
      estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
      tags: tags ?? this.tags,
    );
  }

  /// Check if task is due today
  bool get isDueToday {
    if (dueDate == null) return false;
    final now = DateTime.now();
    return dueDate!.year == now.year &&
        dueDate!.month == now.month &&
        dueDate!.day == now.day;
  }

  /// Check if task is overdue
  bool get isOverdue {
    if (dueDate == null || isCompleted) return false;
    return dueDate!.isBefore(DateTime.now());
  }

  /// Completion percentage of subtasks
  double get subtaskCompletion {
    if (subtasks.isEmpty) return 0.0;
    final completed = subtasks.where((s) => s.isCompleted).length;
    return completed / subtasks.length;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TaskModel && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'TaskModel(id: $id, title: $title)';
}

/// Subtask model
@immutable
class SubtaskModel {
  final String id;
  final String title;
  final bool isCompleted;

  const SubtaskModel({
    required this.id,
    required this.title,
    this.isCompleted = false,
  });

  factory SubtaskModel.fromMap(Map map) {
    return SubtaskModel(
      id: map['id'] as String,
      title: map['title'] as String,
      isCompleted: map['isCompleted'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'isCompleted': isCompleted,
    };
  }

  SubtaskModel copyWith({String? id, String? title, bool? isCompleted}) {
    return SubtaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}
