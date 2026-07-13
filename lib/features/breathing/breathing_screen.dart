import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

class BreathingScreen extends StatefulWidget {
  const BreathingScreen({super.key});

  @override
  State<BreathingScreen> createState() => _BreathingScreenState();
}

class _BreathingScreenState extends State<BreathingScreen>
    with TickerProviderStateMixin {
  late AnimationController _circleController;
  late Animation<double> _circleScale;
  late AnimationController _opacityController;

  int _selectedExercise = 0;
  bool _isRunning = false;
  String _phase = 'Tap to begin';
  int _currentCycle = 0;
  Timer? _phaseTimer;
  int _remainingSeconds = 0;

  Map<String, dynamic> get _exercise =>
      AppConstants.breathingExercises[_selectedExercise];

  @override
  void initState() {
    super.initState();
    _circleController = AnimationController(vsync: this, duration: const Duration(seconds: 4));
    _opacityController = AnimationController(vsync: this, duration: const Duration(milliseconds: 500), value: 1.0);
    _circleScale = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _circleController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _circleController.dispose();
    _opacityController.dispose();
    _phaseTimer?.cancel();
    super.dispose();
  }

  void _startExercise() {
    if (_isRunning) {
      _stopExercise();
      return;
    }
    setState(() {
      _isRunning = true;
      _currentCycle = 0;
    });
    HapticFeedback.mediumImpact();
    _runPhase('inhale');
  }

  void _stopExercise() {
    _phaseTimer?.cancel();
    _circleController.stop();
    _circleController.value = 0.5;
    setState(() {
      _isRunning = false;
      _phase = 'Tap to begin';
      _currentCycle = 0;
    });
  }

  void _runPhase(String phase) {
    if (!_isRunning) return;

    int duration;
    String label;

    switch (phase) {
      case 'inhale':
        duration = _exercise['inhale'] as int;
        label = 'Inhale';
        _circleController.forward(from: _circleController.value);
        break;
      case 'holdIn':
        duration = _exercise['holdIn'] as int;
        label = 'Hold';
        break;
      case 'exhale':
        duration = _exercise['exhale'] as int;
        label = 'Exhale';
        _circleController.reverse(from: _circleController.value);
        break;
      case 'holdOut':
        duration = _exercise['holdOut'] as int;
        label = 'Hold';
        break;
      default:
        return;
    }

    if (duration == 0) {
      _nextPhase(phase);
      return;
    }

    setState(() {
      _phase = label;
      _remainingSeconds = duration;
    });

    _phaseTimer?.cancel();
    _phaseTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 1) {
        setState(() => _remainingSeconds--);
      } else {
        timer.cancel();
        _nextPhase(phase);
      }
    });
  }

  void _nextPhase(String currentPhase) {
    if (!_isRunning) return;
    switch (currentPhase) {
      case 'inhale':
        if ((_exercise['holdIn'] as int) > 0) {
          _runPhase('holdIn');
        } else {
          _runPhase('exhale');
        }
        break;
      case 'holdIn':
        _runPhase('exhale');
        break;
      case 'exhale':
        if ((_exercise['holdOut'] as int) > 0) {
          _runPhase('holdOut');
        } else {
          _completeCycle();
        }
        break;
      case 'holdOut':
        _completeCycle();
        break;
    }
  }

  void _completeCycle() {
    if (!_isRunning) return;
    final totalCycles = _exercise['cycles'] as int;
    setState(() => _currentCycle++);
    HapticFeedback.selectionClick();

    if (_currentCycle >= totalCycles) {
      HapticFeedback.mediumImpact();
      setState(() {
        _isRunning = false;
        _phase = 'Complete ✨';
      });
    } else {
      _runPhase('inhale');
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = Color(_exercise['color'] as int);
    final totalCycles = _exercise['cycles'] as int;

    return Scaffold(
      body: Stack(
        children: [
          // Background
          AnimatedContainer(
            duration: const Duration(milliseconds: 600),
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.center,
                radius: 1.5,
                colors: [
                  color.withOpacity(0.2),
                  Colors.black.withOpacity(0.95),
                ],
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // Back button
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () {
                          _stopExercise();
                          Navigator.pop(context);
                        },
                        icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
                      ),
                      const Spacer(),
                      Text(
                        'Breathing Space',
                        style: AppTypography.titleMedium(Colors.white),
                      ),
                      const Spacer(),
                      const SizedBox(width: 48),
                    ],
                  ),
                ),

                // Exercise selector
                if (!_isRunning)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: List.generate(
                          AppConstants.breathingExercises.length,
                          (i) => GestureDetector(
                            onTap: () => setState(() => _selectedExercise = i),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              margin: const EdgeInsets.only(right: 8),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: i == _selectedExercise
                                    ? Color(AppConstants.breathingExercises[i]['color'] as int).withOpacity(0.3)
                                    : Colors.white.withOpacity(0.08),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: i == _selectedExercise
                                      ? Color(AppConstants.breathingExercises[i]['color'] as int)
                                      : Colors.transparent,
                                ),
                              ),
                              child: Text(
                                AppConstants.breathingExercises[i]['name'] as String,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: i == _selectedExercise
                                      ? Color(AppConstants.breathingExercises[i]['color'] as int)
                                      : Colors.white.withOpacity(0.6),
                                  fontWeight: i == _selectedExercise ? FontWeight.w600 : FontWeight.w400,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ).animate().fadeIn(delay: 200.ms),
                  ),

                if (!_isRunning)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                    child: Text(
                      _exercise['description'] as String,
                      style: AppTypography.bodySmall(Colors.white.withOpacity(0.6)),
                      textAlign: TextAlign.center,
                    ).animate().fadeIn(delay: 300.ms),
                  ),

                const Spacer(),

                // Breathing circle
                GestureDetector(
                  onTap: _startExercise,
                  child: AnimatedBuilder(
                    animation: _circleScale,
                    builder: (context, child) {
                      return Stack(
                        alignment: Alignment.center,
                        children: [
                          // Outer glow
                          Transform.scale(
                            scale: _circleScale.value * 1.5,
                            child: Container(
                              width: 240,
                              height: 240,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: [
                                    color.withOpacity(0.08),
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                            ),
                          ),

                          // Ring 2
                          Transform.scale(
                            scale: _circleScale.value * 1.25,
                            child: Container(
                              width: 220,
                              height: 220,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: color.withOpacity(0.15),
                                  width: 1,
                                ),
                              ),
                            ),
                          ),

                          // Main circle
                          Transform.scale(
                            scale: _circleScale.value,
                            child: Container(
                              width: 200,
                              height: 200,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: [
                                    color.withOpacity(0.4),
                                    color.withOpacity(0.15),
                                  ],
                                ),
                                border: Border.all(
                                  color: color.withOpacity(0.5),
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),

                          // Center text
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _phase,
                                style: AppTypography.headlineMedium(Colors.white),
                                textAlign: TextAlign.center,
                              ),
                              if (_isRunning && _remainingSeconds > 0) ...[
                                const SizedBox(height: 8),
                                Text(
                                  '$_remainingSeconds',
                                  style: AppTypography.timerDisplay(Colors.white.withOpacity(0.7)),
                                ),
                              ],
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                ),

                const Spacer(),

                // Cycle counter
                if (_isRunning)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        totalCycles,
                        (i) => Container(
                          width: 10,
                          height: 10,
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: i < _currentCycle
                                ? color
                                : Colors.white.withOpacity(0.2),
                          ),
                        ),
                      ),
                    ),
                  ),

                // Exercise info
                if (!_isRunning)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _ExerciseStat(label: 'Inhale', value: '${_exercise['inhale']}s', color: color),
                        if ((_exercise['holdIn'] as int) > 0) ...[
                          const SizedBox(width: 16),
                          _ExerciseStat(label: 'Hold', value: '${_exercise['holdIn']}s', color: color),
                        ],
                        const SizedBox(width: 16),
                        _ExerciseStat(label: 'Exhale', value: '${_exercise['exhale']}s', color: color),
                        const SizedBox(width: 16),
                        _ExerciseStat(label: 'Cycles', value: '${_exercise['cycles']}', color: color),
                      ],
                    ).animate().fadeIn(delay: 400.ms),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                    child: GestureDetector(
                      onTap: _stopExercise,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white.withOpacity(0.2)),
                        ),
                        child: Text(
                          'Stop',
                          style: AppTypography.labelMedium(Colors.white),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ExerciseStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _ExerciseStat({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: color)),
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
      ],
    );
  }
}
