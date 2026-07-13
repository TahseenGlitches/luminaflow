import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:confetti/confetti.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/task_model.dart';
import '../../providers/task_provider.dart';
import '../../shared/widgets/glass_card.dart';

const _uuid = Uuid();

class TasksScreen extends ConsumerStatefulWidget {
  const TasksScreen({super.key});

  @override
  ConsumerState<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends ConsumerState<TasksScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late ConfettiController _confettiController;
  final _searchController = TextEditingController();
  bool _showSearch = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 2));

    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        final filters = [
          TaskFilter.all,
          TaskFilter.today,
          TaskFilter.upcoming,
          TaskFilter.completed,
        ];
        ref.read(taskProvider.notifier).setFilter(filters[_tabController.index]);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _confettiController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _showAddTaskSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _AddTaskSheet(
        onTaskAdded: () {
          HapticFeedback.mediumImpact();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final taskState = ref.watch(taskProvider);
    final textColor =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final bgColor =
        isDark ? AppColors.darkBackground : AppColors.lightBackground;

    return Scaffold(
      backgroundColor: bgColor,
      body: Stack(
        children: [
          // Background gradient accent
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 200,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.auroraTeal.withOpacity(isDark ? 0.15 : 0.08),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Flow Tasks',
                              style: AppTypography.displaySmall(textColor),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${taskState.tasks.where((t) => !t.isCompleted).length} remaining',
                              style: AppTypography.bodySmall(
                                isDark
                                    ? AppColors.darkTextSecondary
                                    : AppColors.lightTextSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Search toggle
                      IconButton(
                        onPressed: () {
                          setState(() => _showSearch = !_showSearch);
                          if (!_showSearch) {
                            _searchController.clear();
                            ref
                                .read(taskProvider.notifier)
                                .setSearchQuery('');
                          }
                        },
                        icon: Icon(
                          _showSearch ? Icons.close_rounded : Icons.search_rounded,
                          color: textColor,
                        ),
                      ),
                    ],
                  ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.2),
                ),

                // Search bar
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  height: _showSearch ? 56 : 0,
                  child: _showSearch
                      ? Padding(
                          padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                          child: TextField(
                            controller: _searchController,
                            onChanged: (v) => ref
                                .read(taskProvider.notifier)
                                .setSearchQuery(v),
                            decoration: InputDecoration(
                              hintText: 'Search tasks...',
                              prefixIcon: const Icon(Icons.search_rounded),
                              border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(AppTheme.borderRadius),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                            ),
                            autofocus: true,
                          ),
                        )
                      : const SizedBox.shrink(),
                ),

                // Tab Bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: TabBar(
                    controller: _tabController,
                    isScrollable: true,
                    tabAlignment: TabAlignment.start,
                    dividerColor: Colors.transparent,
                    indicator: BoxDecoration(
                      color: AppColors.auroraTeal.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    indicatorSize: TabBarIndicatorSize.tab,
                    labelColor: AppColors.auroraTeal,
                    unselectedLabelColor: isDark
                        ? AppColors.darkTextTertiary
                        : AppColors.lightTextTertiary,
                    labelStyle: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                    unselectedLabelStyle: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                    ),
                    tabs: const [
                      Tab(text: 'All'),
                      Tab(text: 'Today'),
                      Tab(text: 'Upcoming'),
                      Tab(text: 'Done'),
                    ],
                  ),
                ),

                // Task List
                Expanded(
                  child: taskState.isLoading
                      ? _buildLoading()
                      : taskState.filteredTasks.isEmpty
                          ? _buildEmpty(context, isDark, textColor)
                          : SlidableAutoCloseBehavior(
                              child: ListView.builder(
                                padding: const EdgeInsets.fromLTRB(
                                    24, 16, 24, 100),
                                physics: const BouncingScrollPhysics(),
                                itemCount: taskState.filteredTasks.length,
                                itemBuilder: (context, index) {
                                  final task =
                                      taskState.filteredTasks[index];
                                  return _TaskCard(
                                    task: task,
                                    isDark: isDark,
                                    onComplete: () async {
                                      await ref
                                          .read(taskProvider.notifier)
                                          .toggleCompletion(task.id);
                                      if (!task.isCompleted) {
                                        _confettiController.play();
                                      }
                                    },
                                    onDelete: () => ref
                                        .read(taskProvider.notifier)
                                        .deleteTask(task.id),
                                    index: index,
                                  );
                                },
                              ),
                            ),
                ),
              ],
            ),
          ),

          // Confetti
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              particleDrag: 0.05,
              emissionFrequency: 0.3,
              numberOfParticles: 20,
              colors: const [
                AppColors.auroraTeal,
                AppColors.roseAccent,
                AppColors.goldenAmber,
                AppColors.lavender,
                AppColors.success,
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddTaskSheet(context),
        backgroundColor: AppColors.auroraTeal,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Task'),
      ).animate().scale(delay: 300.ms, curve: Curves.elasticOut),
    );
  }

  Widget _buildLoading() {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 100),
      itemCount: 5,
      itemBuilder: (_, i) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: ShimmerBox(height: 80, borderRadius: AppTheme.cardBorderRadius),
      ),
    );
  }

  Widget _buildEmpty(BuildContext context, bool isDark, Color textColor) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.auroraTeal.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.task_alt_rounded,
              size: 36,
              color: AppColors.auroraTeal,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'No tasks here',
            style: AppTypography.headlineSmall(textColor),
          ),
          const SizedBox(height: 8),
          Text(
            'Add a task to start your flow',
            style: AppTypography.bodyMedium(
              isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
            ),
          ),
        ],
      ).animate().fadeIn(duration: 500.ms).scale(begin: const Offset(0.9, 0.9)),
    );
  }
}

class _TaskCard extends ConsumerStatefulWidget {
  final TaskModel task;
  final bool isDark;
  final VoidCallback onComplete;
  final VoidCallback onDelete;
  final int index;

  const _TaskCard({
    required this.task,
    required this.isDark,
    required this.onComplete,
    required this.onDelete,
    required this.index,
  });

  @override
  ConsumerState<_TaskCard> createState() => _TaskCardState();
}

class _TaskCardState extends ConsumerState<_TaskCard> {
  bool _expanded = false;

  Color get _priorityColor {
    switch (widget.task.priority) {
      case 'high':
        return AppColors.priorityHigh;
      case 'low':
        return AppColors.priorityLow;
      default:
        return AppColors.priorityMedium;
    }
  }

  @override
  Widget build(BuildContext context) {
    final textColor = widget.isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final secondaryColor = widget.isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Slidable(
        key: ValueKey(widget.task.id),
        startActionPane: ActionPane(
          motion: const DrawerMotion(),
          extentRatio: 0.25,
          children: [
            SlidableAction(
              onPressed: (_) => widget.onComplete(),
              backgroundColor: AppColors.success,
              foregroundColor: Colors.white,
              icon: Icons.check_circle_outline_rounded,
              label: widget.task.isCompleted ? 'Undo' : 'Done',
              borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(AppTheme.cardBorderRadius),
              ),
            ),
          ],
        ),
        endActionPane: ActionPane(
          motion: const DrawerMotion(),
          extentRatio: 0.25,
          children: [
            SlidableAction(
              onPressed: (_) => widget.onDelete(),
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
              icon: Icons.delete_outline_rounded,
              label: 'Delete',
              borderRadius: const BorderRadius.horizontal(
                right: Radius.circular(AppTheme.cardBorderRadius),
              ),
            ),
          ],
        ),
        child: GestureDetector(
          onTap: () {
            if (widget.task.subtasks.isNotEmpty) {
              setState(() => _expanded = !_expanded);
              HapticFeedback.selectionClick();
            }
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            decoration: BoxDecoration(
              color: widget.isDark ? AppColors.darkCard : AppColors.lightCard,
              borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
              border: Border(
                left: BorderSide(color: _priorityColor, width: 3),
                top: BorderSide(
                  color: widget.isDark
                      ? AppColors.darkBorder.withOpacity(0.3)
                      : AppColors.lightBorder.withOpacity(0.5),
                  width: 0.5,
                ),
                right: BorderSide(
                  color: widget.isDark
                      ? AppColors.darkBorder.withOpacity(0.3)
                      : AppColors.lightBorder.withOpacity(0.5),
                  width: 0.5,
                ),
                bottom: BorderSide(
                  color: widget.isDark
                      ? AppColors.darkBorder.withOpacity(0.3)
                      : AppColors.lightBorder.withOpacity(0.5),
                  width: 0.5,
                ),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Completion checkbox
                      GestureDetector(
                        onTap: () {
                          HapticFeedback.mediumImpact();
                          widget.onComplete();
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: widget.task.isCompleted
                                ? AppColors.auroraTeal
                                : Colors.transparent,
                            border: Border.all(
                              color: widget.task.isCompleted
                                  ? AppColors.auroraTeal
                                  : secondaryColor.withOpacity(0.5),
                              width: 1.5,
                            ),
                          ),
                          child: widget.task.isCompleted
                              ? const Icon(
                                  Icons.check_rounded,
                                  color: Colors.white,
                                  size: 14,
                                )
                              : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.task.title,
                              style: AppTypography.titleMedium(textColor)
                                  .copyWith(
                                decoration: widget.task.isCompleted
                                    ? TextDecoration.lineThrough
                                    : null,
                                color: widget.task.isCompleted
                                    ? secondaryColor
                                    : textColor,
                              ),
                            ),
                            if (widget.task.description != null &&
                                widget.task.description!.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                widget.task.description!,
                                style: AppTypography.bodySmall(secondaryColor),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                PriorityOrb(
                                    priority: widget.task.priority, size: 8),
                                const SizedBox(width: 6),
                                Text(
                                  widget.task.priority.toUpperCase(),
                                  style: AppTypography.labelSmall(
                                    _priorityColor,
                                  ),
                                ),
                                if (widget.task.dueDate != null) ...[
                                  const SizedBox(width: 12),
                                  Icon(
                                    Icons.schedule_rounded,
                                    size: 12,
                                    color: widget.task.isOverdue
                                        ? AppColors.error
                                        : secondaryColor,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    _formatDate(widget.task.dueDate!),
                                    style: AppTypography.labelSmall(
                                      widget.task.isOverdue
                                          ? AppColors.error
                                          : secondaryColor,
                                    ),
                                  ),
                                ],
                                if (widget.task.subtasks.isNotEmpty) ...[
                                  const SizedBox(width: 12),
                                  Icon(
                                    Icons.checklist_rounded,
                                    size: 12,
                                    color: secondaryColor,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${widget.task.subtasks.where((s) => s.isCompleted).length}/${widget.task.subtasks.length}',
                                    style:
                                        AppTypography.labelSmall(secondaryColor),
                                  ),
                                ],
                              ],
                            ),
                            if (widget.task.subtasks.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: widget.task.subtaskCompletion,
                                  backgroundColor: widget.isDark
                                      ? AppColors.darkBorder
                                      : AppColors.lightBorder,
                                  color: AppColors.auroraTeal,
                                  minHeight: 3,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (widget.task.subtasks.isNotEmpty)
                        Icon(
                          _expanded
                              ? Icons.keyboard_arrow_up_rounded
                              : Icons.keyboard_arrow_down_rounded,
                          color: secondaryColor,
                          size: 20,
                        ),
                    ],
                  ),
                ),

                // Expanded subtasks
                if (_expanded && widget.task.subtasks.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: widget.isDark
                          ? AppColors.darkBackground.withOpacity(0.5)
                          : AppColors.lightBackground.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: widget.task.subtasks
                          .map(
                            (subtask) => _SubtaskRow(
                              subtask: subtask,
                              taskId: widget.task.id,
                              isDark: widget.isDark,
                            ),
                          )
                          .toList(),
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 200.ms)
                      .slideY(begin: -0.1, end: 0),
              ],
            ),
          ),
        ),
      )
          .animate()
          .fadeIn(
            delay: Duration(milliseconds: widget.index * 60),
            duration: 350.ms,
          )
          .slideX(
            begin: -0.05,
            end: 0,
            delay: Duration(milliseconds: widget.index * 60),
          ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final dateOnly = DateTime(date.year, date.month, date.day);

    if (dateOnly == today) return 'Today';
    if (dateOnly == tomorrow) return 'Tomorrow';
    return DateFormat('MMM d').format(date);
  }
}

class _SubtaskRow extends ConsumerWidget {
  final SubtaskModel subtask;
  final String taskId;
  final bool isDark;

  const _SubtaskRow({
    required this.subtask,
    required this.taskId,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textColor =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              ref
                  .read(taskProvider.notifier)
                  .toggleSubtask(taskId, subtask.id);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                color: subtask.isCompleted ? AppColors.auroraTeal : Colors.transparent,
                border: Border.all(
                  color: subtask.isCompleted
                      ? AppColors.auroraTeal
                      : textColor.withOpacity(0.5),
                  width: 1.5,
                ),
              ),
              child: subtask.isCompleted
                  ? const Icon(Icons.check_rounded, color: Colors.white, size: 12)
                  : null,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              subtask.title,
              style: AppTypography.bodySmall(
                subtask.isCompleted ? textColor.withOpacity(0.5) : textColor,
              ).copyWith(
                decoration:
                    subtask.isCompleted ? TextDecoration.lineThrough : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Add Task Bottom Sheet ────────────────────────────────────────────────────

class _AddTaskSheet extends ConsumerStatefulWidget {
  final VoidCallback onTaskAdded;

  const _AddTaskSheet({required this.onTaskAdded});

  @override
  ConsumerState<_AddTaskSheet> createState() => _AddTaskSheetState();
}

class _AddTaskSheetState extends ConsumerState<_AddTaskSheet> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _subtaskController = TextEditingController();
  String _priority = 'medium';
  DateTime? _dueDate;
  String? _recurrence;
  final List<SubtaskModel> _subtasks = [];
  bool _isNlpParsed = false;
  Map<String, dynamic>? _parsedData;

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _subtaskController.dispose();
    super.dispose();
  }

  void _parseNlp(String text) {
    if (text.length > 3) {
      final parsed = TaskNotifier.parseNaturalLanguage(text);
      setState(() {
        _parsedData = parsed;
        _isNlpParsed = true;
        _dueDate = parsed['dueDate'] as DateTime?;
        _priority = parsed['priority'] as String;
        _recurrence = parsed['recurrence'] as String?;
      });
    }
  }

  Future<void> _addTask() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) return;

    await ref.read(taskProvider.notifier).addTask(
          title: _parsedData?['title'] ?? title,
          description:
              _descController.text.isEmpty ? null : _descController.text.trim(),
          dueDate: _dueDate,
          priority: _priority,
          subtasks: _subtasks,
          recurrence: _recurrence,
        );

    widget.onTaskAdded();
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final secondaryColor =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final bgColor = isDark ? AppColors.darkSurface : AppColors.lightSurface;

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(
        24,
        16,
        24,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: secondaryColor.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),

            Text(
              'New Task',
              style: AppTypography.headlineMedium(textColor),
            ),
            const SizedBox(height: 4),
            Text(
              'Try: "Submit report tomorrow urgent"',
              style: AppTypography.bodySmall(secondaryColor),
            ),
            const SizedBox(height: 20),

            // Title with NLP
            TextField(
              controller: _titleController,
              onChanged: _parseNlp,
              style: AppTypography.bodyLarge(textColor),
              decoration: const InputDecoration(
                hintText: 'What needs to get done?',
              ),
              textCapitalization: TextCapitalization.sentences,
            ),

            // NLP parsed indicators
            if (_isNlpParsed && (_dueDate != null || _recurrence != null)) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  if (_dueDate != null)
                    _NlpChip(
                      label: DateFormat('MMM d').format(_dueDate!),
                      icon: Icons.schedule_rounded,
                      color: AppColors.auroraTeal,
                    ),
                  if (_recurrence != null)
                    _NlpChip(
                      label: _recurrence!,
                      icon: Icons.repeat_rounded,
                      color: AppColors.sageMist,
                    ),
                ],
              ),
            ],

            const SizedBox(height: 16),

            TextField(
              controller: _descController,
              style: AppTypography.bodyMedium(textColor),
              maxLines: 2,
              decoration: const InputDecoration(
                hintText: 'Add a note (optional)',
              ),
            ),

            const SizedBox(height: 20),

            // Priority selector
            Text(
              'Priority',
              style: AppTypography.labelMedium(secondaryColor),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _PriorityButton(
                  label: 'Low',
                  color: AppColors.priorityLow,
                  selected: _priority == 'low',
                  onTap: () => setState(() => _priority = 'low'),
                ),
                const SizedBox(width: 8),
                _PriorityButton(
                  label: 'Medium',
                  color: AppColors.priorityMedium,
                  selected: _priority == 'medium',
                  onTap: () => setState(() => _priority = 'medium'),
                ),
                const SizedBox(width: 8),
                _PriorityButton(
                  label: 'High',
                  color: AppColors.priorityHigh,
                  selected: _priority == 'high',
                  onTap: () => setState(() => _priority = 'high'),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Date picker
            GestureDetector(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _dueDate ?? DateTime.now(),
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
                );
                if (picked != null) setState(() => _dueDate = picked);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkCard : AppColors.lightCard,
                  borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                  border: Border.all(
                    color: _dueDate != null
                        ? AppColors.auroraTeal.withOpacity(0.5)
                        : isDark
                            ? AppColors.darkBorder
                            : AppColors.lightBorder,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.calendar_today_rounded,
                      size: 18,
                      color: _dueDate != null
                          ? AppColors.auroraTeal
                          : secondaryColor,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      _dueDate != null
                          ? DateFormat('EEEE, MMMM d').format(_dueDate!)
                          : 'Set due date',
                      style: AppTypography.bodyMedium(
                        _dueDate != null ? textColor : secondaryColor,
                      ),
                    ),
                    const Spacer(),
                    if (_dueDate != null)
                      GestureDetector(
                        onTap: () => setState(() => _dueDate = null),
                        child: Icon(
                          Icons.close_rounded,
                          size: 16,
                          color: secondaryColor,
                        ),
                      ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Subtasks
            if (_subtasks.isNotEmpty) ...[
              Text(
                'Subtasks',
                style: AppTypography.labelMedium(secondaryColor),
              ),
              const SizedBox(height: 8),
              ..._subtasks.map((s) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      children: [
                        const Icon(Icons.drag_indicator_rounded,
                            size: 16, color: Colors.grey),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(s.title,
                              style: AppTypography.bodySmall(textColor)),
                        ),
                        GestureDetector(
                          onTap: () =>
                              setState(() => _subtasks.remove(s)),
                          child: const Icon(Icons.close_rounded,
                              size: 16, color: Colors.grey),
                        ),
                      ],
                    ),
                  )),
              const SizedBox(height: 8),
            ],

            // Add subtask
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _subtaskController,
                    style: AppTypography.bodySmall(textColor),
                    decoration: InputDecoration(
                      hintText: 'Add subtask...',
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onSubmitted: (v) {
                      if (v.trim().isNotEmpty) {
                        setState(() {
                          _subtasks.add(SubtaskModel(
                            id: _uuid.v4(),
                            title: v.trim(),
                          ));
                          _subtaskController.clear();
                        });
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () {
                    final text = _subtaskController.text.trim();
                    if (text.isNotEmpty) {
                      setState(() {
                        _subtasks.add(SubtaskModel(
                          id: _uuid.v4(),
                          title: text,
                        ));
                        _subtaskController.clear();
                      });
                    }
                  },
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.auroraTeal.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.add_rounded,
                        color: AppColors.auroraTeal),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Add button
            SizedBox(
              width: double.infinity,
              child: GradientButton(
                label: 'Add Task',
                icon: Icons.add_task_rounded,
                gradient: AppColors.taskGradient,
                onPressed: _titleController.text.trim().isNotEmpty
                    ? _addTask
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NlpChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;

  const _NlpChip({
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(label, style: AppTypography.labelSmall(color)),
        ],
      ),
    );
  }
}

class _PriorityButton extends StatelessWidget {
  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _PriorityButton({
    required this.label,
    required this.color,
    required this.selected,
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
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? color.withOpacity(0.2) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? color : color.withOpacity(0.3),
              width: selected ? 1.5 : 0.5,
            ),
          ),
          child: Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color,
                    boxShadow: selected
                        ? [
                            BoxShadow(
                              color: color.withOpacity(0.5),
                              blurRadius: 6,
                            )
                          ]
                        : null,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight:
                        selected ? FontWeight.w600 : FontWeight.w400,
                    color: selected ? color : Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
