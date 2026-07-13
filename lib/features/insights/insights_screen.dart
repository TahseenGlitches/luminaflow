import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/task_provider.dart';
import '../../providers/habit_provider.dart';
import '../../providers/note_provider.dart' show focusProvider;
import '../../shared/widgets/glass_card.dart';

class InsightsScreen extends ConsumerWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final taskState = ref.watch(taskProvider);
    final habitState = ref.watch(habitProvider);
    final focusState = ref.watch(focusProvider);
    final textColor = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final bgColor = isDark ? AppColors.darkBackground : AppColors.lightBackground;

    return Scaffold(
      backgroundColor: bgColor,
      body: Stack(
        children: [
          Positioned(
            top: 0, left: 0, right: 0, height: 200,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.lavender.withOpacity(isDark ? 0.15 : 0.08),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Gentle Insights', style: AppTypography.displaySmall(textColor))
                            .animate().fadeIn(),
                        Text(
                          DateFormat('MMMM yyyy').format(DateTime.now()),
                          style: AppTypography.bodySmall(
                            isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Life Balance Radar / Stats
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                    child: _buildLifeBalance(context, isDark, taskState, habitState, focusState),
                  ),
                ),

                // Weekly Task Chart
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                    child: _buildWeeklyTaskChart(context, isDark, taskState),
                  ),
                ),

                // Habit consistency
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                    child: _buildHabitConsistency(context, isDark, habitState),
                  ),
                ),

                // Focus time chart
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                    child: _buildFocusChart(context, isDark, focusState),
                  ),
                ),

                // Weekly reflection
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 100),
                    child: _buildWeeklyReflection(context, isDark, taskState, habitState, focusState),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLifeBalance(BuildContext context, bool isDark, TaskState taskState, HabitState habitState, dynamic focusState) {
    final textColor = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final secondaryColor = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    final taskRate = taskState.weeklyCompletionRate;
    final habitRate = habitState.todayCompletionRate;
    final focusRate = (focusState.todayFocusMinutes / 120.0).clamp(0.0, 1.0);

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Life Balance', style: AppTypography.headlineSmall(textColor)),
          const SizedBox(height: 4),
          Text('Your weekly snapshot', style: AppTypography.bodySmall(secondaryColor)),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _BalanceStat(label: 'Tasks', value: taskRate, color: AppColors.auroraTeal, emoji: '✅'),
              _BalanceStat(label: 'Habits', value: habitRate, color: AppColors.success, emoji: '🌱'),
              _BalanceStat(label: 'Focus', value: focusRate, color: AppColors.lavender, emoji: '🎯'),
              _BalanceStat(
                label: 'Rest',
                value: 1.0 - (taskRate + habitRate + focusRate) / 3,
                color: AppColors.goldenAmber,
                emoji: '🌙',
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms);
  }

  Widget _buildWeeklyTaskChart(BuildContext context, bool isDark, TaskState taskState) {
    final textColor = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final secondaryColor = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    // Build last 7 days completion data
    final now = DateTime.now();
    final bars = List.generate(7, (i) {
      final day = now.subtract(Duration(days: 6 - i));
      final completed = taskState.tasks.where((t) {
        if (!t.isCompleted || t.completedAt == null) return false;
        return t.completedAt!.year == day.year &&
            t.completedAt!.month == day.month &&
            t.completedAt!.day == day.day;
      }).length.toDouble();
      return BarChartGroupData(
        x: i,
        barRods: [
          BarChartRodData(
            toY: completed,
            color: AppColors.auroraTeal,
            width: 16,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
          ),
        ],
      );
    });

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Tasks Completed', style: AppTypography.headlineSmall(textColor)),
          Text('Last 7 days', style: AppTypography.bodySmall(secondaryColor)),
          const SizedBox(height: 20),
          SizedBox(
            height: 150,
            child: BarChart(
              BarChartData(
                barGroups: bars,
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final day = now.subtract(Duration(days: 6 - value.toInt()));
                        return Text(
                          DateFormat('E').format(day)[0],
                          style: AppTypography.labelSmall(secondaryColor),
                        );
                      },
                    ),
                  ),
                  leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                barTouchData: const BarTouchData(enabled: false),
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 300.ms);
  }

  Widget _buildHabitConsistency(BuildContext context, bool isDark, HabitState habitState) {
    final textColor = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final secondaryColor = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final habits = habitState.activeHabits.take(5).toList();

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Habit Consistency', style: AppTypography.headlineSmall(textColor)),
          Text('Last 30 days', style: AppTypography.bodySmall(secondaryColor)),
          const SizedBox(height: 16),
          if (habits.isEmpty)
            Text('Add habits to see insights', style: AppTypography.bodyMedium(secondaryColor))
          else
            ...habits.map((habit) {
              final rate = habit.monthlyCompletions / 30.0;
              final color = Color(habit.colorValue);
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Text(habit.emoji),
                            const SizedBox(width: 8),
                            Text(habit.title, style: AppTypography.bodyMedium(textColor)),
                          ],
                        ),
                        Text('${habit.monthlyCompletions}/30', style: AppTypography.labelSmall(secondaryColor)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: rate),
                        duration: const Duration(milliseconds: 800),
                        curve: Curves.easeOutCubic,
                        builder: (_, v, __) => LinearProgressIndicator(
                          value: v,
                          backgroundColor: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                          color: color,
                          minHeight: 6,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    ).animate().fadeIn(delay: 400.ms);
  }

  Widget _buildFocusChart(BuildContext context, bool isDark, dynamic focusState) {
    final textColor = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final secondaryColor = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    final now = DateTime.now();
    final spots = List.generate(7, (i) {
      final day = now.subtract(Duration(days: 6 - i));
      final minutes = focusState.sessions.where((s) {
        if (!s.isCompleted || s.sessionType != 'focus') return false;
        return s.startTime.year == day.year &&
            s.startTime.month == day.month &&
            s.startTime.day == day.day;
      }).fold(0, (sum, s) => sum + s.durationMinutes).toDouble();
      return FlSpot(i.toDouble(), minutes);
    });

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Focus Time', style: AppTypography.headlineSmall(textColor)),
          Text('Minutes per day, last 7 days', style: AppTypography.bodySmall(secondaryColor)),
          const SizedBox(height: 20),
          SizedBox(
            height: 120,
            child: LineChart(
              LineChartData(
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final day = now.subtract(Duration(days: 6 - value.toInt()));
                        return Text(
                          DateFormat('E').format(day)[0],
                          style: AppTypography.labelSmall(secondaryColor),
                        );
                      },
                    ),
                  ),
                  leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    color: AppColors.lavender,
                    barWidth: 2.5,
                    isCurved: true,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: AppColors.lavender.withOpacity(0.15),
                    ),
                  ),
                ],
                lineTouchData: const LineTouchData(enabled: false),
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 500.ms);
  }

  Widget _buildWeeklyReflection(BuildContext context, bool isDark, TaskState taskState, HabitState habitState, dynamic focusState) {
    final textColor = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final secondaryColor = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    final tasksCompleted = taskState.tasks.where((t) => t.isCompleted).length;
    final longestStreak = habitState.activeHabits.isEmpty
        ? 0
        : habitState.activeHabits.map((h) => h.currentStreak).fold(0, (a, b) => a > b ? a : b);
    final focusMinutes = focusState.todayFocusMinutes;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.lavender.withOpacity(0.2),
            AppColors.auroraTeal.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
        border: Border.all(color: AppColors.lavender.withOpacity(0.2)),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('✨', style: TextStyle(fontSize: 20)),
              const SizedBox(width: 8),
              Text('Weekly Reflection', style: AppTypography.headlineSmall(textColor)),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            _generateReflection(tasksCompleted, longestStreak, focusMinutes),
            style: AppTypography.bodyMedium(secondaryColor).copyWith(height: 1.7),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _ReflectionStat(label: 'Tasks', value: '$tasksCompleted', color: AppColors.auroraTeal),
              const SizedBox(width: 12),
              _ReflectionStat(label: 'Top Streak', value: '${longestStreak}d', color: AppColors.roseAccent),
              const SizedBox(width: 12),
              _ReflectionStat(label: 'Focus Today', value: '${focusMinutes}m', color: AppColors.lavender),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(delay: 600.ms);
  }

  String _generateReflection(int tasks, int streak, int focus) {
    if (tasks == 0 && streak == 0 && focus == 0) {
      return 'Every journey begins with a single step. Start by adding your first task or habit, and let LuminaFlow guide your daily flow.';
    }
    if (tasks > 5 && streak > 3) {
      return 'You\'re in excellent flow! Your consistency with habits and task completion shows real dedication. Keep nurturing these beautiful patterns.';
    }
    if (streak > 0) {
      return 'Your habit streak shows wonderful commitment. Small, consistent actions compound into remarkable change over time.';
    }
    return 'You\'re building momentum. Each completed task and tended habit is a step toward the life you\'re designing. Be gentle with yourself on the journey.';
  }
}

class _BalanceStat extends StatelessWidget {
  final String label;
  final double value;
  final Color color;
  final String emoji;

  const _BalanceStat({
    required this.label,
    required this.value,
    required this.color,
    required this.emoji,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 24)),
        const SizedBox(height: 8),
        SizedBox(
          width: 56,
          height: 56,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CircularProgressIndicator(
                value: value.clamp(0, 1),
                color: color,
                backgroundColor: color.withOpacity(0.15),
                strokeWidth: 4,
              ),
              Text(
                '${(value * 100).toInt()}%',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(label, style: AppTypography.labelSmall(Colors.grey)),
      ],
    );
  }
}

class _ReflectionStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _ReflectionStat({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: color)),
            const SizedBox(height: 2),
            Text(label, style: AppTypography.labelSmall(Colors.grey)),
          ],
        ),
      ),
    );
  }
}
