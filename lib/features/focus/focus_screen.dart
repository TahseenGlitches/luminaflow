import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../providers/note_provider.dart' show focusProvider, FocusState, FocusTimerStatus, FocusNotifier;
import '../../shared/widgets/glass_card.dart';

class FocusScreen extends ConsumerStatefulWidget {
  const FocusScreen({super.key});

  @override
  ConsumerState<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends ConsumerState<FocusScreen>
    with TickerProviderStateMixin {
  Timer? _timer;
  late AnimationController _breathController;
  late Animation<double> _breathScale;

  @override
  void initState() {
    super.initState();
    _breathController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);

    _breathScale = Tween<double>(begin: 0.9, end: 1.1).animate(
      CurvedAnimation(parent: _breathController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _breathController.dispose();
    super.dispose();
  }

  void _startTimer() {
    HapticFeedback.mediumImpact();
    ref.read(focusProvider.notifier).startTimer();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      ref.read(focusProvider.notifier).tick();
    });
  }

  void _pauseTimer() {
    HapticFeedback.selectionClick();
    _timer?.cancel();
    _timer = null;
    ref.read(focusProvider.notifier).pauseTimer();
  }

  void _resumeTimer() {
    HapticFeedback.mediumImpact();
    ref.read(focusProvider.notifier).resumeTimer();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      ref.read(focusProvider.notifier).tick();
    });
  }

  void _resetTimer() {
    HapticFeedback.lightImpact();
    _timer?.cancel();
    _timer = null;
    ref.read(focusProvider.notifier).resetTimer();
  }

  @override
  Widget build(BuildContext context) {
    final focusState = ref.watch(focusProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Listen for timer completion
    ref.listen(focusProvider, (prev, next) {
      if (prev?.status == FocusTimerStatus.running &&
          next.status == FocusTimerStatus.breakTime) {
        _timer?.cancel();
        _timer = null;
        HapticFeedback.heavyImpact();
        _showCompletionDialog(context, next.sessionType);
      }
    });

    final gradient = focusState.sessionType == 'focus'
        ? AppColors.focusGradient
        : focusState.sessionType == 'short_break'
            ? [AppColors.sageMist, AppColors.deepSage]
            : [AppColors.skyBlue, AppColors.deepTeal];

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // Gradient background
          AnimatedContainer(
            duration: const Duration(milliseconds: 800),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  gradient[0].withOpacity(isDark ? 0.3 : 0.15),
                  isDark ? AppColors.darkBackground : AppColors.lightBackground,
                  isDark ? AppColors.darkBackground : AppColors.lightBackground,
                ],
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                  child: Row(
                    children: [
                      Text(
                        'Deep Focus',
                        style: AppTypography.displaySmall(
                          isDark
                              ? AppColors.darkTextPrimary
                              : AppColors.lightTextPrimary,
                        ),
                      ).animate().fadeIn(duration: 400.ms),
                      const Spacer(),
                      // Breathing space button
                      GestureDetector(
                        onTap: () => context.push('/breathing'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.sageMist.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppColors.sageMist.withOpacity(0.4),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.air_rounded,
                                size: 14,
                                color: AppColors.sageMist,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Breathe',
                                style: AppTypography.labelSmall(
                                  AppColors.sageMist,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Session type selector
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.darkCard
                          : AppColors.lightCard,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        _SessionTypeButton(
                          label: 'Focus',
                          isSelected: focusState.sessionType == 'focus',
                          color: gradient[0],
                          onTap: () {
                            _resetTimer();
                            ref
                                .read(focusProvider.notifier)
                                .switchSessionType('focus');
                          },
                        ),
                        _SessionTypeButton(
                          label: 'Short Break',
                          isSelected:
                              focusState.sessionType == 'short_break',
                          color: AppColors.sageMist,
                          onTap: () {
                            _resetTimer();
                            ref
                                .read(focusProvider.notifier)
                                .switchSessionType('short_break');
                          },
                        ),
                        _SessionTypeButton(
                          label: 'Long Break',
                          isSelected:
                              focusState.sessionType == 'long_break',
                          color: AppColors.skyBlue,
                          onTap: () {
                            _resetTimer();
                            ref
                                .read(focusProvider.notifier)
                                .switchSessionType('long_break');
                          },
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 200.ms),
                ),

                const Spacer(),

                // Breathing circle with timer
                AnimatedBuilder(
                  animation: _breathScale,
                  builder: (context, child) {
                    return Center(
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Outer glow
                          Transform.scale(
                            scale: _breathScale.value * 1.2,
                            child: Container(
                              width: 260,
                              height: 260,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: [
                                    gradient[0].withOpacity(0.12),
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                            ),
                          ),

                          // Middle ring
                          Transform.scale(
                            scale: _breathScale.value,
                            child: Container(
                              width: 230,
                              height: 230,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: gradient[0].withOpacity(0.2),
                                  width: 1,
                                ),
                              ),
                            ),
                          ),

                          // Progress circle
                          SizedBox(
                            width: 200,
                            height: 200,
                            child: CustomPaint(
                              painter: _CircularProgressPainter(
                                progress: focusState.progress,
                                color: gradient[0],
                                backgroundColor: (isDark
                                        ? AppColors.darkBorder
                                        : AppColors.lightBorder)
                                    .withOpacity(0.3),
                              ),
                            ),
                          ),

                          // Center content
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                focusState.formattedTime,
                                style: AppTypography.timerDisplay(
                                  isDark
                                      ? AppColors.darkTextPrimary
                                      : AppColors.lightTextPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                focusState.sessionType == 'focus'
                                    ? 'Stay present'
                                    : focusState.sessionType ==
                                            'short_break'
                                        ? 'Rest a moment'
                                        : 'Take it easy',
                                style: AppTypography.bodySmall(
                                  isDark
                                      ? AppColors.darkTextTertiary
                                      : AppColors.lightTextTertiary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),

                const Spacer(),

                // Pomodoro count
                if (focusState.pomodoroCount > 0)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ...List.generate(
                          focusState.pomodoroCount % 4 == 0
                              ? 4
                              : focusState.pomodoroCount % 4,
                          (i) => Container(
                            width: 10,
                            height: 10,
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: gradient[0],
                            ),
                          ),
                        ),
                        ...List.generate(
                          4 -
                              (focusState.pomodoroCount % 4 == 0
                                  ? 4
                                  : focusState.pomodoroCount % 4),
                          (i) => Container(
                            width: 10,
                            height: 10,
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isDark
                                    ? AppColors.darkBorder
                                    : AppColors.lightBorder,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                // Controls
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Reset button
                      _ControlButton(
                        icon: Icons.replay_rounded,
                        onTap: _resetTimer,
                        color: isDark
                            ? AppColors.darkTextTertiary
                            : AppColors.lightTextTertiary,
                        size: 48,
                      ),
                      const SizedBox(width: 24),

                      // Play/Pause button
                      _PlayPauseButton(
                        status: focusState.status,
                        gradient: gradient,
                        onStart: _startTimer,
                        onPause: _pauseTimer,
                        onResume: _resumeTimer,
                      ),
                      const SizedBox(width: 24),

                      // Stats button
                      _ControlButton(
                        icon: Icons.bar_chart_rounded,
                        onTap: () => _showStatsSheet(context, focusState),
                        color: isDark
                            ? AppColors.darkTextTertiary
                            : AppColors.lightTextTertiary,
                        size: 48,
                      ),
                    ],
                  ),
                ),

                // Today's focus stats
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                  child: Row(
                    children: [
                      _FocusStat(
                        label: "Today's Focus",
                        value: '${focusState.todayFocusMinutes}m',
                        icon: Icons.timer_rounded,
                        color: gradient[0],
                        isDark: isDark,
                      ),
                      const SizedBox(width: 12),
                      _FocusStat(
                        label: 'Sessions',
                        value: '${focusState.totalFocusSessions}',
                        icon: Icons.repeat_rounded,
                        color: AppColors.goldenAmber,
                        isDark: isDark,
                      ),
                      const SizedBox(width: 12),
                      _FocusStat(
                        label: 'Pomodoros',
                        value: '${focusState.pomodoroCount}',
                        icon: Icons.whatshot_rounded,
                        color: AppColors.roseAccent,
                        isDark: isDark,
                      ),
                    ],
                  ).animate().fadeIn(delay: 400.ms),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showCompletionDialog(BuildContext context, String nextType) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Theme.of(context).cardColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 16),
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(colors: AppColors.focusGradient),
              ),
              child: const Icon(Icons.check_rounded, color: Colors.white, size: 32),
            ),
            const SizedBox(height: 16),
            Text(
              '✨ Session Complete!',
              style: AppTypography.headlineSmall(
                Theme.of(context).brightness == Brightness.dark
                    ? AppColors.darkTextPrimary
                    : AppColors.lightTextPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              nextType == 'focus'
                  ? 'Time to get back into flow!'
                  : 'Time for a well-deserved break.',
              style: AppTypography.bodyMedium(
                Theme.of(context).brightness == Brightness.dark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: GradientButton(
                label: nextType == 'focus' ? 'Start Focus' : 'Start Break',
                gradient: AppColors.focusGradient,
                onPressed: () {
                  Navigator.pop(ctx);
                  _startTimer();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showStatsSheet(BuildContext context, dynamic focusState) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColors.darkSurface
              : AppColors.lightSurface,
          borderRadius:
              const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Focus Stats',
              style: AppTypography.headlineMedium(
                Theme.of(context).brightness == Brightness.dark
                    ? AppColors.darkTextPrimary
                    : AppColors.lightTextPrimary,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                _StatBox(
                  label: "Today's Focus",
                  value: '${focusState.todayFocusMinutes}m',
                  color: AppColors.lavender,
                ),
                const SizedBox(width: 12),
                _StatBox(
                  label: 'Total Sessions',
                  value: '${focusState.totalFocusSessions}',
                  color: AppColors.auroraTeal,
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              'Timer Settings',
              style: AppTypography.titleMedium(
                Theme.of(context).brightness == Brightness.dark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary,
              ),
            ),
            const SizedBox(height: 12),
            _TimerSettingRow(
              label: 'Focus',
              value: focusState.focusDurationMinutes,
              onChanged: (v) => ref
                  .read(focusProvider.notifier)
                  .updateDurations(focusMinutes: v),
            ),
            _TimerSettingRow(
              label: 'Short Break',
              value: focusState.shortBreakMinutes,
              onChanged: (v) => ref
                  .read(focusProvider.notifier)
                  .updateDurations(shortBreakMinutes: v),
            ),
            _TimerSettingRow(
              label: 'Long Break',
              value: focusState.longBreakMinutes,
              onChanged: (v) => ref
                  .read(focusProvider.notifier)
                  .updateDurations(longBreakMinutes: v),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _CircularProgressPainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color backgroundColor;

  _CircularProgressPainter({
    required this.progress,
    required this.color,
    required this.backgroundColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2;
    const strokeWidth = 6.0;

    // Background arc
    final bgPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius - strokeWidth / 2, bgPaint);

    // Progress arc
    if (progress > 0) {
      final progressPaint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      final rect = Rect.fromCircle(
        center: center,
        radius: radius - strokeWidth / 2,
      );
      canvas.drawArc(
        rect,
        -math.pi / 2,
        progress * 2 * math.pi,
        false,
        progressPaint,
      );

      // Glowing tip
      final tipAngle = -math.pi / 2 + progress * 2 * math.pi;
      final tipX = center.dx +
          (radius - strokeWidth / 2) * math.cos(tipAngle);
      final tipY = center.dy +
          (radius - strokeWidth / 2) * math.sin(tipAngle);

      final glowPaint = Paint()
        ..color = color.withOpacity(0.6)
        ..style = PaintingStyle.fill
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
      canvas.drawCircle(Offset(tipX, tipY), strokeWidth, glowPaint);
    }
  }

  @override
  bool shouldRepaint(_CircularProgressPainter old) =>
      old.progress != progress || old.color != color;
}

class _PlayPauseButton extends StatelessWidget {
  final FocusTimerStatus status;
  final List<Color> gradient;
  final VoidCallback onStart;
  final VoidCallback onPause;
  final VoidCallback onResume;

  const _PlayPauseButton({
    required this.status,
    required this.gradient,
    required this.onStart,
    required this.onPause,
    required this.onResume,
  });

  @override
  Widget build(BuildContext context) {
    IconData icon;
    VoidCallback onTap;

    switch (status) {
      case FocusTimerStatus.running:
        icon = Icons.pause_rounded;
        onTap = onPause;
        break;
      case FocusTimerStatus.paused:
        icon = Icons.play_arrow_rounded;
        onTap = onResume;
        break;
      default:
        icon = Icons.play_arrow_rounded;
        onTap = onStart;
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: gradient,
          ),
          boxShadow: [
            BoxShadow(
              color: gradient[0].withOpacity(0.4),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Icon(icon, color: Colors.white, size: 32),
      ),
    ).animate(key: ValueKey(status)).scale(
          duration: 200.ms,
          curve: Curves.easeOutBack,
          begin: const Offset(0.8, 0.8),
        );
  }
}

class _ControlButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color color;
  final double size;

  const _ControlButton({
    required this.icon,
    required this.onTap,
    required this.color,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isDark ? AppColors.darkCard : AppColors.lightCard,
        ),
        child: Icon(icon, color: color, size: size * 0.45),
      ),
    );
  }
}

class _SessionTypeButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final Color color;
  final VoidCallback onTap;

  const _SessionTypeButton({
    required this.label,
    required this.isSelected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? color.withOpacity(0.2) : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight:
                  isSelected ? FontWeight.w600 : FontWeight.w400,
              color: isSelected ? color : Colors.grey,
            ),
          ),
        ),
      ),
    );
  }
}

class _FocusStat extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final bool isDark;

  const _FocusStat({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.lightCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark
                ? AppColors.darkBorder.withOpacity(0.3)
                : AppColors.lightBorder.withOpacity(0.5),
            width: 0.5,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: isDark
                    ? AppColors.darkTextPrimary
                    : AppColors.lightTextPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: AppTypography.labelSmall(
                isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatBox({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: AppTypography.bodySmall(
                isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimerSettingRow extends StatelessWidget {
  final String label;
  final int value;
  final ValueChanged<int> onChanged;

  const _TimerSettingRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final secondaryColor =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: AppTypography.bodyMedium(textColor)),
          ),
          IconButton(
            onPressed: value > 1 ? () => onChanged(value - 1) : null,
            icon: const Icon(Icons.remove_rounded),
            color: secondaryColor,
            iconSize: 20,
          ),
          Container(
            width: 48,
            alignment: Alignment.center,
            child: Text(
              '$value min',
              style: AppTypography.titleSmall(textColor),
            ),
          ),
          IconButton(
            onPressed: value < 60 ? () => onChanged(value + 1) : null,
            icon: const Icon(Icons.add_rounded),
            color: AppColors.auroraTeal,
            iconSize: 20,
          ),
        ],
      ),
    );
  }
}
