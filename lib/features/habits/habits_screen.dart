import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/habit_model.dart';
import '../../providers/habit_provider.dart';
import '../../shared/widgets/glass_card.dart';

class HabitsScreen extends ConsumerStatefulWidget {
  const HabitsScreen({super.key});

  @override
  ConsumerState<HabitsScreen> createState() => _HabitsScreenState();
}

class _HabitsScreenState extends ConsumerState<HabitsScreen> {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final habitState = ref.watch(habitProvider);
    final textColor =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final bgColor =
        isDark ? AppColors.darkBackground : AppColors.lightBackground;

    return Scaffold(
      backgroundColor: bgColor,
      body: Stack(
        children: [
          // Garden green gradient background
          Positioned(
            top: 0, left: 0, right: 0, height: 200,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.sageMist.withOpacity(isDark ? 0.2 : 0.1),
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
                // Header
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Bloom Habits', style: AppTypography.displaySmall(textColor)),
                            const SizedBox(height: 4),
                            Text(
                              '${habitState.completedTodayCount}/${habitState.totalActiveCount} today',
                              style: AppTypography.bodySmall(
                                isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                              ),
                            ),
                          ],
                        ),
                        IconButton(
                          onPressed: () => _showAddHabitSheet(context),
                          icon: Container(
                            width: 40, height: 40,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(colors: AppColors.habitGradient),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.add_rounded, color: Colors.white, size: 20),
                          ),
                        ),
                      ],
                    ).animate().fadeIn(duration: 400.ms),
                  ),
                ),

                // Today's progress card
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                    child: _buildProgressCard(context, isDark, habitState),
                  ),
                ),

                // Week overview
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                    child: _buildWeekOverview(context, isDark),
                  ),
                ),

                // Habits grid header
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
                    child: Text(
                      'Your Garden',
                      style: AppTypography.headlineSmall(textColor),
                    ).animate().fadeIn(delay: 300.ms),
                  ),
                ),

                // Habits list
                if (habitState.isLoading)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 100),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (_, i) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: ShimmerBox(height: 100, borderRadius: AppTheme.cardBorderRadius),
                        ),
                        childCount: 4,
                      ),
                    ),
                  )
                else if (habitState.activeHabits.isEmpty)
                  SliverFillRemaining(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('🌱', style: TextStyle(fontSize: 60)),
                          const SizedBox(height: 16),
                          Text('Plant your first habit', style: AppTypography.headlineSmall(textColor)),
                          const SizedBox(height: 8),
                          Text(
                            'Build small routines that bloom into big changes',
                            style: AppTypography.bodyMedium(
                              isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 24),
                          GradientButton(
                            label: 'Add First Habit',
                            gradient: AppColors.habitGradient,
                            icon: Icons.add_rounded,
                            onPressed: () => _showAddHabitSheet(context),
                          ),
                        ],
                      ).animate().fadeIn().scale(begin: const Offset(0.9, 0.9)),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 100),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (ctx, i) => _HabitCard(
                          habit: habitState.activeHabits[i],
                          isDark: isDark,
                          index: i,
                          onToggle: () {
                            HapticFeedback.mediumImpact();
                            ref.read(habitProvider.notifier).toggleCompletion(
                              habitState.activeHabits[i].id,
                            );
                          },
                          onDelete: () => _confirmDelete(context, habitState.activeHabits[i]),
                        ),
                        childCount: habitState.activeHabits.length,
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

  Widget _buildProgressCard(BuildContext context, bool isDark, HabitState state) {
    final progress = state.todayCompletionRate;
    final textColor = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: AppColors.habitGradient,
        ),
        borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
        boxShadow: [
          BoxShadow(
            color: AppColors.success.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Today's Progress",
                style: AppTypography.titleMedium(Colors.white),
              ),
              Text(
                '${(progress * 100).toInt()}%',
                style: AppTypography.headlineMedium(Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: progress),
              duration: const Duration(milliseconds: 800),
              curve: Curves.easeOutCubic,
              builder: (_, value, __) => LinearProgressIndicator(
                value: value,
                backgroundColor: Colors.white.withOpacity(0.2),
                color: Colors.white,
                minHeight: 6,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            progress == 1.0
                ? '🎉 All habits complete! Amazing!'
                : '${state.completedTodayCount} of ${state.totalActiveCount} habits bloomed today',
            style: AppTypography.bodySmall(Colors.white.withOpacity(0.9)),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1, end: 0, delay: 200.ms);
  }

  Widget _buildWeekOverview(BuildContext context, bool isDark) {
    final now = DateTime.now();
    final days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final habits = ref.read(habitProvider).activeHabits;

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'This Week',
            style: AppTypography.titleMedium(
              isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(7, (i) {
              final dayOffset = i - now.weekday + 1;
              final day = DateTime(now.year, now.month, now.day + dayOffset);
              final isPast = day.isBefore(DateTime(now.year, now.month, now.day));
              final isToday = dayOffset == 0;

              // Count completions for this day
              int completions = 0;
              for (final habit in habits) {
                if (habit.isCompletedOn(day)) completions++;
              }
              final rate = habits.isEmpty ? 0.0 : completions / habits.length;

              return Column(
                children: [
                  Text(
                    days[i],
                    style: AppTypography.labelSmall(
                      isToday ? AppColors.auroraTeal :
                      isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isToday
                          ? AppColors.auroraTeal.withOpacity(0.2)
                          : rate > 0
                              ? AppColors.success.withOpacity(rate * 0.4)
                              : Colors.transparent,
                      border: Border.all(
                        color: isToday
                            ? AppColors.auroraTeal
                            : isPast && rate == 0
                                ? (isDark ? AppColors.darkBorder : AppColors.lightBorder).withOpacity(0.3)
                                : Colors.transparent,
                        width: 1.5,
                      ),
                    ),
                    child: Center(
                      child: rate > 0
                          ? Text(
                              '${(rate * 100).toInt()}',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w600,
                                color: rate == 1.0 ? AppColors.success : AppColors.success.withOpacity(0.8),
                              ),
                            )
                          : null,
                    ),
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 300.ms);
  }

  void _showAddHabitSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddHabitSheet(),
    );
  }

  void _confirmDelete(BuildContext context, HabitModel habit) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Habit?'),
        content: Text('Delete "${habit.title}"? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              ref.read(habitProvider.notifier).deleteHabit(habit.id);
            },
            child: const Text('Delete', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}

class _HabitCard extends ConsumerWidget {
  final HabitModel habit;
  final bool isDark;
  final int index;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  const _HabitCard({
    required this.habit,
    required this.isDark,
    required this.index,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = Color(habit.colorValue);
    final textColor = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final secondaryColor = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final isCompleted = habit.isCompletedToday;
    final streak = habit.currentStreak;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Dismissible(
        key: ValueKey(habit.id),
        direction: DismissDirection.endToStart,
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          decoration: BoxDecoration(
            color: AppColors.error.withOpacity(0.8),
            borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
          ),
          child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
        ),
        confirmDismiss: (_) async {
          onDelete();
          return false;
        },
        child: GestureDetector(
          onTap: onToggle,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            decoration: BoxDecoration(
              color: isCompleted
                  ? color.withOpacity(isDark ? 0.15 : 0.08)
                  : (isDark ? AppColors.darkCard : AppColors.lightCard),
              borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
              border: Border.all(
                color: isCompleted
                    ? color.withOpacity(0.4)
                    : (isDark ? AppColors.darkBorder : AppColors.lightBorder).withOpacity(0.3),
                width: isCompleted ? 1.5 : 0.5,
              ),
            ),
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Emoji + bloom effect
                Stack(
                  alignment: Alignment.center,
                  children: [
                    if (isCompleted)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: color.withOpacity(0.2),
                          boxShadow: [
                            BoxShadow(
                              color: color.withOpacity(0.3),
                              blurRadius: 12,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                      ),
                    Text(habit.emoji, style: const TextStyle(fontSize: 28)),
                  ],
                ),
                const SizedBox(width: 16),

                // Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        habit.title,
                        style: AppTypography.titleMedium(textColor),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          if (streak > 0) ...[
                            const Icon(Icons.local_fire_department_rounded,
                                size: 14, color: AppColors.roseAccent),
                            const SizedBox(width: 3),
                            Text(
                              '$streak day streak',
                              style: AppTypography.labelSmall(AppColors.roseAccent),
                            ),
                            const SizedBox(width: 12),
                          ],
                          Text(
                            habit.frequency,
                            style: AppTypography.labelSmall(secondaryColor),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Last 7 days dots
                      Row(
                        children: List.generate(7, (i) {
                          final date = DateTime.now().subtract(Duration(days: 6 - i));
                          final completed = habit.isCompletedOn(date);
                          return Container(
                            width: 8,
                            height: 8,
                            margin: const EdgeInsets.only(right: 4),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: completed
                                  ? color
                                  : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 12),

                // Completion toggle
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isCompleted ? color : Colors.transparent,
                    border: Border.all(
                      color: isCompleted ? color : secondaryColor.withOpacity(0.3),
                      width: 1.5,
                    ),
                    boxShadow: isCompleted
                        ? [
                            BoxShadow(
                              color: color.withOpacity(0.4),
                              blurRadius: 12,
                              spreadRadius: 1,
                            ),
                          ]
                        : null,
                  ),
                  child: isCompleted
                      ? const Icon(Icons.check_rounded, color: Colors.white, size: 20)
                      : null,
                ),
              ],
            ),
          ),
        ),
      )
          .animate()
          .fadeIn(delay: Duration(milliseconds: index * 80), duration: 400.ms)
          .slideX(begin: 0.1, end: 0, delay: Duration(milliseconds: index * 80)),
    );
  }
}

// ─── Add Habit Sheet ─────────────────────────────────────────────────────────

class _AddHabitSheet extends ConsumerStatefulWidget {
  @override
  ConsumerState<_AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends ConsumerState<_AddHabitSheet> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  String _selectedEmoji = '⭐';
  int _selectedColor = 0xFF4ECDC4;
  String _frequency = 'daily';

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _addHabit() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) return;

    await ref.read(habitProvider.notifier).addHabit(
          title: title,
          description: _descController.text.isEmpty ? null : _descController.text.trim(),
          emoji: _selectedEmoji,
          colorValue: _selectedColor,
          frequency: _frequency,
        );

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final secondaryColor = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final bgColor = isDark ? AppColors.darkSurface : AppColors.lightSurface;

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(
        24, 16, 24,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: secondaryColor.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text('New Habit', style: AppTypography.headlineMedium(textColor)),
            const SizedBox(height: 20),

            // Emoji picker
            Text('Choose emoji', style: AppTypography.labelMedium(secondaryColor)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: AppConstants.habitEmojis.map((emoji) => GestureDetector(
                onTap: () => setState(() => _selectedEmoji = emoji),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 44, height: 44,
                  decoration: BoxDecoration(
                    color: _selectedEmoji == emoji
                        ? Color(_selectedColor).withOpacity(0.2)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _selectedEmoji == emoji
                          ? Color(_selectedColor)
                          : Colors.transparent,
                    ),
                  ),
                  child: Center(child: Text(emoji, style: const TextStyle(fontSize: 22))),
                ),
              )).toList(),
            ),
            const SizedBox(height: 20),

            // Title
            TextField(
              controller: _titleController,
              style: AppTypography.bodyLarge(textColor),
              decoration: const InputDecoration(hintText: 'Habit name'),
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _descController,
              style: AppTypography.bodyMedium(textColor),
              decoration: const InputDecoration(hintText: 'Why this habit? (optional)'),
            ),
            const SizedBox(height: 20),

            // Color picker
            Text('Color', style: AppTypography.labelMedium(secondaryColor)),
            const SizedBox(height: 8),
            Row(
              children: AppColors.habitColors.map((color) => GestureDetector(
                onTap: () => setState(() => _selectedColor = color.value),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 32, height: 32,
                  margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: _selectedColor == color.value ? Colors.white : Colors.transparent,
                      width: 2,
                    ),
                    boxShadow: _selectedColor == color.value
                        ? [BoxShadow(color: color.withOpacity(0.5), blurRadius: 8)]
                        : null,
                  ),
                ),
              )).toList(),
            ),
            const SizedBox(height: 20),

            // Frequency
            Text('Frequency', style: AppTypography.labelMedium(secondaryColor)),
            const SizedBox(height: 8),
            Row(
              children: [
                _FreqButton(
                  label: 'Daily',
                  selected: _frequency == 'daily',
                  onTap: () => setState(() => _frequency = 'daily'),
                ),
                const SizedBox(width: 8),
                _FreqButton(
                  label: 'Weekly',
                  selected: _frequency == 'weekly',
                  onTap: () => setState(() => _frequency = 'weekly'),
                ),
              ],
            ),
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: GradientButton(
                label: 'Plant Habit',
                gradient: AppColors.habitGradient,
                icon: Icons.local_florist_rounded,
                onPressed: _titleController.text.trim().isNotEmpty ? _addHabit : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FreqButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FreqButton({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? AppColors.success.withOpacity(0.15) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? AppColors.success : Colors.grey.withOpacity(0.3),
              width: selected ? 1.5 : 0.5,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                color: selected ? AppColors.success : Colors.grey,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
