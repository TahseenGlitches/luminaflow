import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../providers/task_provider.dart';
import '../../providers/habit_provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/note_provider.dart' show focusProvider, FocusState;
import '../../shared/widgets/glass_card.dart';

/// LuminaFlow Dashboard - Lumina Home Screen
class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen>
    with TickerProviderStateMixin {
  late AnimationController _headerController;
  late Animation<double> _headerFade;
  late Animation<Offset> _headerSlide;

  String get _dailyQuote {
    final dayOfYear = DateTime.now().difference(DateTime(DateTime.now().year)).inDays;
    return AppConstants.dailyQuotes[dayOfYear % AppConstants.dailyQuotes.length];
  }

  List<Color> get _timeGradient {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 9) return AppColors.dawnGradient;
    if (hour >= 9 && hour < 17) return AppColors.dayGradient;
    if (hour >= 17 && hour < 20) return AppColors.duskGradient;
    return AppColors.nightGradient;
  }

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) return 'Good Morning';
    if (hour >= 12 && hour < 17) return 'Good Afternoon';
    if (hour >= 17 && hour < 21) return 'Good Evening';
    return 'Good Night';
  }

  @override
  void initState() {
    super.initState();
    _headerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _headerFade = CurvedAnimation(
      parent: _headerController,
      curve: Curves.easeOut,
    );
    _headerSlide = Tween<Offset>(
      begin: const Offset(0, 0.15),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _headerController,
      curve: Curves.easeOutCubic,
    ));

    _headerController.forward();
  }

  @override
  void dispose() {
    _headerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeState = ref.watch(themeProvider);
    final taskState = ref.watch(taskProvider);
    final habitState = ref.watch(habitProvider);
    final focusState = ref.watch(focusProvider);

    final userName = themeState.userName;
    final displayName = userName.isNotEmpty ? userName : 'Friend';

    final taskProgress = taskState.tasks.isEmpty
        ? 0.0
        : (taskState.completedToday.length /
                math.max(taskState.tasks.where((t) => t.isDueToday).length +
                    taskState.completedToday.length, 1))
            .clamp(0.0, 1.0);
    final habitProgress = habitState.todayCompletionRate.clamp(0.0, 1.0);
    final focusProgress = math.min(focusState.todayFocusMinutes / 120.0, 1.0);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // ─── Background Gradient ─────────────────────────────
          AnimatedContainer(
            duration: const Duration(seconds: 2),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: _timeGradient,
                stops: _timeGradient.length == 4
                    ? const [0.0, 0.3, 0.7, 1.0]
                    : const [0.0, 0.25, 0.5, 0.75, 1.0],
              ),
            ),
          ),

          // ─── Floating orb decoration ─────────────────────────
          Positioned(
            top: -60,
            right: -60,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.auroraTeal.withOpacity(0.2),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 200,
            left: -80,
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.roseAccent.withOpacity(0.1),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // ─── Main Content ─────────────────────────────────────
          SafeArea(
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                // Header
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                    child: FadeTransition(
                      opacity: _headerFade,
                      child: SlideTransition(
                        position: _headerSlide,
                        child: _buildHeader(context, displayName),
                      ),
                    ),
                  ),
                ),

                // Flow Circle
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: FlowCircleWidget(
                        taskProgress: taskProgress,
                        habitProgress: habitProgress,
                        focusProgress: focusProgress,
                        size: 200,
                      ).animate().scale(
                            delay: 300.ms,
                            duration: 600.ms,
                            curve: Curves.elasticOut,
                            begin: const Offset(0.6, 0.6),
                            end: const Offset(1, 1),
                          ),
                    ),
                  ),
                ),

                // Quick Stats Row
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
                    child: _buildQuickStats(
                      context,
                      taskState,
                      habitState,
                      focusState,
                    ),
                  ),
                ),

                // Daily Quote
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
                    child: _buildDailyQuote(context)
                        .animate()
                        .fadeIn(delay: 500.ms, duration: 500.ms)
                        .slideY(begin: 0.2, end: 0, delay: 500.ms),
                  ),
                ),

                // Today's Overview section
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
                    child: Text(
                      "Today's Flow",
                      style: AppTypography.headlineSmall(Colors.white),
                    ).animate().fadeIn(delay: 600.ms),
                  ),
                ),

                // Quick Action Cards
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.3,
                    ),
                    delegate: SliverChildListDelegate([
                      _buildActionCard(
                        context,
                        icon: Icons.task_alt_rounded,
                        label: 'Tasks',
                        value:
                            '${taskState.todayTasks.length} today',
                        gradient: AppColors.taskGradient,
                        onTap: () => context.go('/tasks'),
                        delay: 0,
                      ),
                      _buildActionCard(
                        context,
                        icon: Icons.timer_rounded,
                        label: 'Focus',
                        value:
                            '${focusState.todayFocusMinutes}m today',
                        gradient: AppColors.focusGradient,
                        onTap: () => context.go('/focus'),
                        delay: 100,
                      ),
                      _buildActionCard(
                        context,
                        icon: Icons.local_florist_rounded,
                        label: 'Habits',
                        value:
                            '${habitState.completedTodayCount}/${habitState.totalActiveCount}',
                        gradient: AppColors.habitGradient,
                        onTap: () => context.go('/habits'),
                        delay: 200,
                      ),
                      _buildActionCard(
                        context,
                        icon: Icons.auto_awesome_rounded,
                        label: 'Breathe',
                        value: 'Take a moment',
                        gradient: const [
                          AppColors.sageMist,
                          AppColors.deepSage,
                        ],
                        onTap: () => context.push('/breathing'),
                        delay: 300,
                      ),
                    ]),
                  ),
                ),

                // Today's Tasks preview
                if (taskState.todayTasks.isNotEmpty) ...[
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Today's Tasks",
                            style: AppTypography.headlineSmall(Colors.white),
                          ),
                          TextButton(
                            onPressed: () => context.go('/tasks'),
                            child: Text(
                              'See all',
                              style: AppTypography.labelMedium(
                                AppColors.auroraTeal,
                              ),
                            ),
                          ),
                        ],
                      ).animate().fadeIn(delay: 700.ms),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final task = taskState.todayTasks
                              .take(3)
                              .toList()[index];
                          return _buildTaskPreview(context, ref, task, index);
                        },
                        childCount: taskState.todayTasks.take(3).length,
                      ),
                    ),
                  ),
                ],

                // Bottom padding
                const SliverToBoxAdapter(
                  child: SizedBox(height: 40),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, String name) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _greeting,
                style: AppTypography.bodyMedium(
                  Colors.white.withOpacity(0.7),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                name,
                style: AppTypography.displaySmall(Colors.white),
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                DateFormat('EEEE, MMMM d').format(DateTime.now()),
                style: AppTypography.bodySmall(
                  Colors.white.withOpacity(0.6),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        GestureDetector(
          onTap: () {
            HapticFeedback.lightImpact();
            context.push('/settings');
          },
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.12),
              border: Border.all(
                color: Colors.white.withOpacity(0.2),
                width: 0.5,
              ),
            ),
            child: const Icon(
              Icons.settings_outlined,
              color: Colors.white,
              size: 20,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickStats(
    BuildContext context,
    TaskState taskState,
    HabitState habitState,
    FocusState focusState,
  ) {
    return Row(
      children: [
        _StatChip(
          icon: Icons.check_circle_outline_rounded,
          label: '${taskState.completedToday.length} done',
          color: AppColors.auroraTeal,
        ),
        const SizedBox(width: 8),
        _StatChip(
          icon: Icons.local_fire_department_rounded,
          label: '${habitState.activeHabits.isNotEmpty ? habitState.activeHabits.map((h) => h.currentStreak).fold(0, (a, b) => a > b ? a : b) : 0}d streak',
          color: AppColors.roseAccent,
        ),
        const SizedBox(width: 8),
        _StatChip(
          icon: Icons.timer_outlined,
          label: '${focusState.todayFocusMinutes}m focus',
          color: AppColors.lavender,
        ),
      ],
    );
  }

  Widget _buildDailyQuote(BuildContext context) {
    return GlassCard(
      backgroundColor: Colors.white.withOpacity(0.1),
      borderColor: Colors.white.withOpacity(0.15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.auto_awesome_rounded,
                size: 16,
                color: AppColors.goldenAmber,
              ),
              const SizedBox(width: 8),
              Text(
                'Moment of Calm',
                style: AppTypography.labelMedium(
                  AppColors.goldenAmber,
                ).copyWith(letterSpacing: 1.0),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '"$_dailyQuote"',
            style: AppTypography.quote(Colors.white.withOpacity(0.9)),
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    required List<Color> gradient,
    required VoidCallback onTap,
    required int delay,
  }) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: gradient,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: gradient.first.withOpacity(0.3),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: Colors.white, size: 18),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTypography.labelSmall(
                    Colors.white.withOpacity(0.8),
                  ).copyWith(letterSpacing: 1.0),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: AppTypography.titleSmall(Colors.white),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ],
        ),
      )
          .animate()
          .fadeIn(delay: Duration(milliseconds: 600 + delay), duration: 400.ms)
          .slideY(
            begin: 0.2,
            end: 0,
            delay: Duration(milliseconds: 600 + delay),
            duration: 400.ms,
          ),
    );
  }

  Widget _buildTaskPreview(
    BuildContext context,
    WidgetRef ref,
    dynamic task,
    int index,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: GlassCard(
        backgroundColor: Colors.white.withOpacity(0.1),
        borderColor: Colors.white.withOpacity(0.15),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        onTap: () => context.go('/tasks'),
        child: Row(
          children: [
            GestureDetector(
              onTap: () {
                HapticFeedback.mediumImpact();
                ref
                    .read(taskProvider.notifier)
                    .toggleCompletion(task.id);
              },
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withOpacity(0.5),
                    width: 1.5,
                  ),
                ),
                child: task.isCompleted
                    ? const Icon(Icons.check, color: Colors.white, size: 14)
                    : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                task.title,
                style: AppTypography.bodyMedium(
                  Colors.white.withOpacity(0.9),
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            PriorityOrb(priority: task.priority, size: 8),
          ],
        ),
      )
          .animate()
          .fadeIn(
            delay: Duration(milliseconds: 700 + index * 100),
            duration: 400.ms,
          )
          .slideX(
            begin: -0.1,
            end: 0,
            delay: Duration(milliseconds: 700 + index * 100),
          ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _StatChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3), width: 0.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTypography.labelSmall(color),
          ),
        ],
      ),
    );
  }
}
