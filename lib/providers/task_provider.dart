import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../data/models/task_model.dart';
import '../data/services/database_service.dart';
import '../core/constants/app_constants.dart';

const _uuid = Uuid();

/// Task filter options
enum TaskFilter { all, today, upcoming, completed }

/// Task sort options
enum TaskSort { createdAt, dueDate, priority, title }

/// Task state
class TaskState {
  final List<TaskModel> tasks;
  final bool isLoading;
  final TaskFilter filter;
  final TaskSort sort;
  final String searchQuery;

  const TaskState({
    this.tasks = const [],
    this.isLoading = false,
    this.filter = TaskFilter.all,
    this.sort = TaskSort.createdAt,
    this.searchQuery = '',
  });

  TaskState copyWith({
    List<TaskModel>? tasks,
    bool? isLoading,
    TaskFilter? filter,
    TaskSort? sort,
    String? searchQuery,
  }) {
    return TaskState(
      tasks: tasks ?? this.tasks,
      isLoading: isLoading ?? this.isLoading,
      filter: filter ?? this.filter,
      sort: sort ?? this.sort,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  /// Filtered and sorted tasks
  List<TaskModel> get filteredTasks {
    var result = tasks.where((t) => !t.isCompleted).toList();

    // Apply search
    if (searchQuery.isNotEmpty) {
      final query = searchQuery.toLowerCase();
      result = result
          .where((t) =>
              t.title.toLowerCase().contains(query) ||
              (t.description?.toLowerCase().contains(query) ?? false))
          .toList();
    }

    // Apply filter
    switch (filter) {
      case TaskFilter.today:
        result = result.where((t) => t.isDueToday).toList();
        break;
      case TaskFilter.upcoming:
        result = result
            .where((t) =>
                t.dueDate != null && t.dueDate!.isAfter(DateTime.now()))
            .toList();
        break;
      case TaskFilter.completed:
        result = tasks.where((t) => t.isCompleted).toList();
        break;
      case TaskFilter.all:
        break;
    }

    // Apply sort
    switch (sort) {
      case TaskSort.dueDate:
        result.sort((a, b) {
          if (a.dueDate == null && b.dueDate == null) return 0;
          if (a.dueDate == null) return 1;
          if (b.dueDate == null) return -1;
          return a.dueDate!.compareTo(b.dueDate!);
        });
        break;
      case TaskSort.priority:
        const priorityOrder = {'high': 0, 'medium': 1, 'low': 2};
        result.sort((a, b) => (priorityOrder[a.priority] ?? 1)
            .compareTo(priorityOrder[b.priority] ?? 1));
        break;
      case TaskSort.title:
        result.sort((a, b) => a.title.compareTo(b.title));
        break;
      case TaskSort.createdAt:
        result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
    }

    return result;
  }

  /// Today's tasks
  List<TaskModel> get todayTasks =>
      tasks.where((t) => t.isDueToday && !t.isCompleted).toList();

  /// Overdue tasks
  List<TaskModel> get overdueTasks =>
      tasks.where((t) => t.isOverdue).toList();

  /// Completed today
  List<TaskModel> get completedToday {
    final now = DateTime.now();
    return tasks.where((t) {
      if (!t.isCompleted || t.completedAt == null) return false;
      return t.completedAt!.year == now.year &&
          t.completedAt!.month == now.month &&
          t.completedAt!.day == now.day;
    }).toList();
  }

  /// Task completion rate (last 7 days)
  double get weeklyCompletionRate {
    final now = DateTime.now();
    final weekAgo = now.subtract(const Duration(days: 7));
    final relevantTasks = tasks.where((t) => t.createdAt.isAfter(weekAgo));
    if (relevantTasks.isEmpty) return 0;
    final completed = relevantTasks.where((t) => t.isCompleted).length;
    return completed / relevantTasks.length;
  }
}

/// Task StateNotifier
class TaskNotifier extends StateNotifier<TaskState> {
  final DatabaseService _db;

  TaskNotifier(this._db) : super(const TaskState(isLoading: true)) {
    loadTasks();
  }

  Future<void> loadTasks() async {
    state = state.copyWith(isLoading: true);
    try {
      final tasks = await _db.getAllTasks();
      tasks.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      state = state.copyWith(tasks: tasks, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }
  }

  /// Add a new task with NLP parsing
  Future<TaskModel> addTask({
    required String title,
    String? description,
    DateTime? dueDate,
    String priority = 'medium',
    List<SubtaskModel> subtasks = const [],
    String? recurrence,
    String? category,
    int? estimatedMinutes,
    List<String> tags = const [],
  }) async {
    final task = TaskModel(
      id: _uuid.v4(),
      title: title,
      description: description,
      dueDate: dueDate,
      priority: priority,
      createdAt: DateTime.now(),
      subtasks: subtasks,
      recurrence: recurrence,
      category: category,
      estimatedMinutes: estimatedMinutes,
      tags: tags,
    );

    await _db.saveTask(task);
    state = state.copyWith(tasks: [task, ...state.tasks]);
    return task;
  }

  /// Update task
  Future<void> updateTask(TaskModel task) async {
    await _db.saveTask(task);
    final updated = state.tasks.map((t) => t.id == task.id ? task : t).toList();
    state = state.copyWith(tasks: updated);
  }

  /// Toggle task completion
  Future<void> toggleCompletion(String id) async {
    final task = state.tasks.firstWhere((t) => t.id == id);
    final updated = task.copyWith(
      isCompleted: !task.isCompleted,
      completedAt: !task.isCompleted ? DateTime.now() : null,
      clearCompletedAt: task.isCompleted,
    );
    await updateTask(updated);
  }

  /// Delete task
  Future<void> deleteTask(String id) async {
    await _db.deleteTask(id);
    state = state.copyWith(
      tasks: state.tasks.where((t) => t.id != id).toList(),
    );
  }

  /// Update subtask completion
  Future<void> toggleSubtask(String taskId, String subtaskId) async {
    final task = state.tasks.firstWhere((t) => t.id == taskId);
    final subtasks = task.subtasks.map((s) {
      if (s.id == subtaskId) return s.copyWith(isCompleted: !s.isCompleted);
      return s;
    }).toList();
    await updateTask(task.copyWith(subtasks: subtasks));
  }

  /// Parse natural language for task properties
  static Map<String, dynamic> parseNaturalLanguage(String text) {
    String title = text;
    DateTime? dueDate;
    String? recurrence;
    String priority = AppConstants.priorityMedium;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Parse dates
    if (text.toLowerCase().contains('today')) {
      dueDate = today;
      title = title.replaceAll(RegExp(r'\btoday\b', caseSensitive: false), '').trim();
    } else if (text.toLowerCase().contains('tomorrow')) {
      dueDate = today.add(const Duration(days: 1));
      title = title.replaceAll(RegExp(r'\btomorrow\b', caseSensitive: false), '').trim();
    } else if (text.toLowerCase().contains('next week')) {
      dueDate = today.add(const Duration(days: 7));
      title = title.replaceAll(RegExp(r'\bnext week\b', caseSensitive: false), '').trim();
    }

    // Parse recurrence
    if (text.toLowerCase().contains('every day') ||
        text.toLowerCase().contains('daily')) {
      recurrence = 'daily';
      title = title
          .replaceAll(RegExp(r'\bevery day\b', caseSensitive: false), '')
          .replaceAll(RegExp(r'\bdaily\b', caseSensitive: false), '')
          .trim();
    } else if (text.toLowerCase().contains('every week') ||
        text.toLowerCase().contains('weekly')) {
      recurrence = 'weekly';
      title = title
          .replaceAll(RegExp(r'\bevery week\b', caseSensitive: false), '')
          .replaceAll(RegExp(r'\bweekly\b', caseSensitive: false), '')
          .trim();
    }

    // Parse priority
    if (text.toLowerCase().contains('urgent') ||
        text.toLowerCase().contains('!high') ||
        text.contains('!!!')) {
      priority = 'high';
      title = title
          .replaceAll(RegExp(r'\burgent\b', caseSensitive: false), '')
          .replaceAll('!high', '')
          .replaceAll('!!!', '')
          .trim();
    } else if (text.toLowerCase().contains('!low') || text.contains('!!')) {
      priority = 'low';
      title = title.replaceAll('!low', '').replaceAll('!!', '').trim();
    }

    // Clean up title
    title = title.trim();

    return {
      'title': title.isNotEmpty ? title : text,
      'dueDate': dueDate,
      'recurrence': recurrence,
      'priority': priority,
    };
  }

  /// Set filter
  void setFilter(TaskFilter filter) {
    state = state.copyWith(filter: filter);
  }

  /// Set sort
  void setSort(TaskSort sort) {
    state = state.copyWith(sort: sort);
  }

  /// Set search query
  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }
}

/// Task provider
final taskProvider = StateNotifierProvider<TaskNotifier, TaskState>((ref) {
  return TaskNotifier(DatabaseService.instance);
});
