import 'package:flutter/foundation.dart';

/// Calendar Event model for LuminaFlow Horizon Calendar
@immutable
class EventModel {
  final String id;
  final String title;
  final String? description;
  final DateTime startTime;
  final DateTime endTime;
  final bool isAllDay;
  final int colorValue;
  final String? location;
  final bool hasReminder;
  final int? reminderMinutes;
  final String? recurrence;

  const EventModel({
    required this.id,
    required this.title,
    this.description,
    required this.startTime,
    required this.endTime,
    this.isAllDay = false,
    this.colorValue = 0xFF4ECDC4,
    this.location,
    this.hasReminder = false,
    this.reminderMinutes,
    this.recurrence,
  });

  factory EventModel.fromMap(Map<dynamic, dynamic> map) {
    return EventModel(
      id: map['id'] as String,
      title: map['title'] as String,
      description: map['description'] as String?,
      startTime:
          DateTime.fromMillisecondsSinceEpoch(map['startTime'] as int),
      endTime: DateTime.fromMillisecondsSinceEpoch(map['endTime'] as int),
      isAllDay: map['isAllDay'] as bool? ?? false,
      colorValue: map['colorValue'] as int? ?? 0xFF4ECDC4,
      location: map['location'] as String?,
      hasReminder: map['hasReminder'] as bool? ?? false,
      reminderMinutes: map['reminderMinutes'] as int?,
      recurrence: map['recurrence'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'startTime': startTime.millisecondsSinceEpoch,
      'endTime': endTime.millisecondsSinceEpoch,
      'isAllDay': isAllDay,
      'colorValue': colorValue,
      'location': location,
      'hasReminder': hasReminder,
      'reminderMinutes': reminderMinutes,
      'recurrence': recurrence,
    };
  }

  EventModel copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? startTime,
    DateTime? endTime,
    bool? isAllDay,
    int? colorValue,
    String? location,
    bool? hasReminder,
    int? reminderMinutes,
    String? recurrence,
  }) {
    return EventModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      isAllDay: isAllDay ?? this.isAllDay,
      colorValue: colorValue ?? this.colorValue,
      location: location ?? this.location,
      hasReminder: hasReminder ?? this.hasReminder,
      reminderMinutes: reminderMinutes ?? this.reminderMinutes,
      recurrence: recurrence ?? this.recurrence,
    );
  }

  /// Duration in minutes
  int get durationMinutes => endTime.difference(startTime).inMinutes;

  /// Check if event is happening now
  bool get isHappeningNow {
    final now = DateTime.now();
    return now.isAfter(startTime) && now.isBefore(endTime);
  }

  /// Check if event is today
  bool get isToday {
    final now = DateTime.now();
    return startTime.year == now.year &&
        startTime.month == now.month &&
        startTime.day == now.day;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EventModel && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

/// Focus Session model for Deep Focus timer
@immutable
class FocusSessionModel {
  final String id;
  final DateTime startTime;
  final int durationMinutes;
  final String? taskId;
  final String sessionType; // 'focus', 'short_break', 'long_break'
  final bool isCompleted;
  final DateTime? endTime;

  const FocusSessionModel({
    required this.id,
    required this.startTime,
    required this.durationMinutes,
    this.taskId,
    this.sessionType = 'focus',
    this.isCompleted = false,
    this.endTime,
  });

  factory FocusSessionModel.fromMap(Map<dynamic, dynamic> map) {
    return FocusSessionModel(
      id: map['id'] as String,
      startTime:
          DateTime.fromMillisecondsSinceEpoch(map['startTime'] as int),
      durationMinutes: map['durationMinutes'] as int,
      taskId: map['taskId'] as String?,
      sessionType: map['sessionType'] as String? ?? 'focus',
      isCompleted: map['isCompleted'] as bool? ?? false,
      endTime: map['endTime'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['endTime'] as int)
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'startTime': startTime.millisecondsSinceEpoch,
      'durationMinutes': durationMinutes,
      'taskId': taskId,
      'sessionType': sessionType,
      'isCompleted': isCompleted,
      'endTime': endTime?.millisecondsSinceEpoch,
    };
  }

  FocusSessionModel copyWith({
    String? id,
    DateTime? startTime,
    int? durationMinutes,
    String? taskId,
    String? sessionType,
    bool? isCompleted,
    DateTime? endTime,
  }) {
    return FocusSessionModel(
      id: id ?? this.id,
      startTime: startTime ?? this.startTime,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      taskId: taskId ?? this.taskId,
      sessionType: sessionType ?? this.sessionType,
      isCompleted: isCompleted ?? this.isCompleted,
      endTime: endTime ?? this.endTime,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FocusSessionModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
