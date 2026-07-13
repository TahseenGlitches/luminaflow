/// LuminaFlow App Constants
class AppConstants {
  AppConstants._();

  // ─── App Info ─────────────────────────────────────────────────
  static const String appName = 'LuminaFlow';
  static const String appTagline = 'Calm Clarity. Daily Flow.';
  static const String appVersion = '1.0.0';

  // ─── Hive Box Names ───────────────────────────────────────────
  static const String tasksBox = 'tasks_box';
  static const String habitsBox = 'habits_box';
  static const String notesBox = 'notes_box';
  static const String eventsBox = 'events_box';
  static const String focusSessionsBox = 'focus_sessions_box';
  static const String settingsBox = 'settings_box';

  // ─── Settings Keys ────────────────────────────────────────────
  static const String keyThemeMode = 'theme_mode';
  static const String keySeedColor = 'seed_color';
  static const String keyUserName = 'user_name';
  static const String keyOnboardingComplete = 'onboarding_complete';
  static const String keyEnergyLevel = 'energy_level';
  static const String keyClarityMode = 'clarity_mode';
  static const String keyDailyReminderTime = 'daily_reminder_time';
  static const String keyFocusDuration = 'focus_duration';
  static const String keyShortBreakDuration = 'short_break_duration';
  static const String keyLongBreakDuration = 'long_break_duration';

  // ─── Durations ────────────────────────────────────────────────
  static const int defaultFocusMinutes = 25;
  static const int defaultShortBreakMinutes = 5;
  static const int defaultLongBreakMinutes = 15;
  static const int pomodorosBeforeLongBreak = 4;

  // ─── Animation Durations ──────────────────────────────────────
  static const Duration animFast = Duration(milliseconds: 200);
  static const Duration animMedium = Duration(milliseconds: 300);
  static const Duration animSlow = Duration(milliseconds: 450);
  static const Duration animBreathing = Duration(seconds: 4);

  // ─── Daily Quotes ─────────────────────────────────────────────
  static const List<String> dailyQuotes = [
    'The present moment is the only moment available to us, and it is the door to all moments.',
    'Within you, there is a stillness and a sanctuary to which you can retreat at any time.',
    'Your calm mind is the ultimate weapon against your challenges.',
    'Almost everything will work again if you unplug it for a few minutes, including you.',
    'In the middle of difficulty lies opportunity.',
    'Peace comes from within. Do not seek it without.',
    'The quieter you become, the more you are able to hear.',
    'Slow down and everything you are chasing will come around and catch you.',
    'You don\'t have to control your thoughts. You just have to stop letting them control you.',
    'Breathe. You are enough. You have enough. You do enough.',
    'A year from now you will have wished you had started today.',
    'The best time for new beginnings is now.',
    'Small steps in the right direction are better than big leaps in the wrong one.',
    'Your daily routine is the architecture of your life.',
    'Be gentle with yourself. You are a child of the universe.',
    'The only way to do great work is to love what you do.',
    'Progress, not perfection.',
    'Every moment is a fresh beginning.',
    'Let your joy be in your journey, not in some distant goal.',
    'Clarity comes from engagement, not thought.',
    'Focus on what you can control, release what you cannot.',
    'Today\'s efforts are tomorrow\'s results.',
    'The secret to getting ahead is getting started.',
    'Nourish your mind like you nourish your body.',
    'Rest when you\'re weary. Refresh and renew yourself.',
    'Gratitude turns what we have into enough.',
    'You are capable of amazing things.',
    'One step at a time is all it takes to get you there.',
    'The art of being happy lies in the power of extracting happiness from common things.',
    'Flow with whatever may happen and let your mind be free.',
  ];

  // ─── Breathing Exercises ──────────────────────────────────────
  static const List<Map<String, dynamic>> breathingExercises = [
    {
      'name': 'Box Breathing',
      'description': 'Inhale, hold, exhale, hold — each for 4 seconds',
      'inhale': 4,
      'holdIn': 4,
      'exhale': 4,
      'holdOut': 4,
      'cycles': 4,
      'color': 0xFF4ECDC4,
    },
    {
      'name': '4-7-8 Breathing',
      'description': 'Ancient technique to calm the nervous system',
      'inhale': 4,
      'holdIn': 7,
      'exhale': 8,
      'holdOut': 0,
      'cycles': 4,
      'color': 0xFFA78BFA,
    },
    {
      'name': 'Calming Breath',
      'description': 'Simple two-part breath to find your center',
      'inhale': 4,
      'holdIn': 0,
      'exhale': 6,
      'holdOut': 0,
      'cycles': 6,
      'color': 0xFF89B4A0,
    },
    {
      'name': 'Energizing Breath',
      'description': 'Quick technique to boost focus and energy',
      'inhale': 2,
      'holdIn': 0,
      'exhale': 2,
      'holdOut': 0,
      'cycles': 10,
      'color': 0xFFC9A96E,
    },
  ];

  // ─── Task Priorities ──────────────────────────────────────────
  static const String priorityHigh = 'high';
  static const String priorityMedium = 'medium';
  static const String priorityLow = 'low';

  // ─── Habit Frequencies ───────────────────────────────────────
  static const String frequencyDaily = 'daily';
  static const String frequencyWeekly = 'weekly';

  // ─── Habit Emojis ─────────────────────────────────────────────
  static const List<String> habitEmojis = [
    '🏃', '💧', '📚', '🧘', '💪', '🥗', '😴', '✍️',
    '🎨', '🎵', '🌿', '☀️', '🏊', '🚴', '🧠', '❤️',
    '🌙', '⭐', '🔥', '🌊', '🍎', '🧴', '💊', '🎯',
    '🌸', '🦋', '🌱', '🦉', '⚡', '🎶', '🏆', '✨',
  ];

  // ─── Note Colors ─────────────────────────────────────────────
  static const List<int> noteColors = [
    0x00000000, // transparent (default)
    0xFF1E2640,
    0xFF1A2A20,
    0xFF2A1A2A,
    0xFF2A2010,
    0xFF1A1E2A,
    0xFF2A1A1A,
  ];

  // ─── Event Colors ─────────────────────────────────────────────
  static const List<int> eventColors = [
    0xFF4ECDC4,
    0xFF6BDEA0,
    0xFFFF6B9D,
    0xFFC9A96E,
    0xFFA78BFA,
    0xFF60A5FA,
    0xFFFF6B6B,
    0xFFFFD93D,
  ];
}
