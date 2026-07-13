import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants/app_constants.dart';
import '../data/services/database_service.dart';

/// Theme state
class ThemeState {
  final ThemeMode themeMode;
  final Color seedColor;
  final bool clarityMode;
  final double energyLevel;
  final String userName;

  const ThemeState({
    this.themeMode = ThemeMode.dark,
    this.seedColor = const Color(0xFF4ECDC4),
    this.clarityMode = false,
    this.energyLevel = 0.7,
    this.userName = '',
  });

  ThemeState copyWith({
    ThemeMode? themeMode,
    Color? seedColor,
    bool? clarityMode,
    double? energyLevel,
    String? userName,
  }) {
    return ThemeState(
      themeMode: themeMode ?? this.themeMode,
      seedColor: seedColor ?? this.seedColor,
      clarityMode: clarityMode ?? this.clarityMode,
      energyLevel: energyLevel ?? this.energyLevel,
      userName: userName ?? this.userName,
    );
  }
}

/// Theme StateNotifier
class ThemeNotifier extends StateNotifier<ThemeState> {
  final DatabaseService _db;

  ThemeNotifier(this._db) : super(const ThemeState()) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final themeModeIndex = _db.getSetting(
      AppConstants.keyThemeMode,
      defaultValue: 0,
    ) as int;
    final seedColorValue = _db.getSetting(
      AppConstants.keySeedColor,
      defaultValue: 0xFF4ECDC4,
    ) as int;
    final clarityMode = _db.getSetting(
      AppConstants.keyClarityMode,
      defaultValue: false,
    ) as bool;
    final energyLevel = _db.getSetting(
      AppConstants.keyEnergyLevel,
      defaultValue: 0.7,
    ) as double;
    final userName = _db.getSetting(
      AppConstants.keyUserName,
      defaultValue: '',
    ) as String;

    state = ThemeState(
      themeMode: ThemeMode.values[themeModeIndex],
      seedColor: Color(seedColorValue),
      clarityMode: clarityMode,
      energyLevel: energyLevel,
      userName: userName,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _db.setSetting(AppConstants.keyThemeMode, mode.index);
    state = state.copyWith(themeMode: mode);
  }

  Future<void> toggleTheme() async {
    final newMode = state.themeMode == ThemeMode.dark
        ? ThemeMode.light
        : ThemeMode.dark;
    await setThemeMode(newMode);
  }

  Future<void> setSeedColor(Color color) async {
    await _db.setSetting(AppConstants.keySeedColor, color.value);
    state = state.copyWith(seedColor: color);
  }

  Future<void> setClarityMode(bool enabled) async {
    await _db.setSetting(AppConstants.keyClarityMode, enabled);
    state = state.copyWith(clarityMode: enabled);
  }

  Future<void> setEnergyLevel(double level) async {
    await _db.setSetting(AppConstants.keyEnergyLevel, level);
    state = state.copyWith(energyLevel: level);
  }

  Future<void> setUserName(String name) async {
    await _db.setSetting(AppConstants.keyUserName, name);
    state = state.copyWith(userName: name);
  }
}

/// Theme provider
final themeProvider = StateNotifierProvider<ThemeNotifier, ThemeState>((ref) {
  return ThemeNotifier(DatabaseService.instance);
});
