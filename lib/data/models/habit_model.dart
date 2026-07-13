import 'package:flutter/foundation.dart';

/// Habit model for LuminaFlow
@immutable
class HabitModel {
  final String id;
  final String title;
  final String? description;
  final String emoji;
  final int colorValue; // stored as int for Hive
  final String frequency; // 'daily', 'weekly'
  final List<String> completedDates; // ISO date strings (yyyy-MM-dd)
  final DateTime createdAt;
  final int order;
  final bool isArchived;
  final List<int>? weekDays; // for weekly habits: 0=Mon..6=Sun

  const HabitModel({
    required this.id,
    required this.title,
    this.description,
    this.emoji = '⭐',
    this.colorValue = 0xFF4ECDC4,
    this.frequency = 'daily',
    this.completedDates = const [],
    required this.createdAt,
    this.order = 0,
    this.isArchived = false,
    this.weekDays,
  });

  factory HabitModel.fromMap(Map<dynamic, dynamic> map) {
    final datesList = (map['completedDates'] as List?)
        ?.map((d) => d.toString())
        .toList() ?? [];
    final weekDaysList = (map['weekDays'] as List?)
        ?.map((d) => d as int)
        .toList();

    return HabitModel(
      id: map['id'] as String,
      title: map['title'] as String,
      description: map['description'] as String?,
      emoji: map['emoji'] as String? ?? '⭐',
      colorValue: map['colorValue'] as int? ?? 0xFF4ECDC4,
      frequency: map['frequency'] as String? ?? 'daily',
      completedDates: datesList,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int),
      order: map['order'] as int? ?? 0,
      isArchived: map['isArchived'] as bool? ?? false,
      weekDays: weekDaysList,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'emoji': emoji,
      'colorValue': colorValue,
      'frequency': frequency,
      'completedDates': completedDates,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'order': order,
      'isArchived': isArchived,
      'weekDays': weekDays,
    };
  }

  HabitModel copyWith({
    String? id,
    String? title,
    String? description,
    String? emoji,
    int? colorValue,
    String? frequency,
    List<String>? completedDates,
    DateTime? createdAt,
    int? order,
    bool? isArchived,
    List<int>? weekDays,
  }) {
    return HabitModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      emoji: emoji ?? this.emoji,
      colorValue: colorValue ?? this.colorValue,
      frequency: frequency ?? this.frequency,
      completedDates: completedDates ?? this.completedDates,
      createdAt: createdAt ?? this.createdAt,
      order: order ?? this.order,
      isArchived: isArchived ?? this.isArchived,
      weekDays: weekDays ?? this.weekDays,
    );
  }

  /// Today's date key
  static String _dateKey(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  /// Check if completed today
  bool get isCompletedToday => completedDates.contains(_dateKey(DateTime.now()));

  /// Check if completed on a specific date
  bool isCompletedOn(DateTime date) => completedDates.contains(_dateKey(date));

  /// Calculate current streak
  int get currentStreak {
    if (completedDates.isEmpty) return 0;

    final sortedDates = completedDates.toList()..sort();
    int streak = 0;
    DateTime checkDate = DateTime.now();

    // If not completed today, start from yesterday for streak
    if (!isCompletedToday) {
      checkDate = checkDate.subtract(const Duration(days: 1));
    }

    while (true) {
      final key = _dateKey(checkDate);
      if (sortedDates.contains(key)) {
        streak++;
        checkDate = checkDate.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }

    return streak;
  }

  /// Calculate longest streak ever
  int get longestStreak {
    if (completedDates.isEmpty) return 0;

    final sortedDates = completedDates.toList()
      ..sort()
      ..map((d) => DateTime.parse(d)).toList();

    int maxStreak = 1;
    int current = 1;

    final dates = sortedDates.map((d) => DateTime.parse(d)).toList()..sort();

    for (int i = 1; i < dates.length; i++) {
      final diff = dates[i].difference(dates[i - 1]).inDays;
      if (diff == 1) {
        current++;
        if (current > maxStreak) maxStreak = current;
      } else if (diff > 1) {
        current = 1;
      }
    }

    return maxStreak;
  }

  /// Total completions in last 7 days
  int get weeklyCompletions {
    final now = DateTime.now();
    int count = 0;
    for (int i = 0; i < 7; i++) {
      final date = now.subtract(Duration(days: i));
      if (isCompletedOn(date)) count++;
    }
    return count;
  }

  /// Total completions in last 30 days
  int get monthlyCompletions {
    final now = DateTime.now();
    int count = 0;
    for (int i = 0; i < 30; i++) {
      final date = now.subtract(Duration(days: i));
      if (isCompletedOn(date)) count++;
    }
    return count;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HabitModel && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
