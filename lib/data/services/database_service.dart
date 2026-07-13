import 'package:hive_flutter/hive_flutter.dart';
import '../models/task_model.dart';
import '../models/habit_model.dart';
import '../models/note_model.dart';
import '../models/event_model.dart';
import '../../core/constants/app_constants.dart';

/// LuminaFlow Database Service using Hive
/// Works on all platforms: Android, iOS, Web, Desktop
class DatabaseService {
  DatabaseService._();
  static final DatabaseService instance = DatabaseService._();

  // ─── Hive Boxes ───────────────────────────────────────────────
  late Box<Map> _tasksBox;
  late Box<Map> _habitsBox;
  late Box<Map> _notesBox;
  late Box<Map> _eventsBox;
  late Box<Map> _focusSessionsBox;
  late Box _settingsBox;

  bool _isInitialized = false;

  /// Initialize Hive and open all boxes
  Future<void> initialize() async {
    if (_isInitialized) return;

    await Hive.initFlutter();

    _tasksBox = await Hive.openBox<Map>(AppConstants.tasksBox);
    _habitsBox = await Hive.openBox<Map>(AppConstants.habitsBox);
    _notesBox = await Hive.openBox<Map>(AppConstants.notesBox);
    _eventsBox = await Hive.openBox<Map>(AppConstants.eventsBox);
    _focusSessionsBox =
        await Hive.openBox<Map>(AppConstants.focusSessionsBox);
    _settingsBox = await Hive.openBox(AppConstants.settingsBox);

    _isInitialized = true;
  }

  // ─── Tasks CRUD ───────────────────────────────────────────────

  Future<List<TaskModel>> getAllTasks() async {
    return _tasksBox.values
        .map((map) => TaskModel.fromMap(map))
        .toList();
  }

  Future<TaskModel?> getTaskById(String id) async {
    final map = _tasksBox.get(id);
    if (map == null) return null;
    return TaskModel.fromMap(map);
  }

  Future<void> saveTask(TaskModel task) async {
    await _tasksBox.put(task.id, task.toMap());
  }

  Future<void> deleteTask(String id) async {
    await _tasksBox.delete(id);
  }

  Future<void> deleteAllTasks() async {
    await _tasksBox.clear();
  }

  Stream<BoxEvent> watchTasks() => _tasksBox.watch();

  // ─── Habits CRUD ──────────────────────────────────────────────

  Future<List<HabitModel>> getAllHabits() async {
    return _habitsBox.values
        .map((map) => HabitModel.fromMap(map))
        .toList();
  }

  Future<HabitModel?> getHabitById(String id) async {
    final map = _habitsBox.get(id);
    if (map == null) return null;
    return HabitModel.fromMap(map);
  }

  Future<void> saveHabit(HabitModel habit) async {
    await _habitsBox.put(habit.id, habit.toMap());
  }

  Future<void> deleteHabit(String id) async {
    await _habitsBox.delete(id);
  }

  Stream<BoxEvent> watchHabits() => _habitsBox.watch();

  // ─── Notes CRUD ───────────────────────────────────────────────

  Future<List<NoteModel>> getAllNotes() async {
    return _notesBox.values
        .map((map) => NoteModel.fromMap(map))
        .toList();
  }

  Future<NoteModel?> getNoteById(String id) async {
    final map = _notesBox.get(id);
    if (map == null) return null;
    return NoteModel.fromMap(map);
  }

  Future<void> saveNote(NoteModel note) async {
    await _notesBox.put(note.id, note.toMap());
  }

  Future<void> deleteNote(String id) async {
    await _notesBox.delete(id);
  }

  Stream<BoxEvent> watchNotes() => _notesBox.watch();

  // ─── Events CRUD ──────────────────────────────────────────────

  Future<List<EventModel>> getAllEvents() async {
    return _eventsBox.values
        .map((map) => EventModel.fromMap(map))
        .toList();
  }

  Future<EventModel?> getEventById(String id) async {
    final map = _eventsBox.get(id);
    if (map == null) return null;
    return EventModel.fromMap(map);
  }

  Future<void> saveEvent(EventModel event) async {
    await _eventsBox.put(event.id, event.toMap());
  }

  Future<void> deleteEvent(String id) async {
    await _eventsBox.delete(id);
  }

  Stream<BoxEvent> watchEvents() => _eventsBox.watch();

  // ─── Focus Sessions ───────────────────────────────────────────

  Future<List<FocusSessionModel>> getAllFocusSessions() async {
    return _focusSessionsBox.values
        .map((map) => FocusSessionModel.fromMap(map))
        .toList();
  }

  Future<void> saveFocusSession(FocusSessionModel session) async {
    await _focusSessionsBox.put(session.id, session.toMap());
  }

  Future<void> deleteFocusSession(String id) async {
    await _focusSessionsBox.delete(id);
  }

  Stream<BoxEvent> watchFocusSessions() => _focusSessionsBox.watch();

  // ─── Settings ─────────────────────────────────────────────────

  dynamic getSetting(String key, {dynamic defaultValue}) {
    return _settingsBox.get(key, defaultValue: defaultValue);
  }

  Future<void> setSetting(String key, dynamic value) async {
    await _settingsBox.put(key, value);
  }

  Future<void> deleteSetting(String key) async {
    await _settingsBox.delete(key);
  }

  Stream<BoxEvent> watchSettings() => _settingsBox.watch();

  // ─── Backup & Restore ─────────────────────────────────────────

  /// Export all data as a map (for backup)
  Map<String, dynamic> exportAllData() {
    return {
      'version': 1,
      'exportedAt': DateTime.now().millisecondsSinceEpoch,
      'tasks': _tasksBox.values.map((m) => Map<String, dynamic>.from(m)).toList(),
      'habits': _habitsBox.values.map((m) => Map<String, dynamic>.from(m)).toList(),
      'notes': _notesBox.values.map((m) => Map<String, dynamic>.from(m)).toList(),
      'events': _eventsBox.values.map((m) => Map<String, dynamic>.from(m)).toList(),
      'focusSessions': _focusSessionsBox.values.map((m) => Map<String, dynamic>.from(m)).toList(),
    };
  }

  /// Import data from backup map
  Future<void> importAllData(Map<String, dynamic> data) async {
    final tasks = data['tasks'] as List? ?? [];
    final habits = data['habits'] as List? ?? [];
    final notes = data['notes'] as List? ?? [];
    final events = data['events'] as List? ?? [];
    final focusSessions = data['focusSessions'] as List? ?? [];

    await _tasksBox.clear();
    await _habitsBox.clear();
    await _notesBox.clear();
    await _eventsBox.clear();
    await _focusSessionsBox.clear();

    for (final task in tasks) {
      final model = TaskModel.fromMap(task as Map);
      await _tasksBox.put(model.id, model.toMap());
    }
    for (final habit in habits) {
      final model = HabitModel.fromMap(habit as Map);
      await _habitsBox.put(model.id, model.toMap());
    }
    for (final note in notes) {
      final model = NoteModel.fromMap(note as Map);
      await _notesBox.put(model.id, model.toMap());
    }
    for (final event in events) {
      final model = EventModel.fromMap(event as Map);
      await _eventsBox.put(model.id, model.toMap());
    }
    for (final session in focusSessions) {
      final model = FocusSessionModel.fromMap(session as Map);
      await _focusSessionsBox.put(model.id, model.toMap());
    }
  }

  /// Close all boxes
  Future<void> closeAll() async {
    await _tasksBox.close();
    await _habitsBox.close();
    await _notesBox.close();
    await _eventsBox.close();
    await _focusSessionsBox.close();
    await _settingsBox.close();
  }
}
