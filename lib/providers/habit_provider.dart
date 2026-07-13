import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../data/models/habit_model.dart';
import '../data/services/database_service.dart';

const _uuid = Uuid();

class HabitState {
  final List<HabitModel> habits;
  final bool isLoading;

  const HabitState({
    this.habits = const [],
    this.isLoading = false,
  });

  HabitState copyWith({List<HabitModel>? habits, bool? isLoading}) {
    return HabitState(
      habits: habits ?? this.habits,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  List<HabitModel> get activeHabits =>
      habits.where((h) => !h.isArchived).toList()
        ..sort((a, b) => a.order.compareTo(b.order));

  int get completedTodayCount =>
      habits.where((h) => !h.isArchived && h.isCompletedToday).length;

  int get totalActiveCount => habits.where((h) => !h.isArchived).length;

  double get todayCompletionRate {
    if (totalActiveCount == 0) return 0;
    return completedTodayCount / totalActiveCount;
  }
}

class HabitNotifier extends StateNotifier<HabitState> {
  final DatabaseService _db;

  HabitNotifier(this._db) : super(const HabitState(isLoading: true)) {
    loadHabits();
  }

  Future<void> loadHabits() async {
    state = state.copyWith(isLoading: true);
    try {
      final habits = await _db.getAllHabits();
      state = state.copyWith(habits: habits, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<HabitModel> addHabit({
    required String title,
    String? description,
    String emoji = '⭐',
    int colorValue = 0xFF4ECDC4,
    String frequency = 'daily',
    List<int>? weekDays,
  }) async {
    final habit = HabitModel(
      id: _uuid.v4(),
      title: title,
      description: description,
      emoji: emoji,
      colorValue: colorValue,
      frequency: frequency,
      createdAt: DateTime.now(),
      order: state.habits.length,
      weekDays: weekDays,
    );

    await _db.saveHabit(habit);
    state = state.copyWith(habits: [...state.habits, habit]);
    return habit;
  }

  Future<void> updateHabit(HabitModel habit) async {
    await _db.saveHabit(habit);
    final updated =
        state.habits.map((h) => h.id == habit.id ? habit : h).toList();
    state = state.copyWith(habits: updated);
  }

  Future<void> toggleCompletion(String id) async {
    final habit = state.habits.firstWhere((h) => h.id == id);
    final today = _today();
    List<String> updatedDates;

    if (habit.isCompletedToday) {
      updatedDates = habit.completedDates.where((d) => d != today).toList();
    } else {
      updatedDates = [...habit.completedDates, today];
    }

    final updated = habit.copyWith(completedDates: updatedDates);
    await updateHabit(updated);
  }

  Future<void> deleteHabit(String id) async {
    await _db.deleteHabit(id);
    state = state.copyWith(
      habits: state.habits.where((h) => h.id != id).toList(),
    );
  }

  Future<void> archiveHabit(String id) async {
    final habit = state.habits.firstWhere((h) => h.id == id);
    await updateHabit(habit.copyWith(isArchived: true));
  }

  static String _today() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }
}

final habitProvider =
    StateNotifierProvider<HabitNotifier, HabitState>((ref) {
  return HabitNotifier(DatabaseService.instance);
});
