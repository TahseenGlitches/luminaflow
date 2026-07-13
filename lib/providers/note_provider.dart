import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../data/models/note_model.dart';
import '../data/models/event_model.dart';
import '../data/services/database_service.dart';

const _uuid = Uuid();

// ─── Note Provider ────────────────────────────────────────────────────────────

class NoteState {
  final List<NoteModel> notes;
  final bool isLoading;
  final String searchQuery;

  const NoteState({
    this.notes = const [],
    this.isLoading = false,
    this.searchQuery = '',
  });

  NoteState copyWith({
    List<NoteModel>? notes,
    bool? isLoading,
    String? searchQuery,
  }) {
    return NoteState(
      notes: notes ?? this.notes,
      isLoading: isLoading ?? this.isLoading,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  List<NoteModel> get filteredNotes {
    var result = notes.where((n) => !n.isArchived).toList();
    if (searchQuery.isNotEmpty) {
      final query = searchQuery.toLowerCase();
      result = result
          .where((n) =>
              n.title.toLowerCase().contains(query) ||
              n.content.toLowerCase().contains(query))
          .toList();
    }
    // Pinned first, then by updated date
    result.sort((a, b) {
      if (a.isPinned && !b.isPinned) return -1;
      if (!a.isPinned && b.isPinned) return 1;
      return b.updatedAt.compareTo(a.updatedAt);
    });
    return result;
  }
}

class NoteNotifier extends StateNotifier<NoteState> {
  final DatabaseService _db;

  NoteNotifier(this._db) : super(const NoteState(isLoading: true)) {
    loadNotes();
  }

  Future<void> loadNotes() async {
    state = state.copyWith(isLoading: true);
    try {
      final notes = await _db.getAllNotes();
      state = state.copyWith(notes: notes, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<NoteModel> addNote({
    required String title,
    required String content,
    List<String> tags = const [],
    int? colorValue,
  }) async {
    final now = DateTime.now();
    final note = NoteModel(
      id: _uuid.v4(),
      title: title,
      content: content,
      createdAt: now,
      updatedAt: now,
      tags: tags,
      colorValue: colorValue,
    );
    await _db.saveNote(note);
    state = state.copyWith(notes: [note, ...state.notes]);
    return note;
  }

  Future<void> updateNote(NoteModel note) async {
    final updated = note.copyWith(updatedAt: DateTime.now());
    await _db.saveNote(updated);
    final newNotes =
        state.notes.map((n) => n.id == updated.id ? updated : n).toList();
    state = state.copyWith(notes: newNotes);
  }

  Future<void> togglePin(String id) async {
    final note = state.notes.firstWhere((n) => n.id == id);
    await updateNote(note.copyWith(isPinned: !note.isPinned));
  }

  Future<void> deleteNote(String id) async {
    await _db.deleteNote(id);
    state = state.copyWith(
      notes: state.notes.where((n) => n.id != id).toList(),
    );
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }
}

final noteProvider =
    StateNotifierProvider<NoteNotifier, NoteState>((ref) {
  return NoteNotifier(DatabaseService.instance);
});

// ─── Event Provider ───────────────────────────────────────────────────────────

class EventState {
  final List<EventModel> events;
  final bool isLoading;
  final DateTime focusedDay;

  EventState({
    this.events = const [],
    this.isLoading = false,
    DateTime? focusedDay,
  }) : focusedDay = focusedDay ?? DateTime.now();

  EventState copyWith({
    List<EventModel>? events,
    bool? isLoading,
    DateTime? focusedDay,
  }) {
    return EventState(
      events: events ?? this.events,
      isLoading: isLoading ?? this.isLoading,
      focusedDay: focusedDay ?? this.focusedDay,
    );
  }

  List<EventModel> eventsForDay(DateTime day) {
    return events.where((e) {
      return e.startTime.year == day.year &&
          e.startTime.month == day.month &&
          e.startTime.day == day.day;
    }).toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));
  }

  List<EventModel> get todayEvents => eventsForDay(DateTime.now());

  Map<DateTime, List<EventModel>> get eventsByDay {
    final map = <DateTime, List<EventModel>>{};
    for (final event in events) {
      final day = DateTime(
        event.startTime.year,
        event.startTime.month,
        event.startTime.day,
      );
      map[day] = [...(map[day] ?? []), event];
    }
    return map;
  }
}

class EventNotifier extends StateNotifier<EventState> {
  final DatabaseService _db;

  EventNotifier(this._db) : super(EventState(isLoading: true)) {
    loadEvents();
  }

  Future<void> loadEvents() async {
    state = state.copyWith(isLoading: true);
    try {
      final events = await _db.getAllEvents();
      state = state.copyWith(events: events, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<EventModel> addEvent({
    required String title,
    String? description,
    required DateTime startTime,
    required DateTime endTime,
    bool isAllDay = false,
    int colorValue = 0xFF4ECDC4,
    String? location,
    bool hasReminder = false,
    int? reminderMinutes,
  }) async {
    final event = EventModel(
      id: _uuid.v4(),
      title: title,
      description: description,
      startTime: startTime,
      endTime: endTime,
      isAllDay: isAllDay,
      colorValue: colorValue,
      location: location,
      hasReminder: hasReminder,
      reminderMinutes: reminderMinutes,
    );
    await _db.saveEvent(event);
    state = state.copyWith(events: [...state.events, event]);
    return event;
  }

  Future<void> updateEvent(EventModel event) async {
    await _db.saveEvent(event);
    final updated =
        state.events.map((e) => e.id == event.id ? event : e).toList();
    state = state.copyWith(events: updated);
  }

  Future<void> deleteEvent(String id) async {
    await _db.deleteEvent(id);
    state = state.copyWith(
      events: state.events.where((e) => e.id != id).toList(),
    );
  }

  void setFocusedDay(DateTime day) {
    state = state.copyWith(focusedDay: day);
  }
}

final eventProvider =
    StateNotifierProvider<EventNotifier, EventState>((ref) {
  return EventNotifier(DatabaseService.instance);
});

// ─── Focus Provider ───────────────────────────────────────────────────────────

enum FocusTimerStatus { idle, running, paused, breakTime }

class FocusState {
  final List<FocusSessionModel> sessions;
  final FocusTimerStatus status;
  final int remainingSeconds;
  final int totalSeconds;
  final String sessionType; // 'focus', 'short_break', 'long_break'
  final int pomodoroCount;
  final int focusDurationMinutes;
  final int shortBreakMinutes;
  final int longBreakMinutes;

  const FocusState({
    this.sessions = const [],
    this.status = FocusTimerStatus.idle,
    this.remainingSeconds = 25 * 60,
    this.totalSeconds = 25 * 60,
    this.sessionType = 'focus',
    this.pomodoroCount = 0,
    this.focusDurationMinutes = 25,
    this.shortBreakMinutes = 5,
    this.longBreakMinutes = 15,
  });

  FocusState copyWith({
    List<FocusSessionModel>? sessions,
    FocusTimerStatus? status,
    int? remainingSeconds,
    int? totalSeconds,
    String? sessionType,
    int? pomodoroCount,
    int? focusDurationMinutes,
    int? shortBreakMinutes,
    int? longBreakMinutes,
  }) {
    return FocusState(
      sessions: sessions ?? this.sessions,
      status: status ?? this.status,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      totalSeconds: totalSeconds ?? this.totalSeconds,
      sessionType: sessionType ?? this.sessionType,
      pomodoroCount: pomodoroCount ?? this.pomodoroCount,
      focusDurationMinutes:
          focusDurationMinutes ?? this.focusDurationMinutes,
      shortBreakMinutes: shortBreakMinutes ?? this.shortBreakMinutes,
      longBreakMinutes: longBreakMinutes ?? this.longBreakMinutes,
    );
  }

  double get progress =>
      totalSeconds > 0 ? 1 - (remainingSeconds / totalSeconds) : 0;

  String get formattedTime {
    final minutes = remainingSeconds ~/ 60;
    final seconds = remainingSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  int get todayFocusMinutes {
    final now = DateTime.now();
    return sessions
        .where((s) =>
            s.isCompleted &&
            s.sessionType == 'focus' &&
            s.startTime.year == now.year &&
            s.startTime.month == now.month &&
            s.startTime.day == now.day)
        .fold(0, (sum, s) => sum + s.durationMinutes);
  }

  int get totalFocusSessions => sessions.where((s) => s.isCompleted && s.sessionType == 'focus').length;
}

class FocusNotifier extends StateNotifier<FocusState> {
  final DatabaseService _db;

  FocusNotifier(this._db) : super(const FocusState()) {
    _loadSessions();
    _loadSettings();
  }

  Future<void> _loadSessions() async {
    try {
      final sessions = await _db.getAllFocusSessions();
      state = state.copyWith(sessions: sessions);
    } catch (e) {
      // ignore
    }
  }

  Future<void> _loadSettings() async {
    final focus = _db.getSetting('focus_duration', defaultValue: 25) as int;
    final short = _db.getSetting('short_break_duration', defaultValue: 5) as int;
    final long = _db.getSetting('long_break_duration', defaultValue: 15) as int;
    state = state.copyWith(
      focusDurationMinutes: focus,
      shortBreakMinutes: short,
      longBreakMinutes: long,
      remainingSeconds: focus * 60,
      totalSeconds: focus * 60,
    );
  }

  void startTimer() {
    state = state.copyWith(status: FocusTimerStatus.running);
  }

  void pauseTimer() {
    state = state.copyWith(status: FocusTimerStatus.paused);
  }

  void resumeTimer() {
    state = state.copyWith(status: FocusTimerStatus.running);
  }

  void tick() {
    if (state.status != FocusTimerStatus.running) return;
    if (state.remainingSeconds > 0) {
      state = state.copyWith(remainingSeconds: state.remainingSeconds - 1);
    } else {
      _onTimerComplete();
    }
  }

  Future<void> _onTimerComplete() async {
    // Save session
    final session = FocusSessionModel(
      id: _uuid.v4(),
      startTime:
          DateTime.now().subtract(Duration(seconds: state.totalSeconds)),
      durationMinutes: state.totalSeconds ~/ 60,
      sessionType: state.sessionType,
      isCompleted: true,
      endTime: DateTime.now(),
    );
    await _db.saveFocusSession(session);

    int newPomodoroCount = state.pomodoroCount;
    String nextSessionType;
    int nextDuration;

    if (state.sessionType == 'focus') {
      newPomodoroCount++;
      if (newPomodoroCount % 4 == 0) {
        nextSessionType = 'long_break';
        nextDuration = state.longBreakMinutes * 60;
      } else {
        nextSessionType = 'short_break';
        nextDuration = state.shortBreakMinutes * 60;
      }
    } else {
      nextSessionType = 'focus';
      nextDuration = state.focusDurationMinutes * 60;
    }

    state = state.copyWith(
      sessions: [...state.sessions, session],
      status: FocusTimerStatus.breakTime,
      sessionType: nextSessionType,
      remainingSeconds: nextDuration,
      totalSeconds: nextDuration,
      pomodoroCount: newPomodoroCount,
    );
  }

  void resetTimer() {
    final duration = state.sessionType == 'focus'
        ? state.focusDurationMinutes * 60
        : state.sessionType == 'short_break'
            ? state.shortBreakMinutes * 60
            : state.longBreakMinutes * 60;

    state = state.copyWith(
      status: FocusTimerStatus.idle,
      remainingSeconds: duration,
      totalSeconds: duration,
    );
  }

  void switchSessionType(String type) {
    int duration;
    switch (type) {
      case 'focus':
        duration = state.focusDurationMinutes * 60;
        break;
      case 'short_break':
        duration = state.shortBreakMinutes * 60;
        break;
      case 'long_break':
        duration = state.longBreakMinutes * 60;
        break;
      default:
        duration = state.focusDurationMinutes * 60;
    }

    state = state.copyWith(
      status: FocusTimerStatus.idle,
      sessionType: type,
      remainingSeconds: duration,
      totalSeconds: duration,
    );
  }

  Future<void> updateDurations({
    int? focusMinutes,
    int? shortBreakMinutes,
    int? longBreakMinutes,
  }) async {
    final focus = focusMinutes ?? state.focusDurationMinutes;
    final short = shortBreakMinutes ?? state.shortBreakMinutes;
    final long = longBreakMinutes ?? state.longBreakMinutes;

    await _db.setSetting('focus_duration', focus);
    await _db.setSetting('short_break_duration', short);
    await _db.setSetting('long_break_duration', long);

    state = state.copyWith(
      focusDurationMinutes: focus,
      shortBreakMinutes: short,
      longBreakMinutes: long,
    );
  }
}

final focusProvider =
    StateNotifierProvider<FocusNotifier, FocusState>((ref) {
  return FocusNotifier(DatabaseService.instance);
});
