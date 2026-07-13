import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/event_model.dart';
import '../../providers/note_provider.dart' show eventProvider;
import '../../shared/widgets/glass_card.dart';

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  CalendarFormat _calendarFormat = CalendarFormat.month;

  @override
  void initState() {
    super.initState();
    _selectedDay = DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final eventState = ref.watch(eventProvider);
    final textColor = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final bgColor = isDark ? AppColors.darkBackground : AppColors.lightBackground;
    final selectedEvents = eventState.eventsForDay(_selectedDay ?? DateTime.now());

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
                    AppColors.skyBlue.withOpacity(isDark ? 0.15 : 0.08),
                    Colors.transparent,
                  ],
                ),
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
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Horizon', style: AppTypography.displaySmall(textColor)),
                      IconButton(
                        onPressed: () => _showAddEventSheet(context),
                        icon: Container(
                          width: 40, height: 40,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(colors: AppColors.insightGradient),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.add_rounded, color: Colors.white, size: 20),
                        ),
                      ),
                    ],
                  ).animate().fadeIn(),
                ),

                // Calendar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: TableCalendar(
                    firstDay: DateTime.utc(2020),
                    lastDay: DateTime.utc(2030),
                    focusedDay: _focusedDay,
                    selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                    calendarFormat: _calendarFormat,
                    eventLoader: (day) => eventState.eventsForDay(day),
                    onDaySelected: (selected, focused) {
                      HapticFeedback.selectionClick();
                      setState(() {
                        _selectedDay = selected;
                        _focusedDay = focused;
                      });
                      ref.read(eventProvider.notifier).setFocusedDay(focused);
                    },
                    onFormatChanged: (format) => setState(() => _calendarFormat = format),
                    onPageChanged: (focused) => _focusedDay = focused,
                    calendarStyle: CalendarStyle(
                      outsideDaysVisible: false,
                      defaultTextStyle: AppTypography.bodyMedium(textColor),
                      weekendTextStyle: AppTypography.bodyMedium(textColor),
                      selectedDecoration: const BoxDecoration(
                        color: AppColors.auroraTeal,
                        shape: BoxShape.circle,
                      ),
                      todayDecoration: BoxDecoration(
                        color: AppColors.auroraTeal.withOpacity(0.2),
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.auroraTeal, width: 1),
                      ),
                      todayTextStyle: AppTypography.bodyMedium(AppColors.auroraTeal),
                      selectedTextStyle: AppTypography.bodyMedium(Colors.white),
                      markerDecoration: const BoxDecoration(
                        color: AppColors.roseAccent,
                        shape: BoxShape.circle,
                      ),
                      markerSize: 5,
                      markersMaxCount: 3,
                      cellMargin: const EdgeInsets.all(4),
                    ),
                    headerStyle: HeaderStyle(
                      formatButtonVisible: true,
                      titleCentered: true,
                      titleTextStyle: AppTypography.titleLarge(textColor),
                      formatButtonTextStyle: AppTypography.labelSmall(AppColors.auroraTeal),
                      formatButtonDecoration: BoxDecoration(
                        border: Border.all(color: AppColors.auroraTeal.withOpacity(0.5)),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      leftChevronIcon: Icon(Icons.chevron_left_rounded, color: textColor),
                      rightChevronIcon: Icon(Icons.chevron_right_rounded, color: textColor),
                    ),
                    daysOfWeekStyle: DaysOfWeekStyle(
                      weekdayStyle: AppTypography.labelSmall(
                        isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
                      ),
                      weekendStyle: AppTypography.labelSmall(
                        isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
                      ),
                    ),
                  ).animate().fadeIn(delay: 200.ms),
                ),

                // Events for selected day
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
                  child: Row(
                    children: [
                      Text(
                        selectedEvents.isEmpty ? 'No events' : '${selectedEvents.length} event${selectedEvents.length > 1 ? 's' : ''}',
                        style: AppTypography.titleSmall(
                          isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        DateFormat('MMM d, yyyy').format(_selectedDay ?? DateTime.now()),
                        style: AppTypography.titleSmall(AppColors.auroraTeal),
                      ),
                    ],
                  ),
                ),

                // Events list
                Expanded(
                  child: selectedEvents.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.event_available_rounded,
                                  size: 48,
                                  color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary),
                              const SizedBox(height: 12),
                              Text('Free day ahead',
                                  style: AppTypography.bodyMedium(
                                    isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
                                  )),
                            ],
                          ).animate().fadeIn(),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(24, 0, 24, 100),
                          itemCount: selectedEvents.length,
                          itemBuilder: (ctx, i) => _EventCard(
                            event: selectedEvents[i],
                            isDark: isDark,
                            index: i,
                            onDelete: () => ref.read(eventProvider.notifier).deleteEvent(selectedEvents[i].id),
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

  void _showAddEventSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddEventSheet(selectedDay: _selectedDay ?? DateTime.now()),
    );
  }
}

class _EventCard extends StatelessWidget {
  final EventModel event;
  final bool isDark;
  final int index;
  final VoidCallback onDelete;

  const _EventCard({
    required this.event,
    required this.isDark,
    required this.index,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final color = Color(event.colorValue);
    final textColor = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final secondaryColor = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Dismissible(
        key: ValueKey(event.id),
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
        child: Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkCard : AppColors.lightCard,
            borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
            border: Border(left: BorderSide(color: color, width: 3)),
          ),
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.event_rounded, color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(event.title, style: AppTypography.titleMedium(textColor)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.access_time_rounded, size: 12, color: secondaryColor),
                        const SizedBox(width: 4),
                        Text(
                          event.isAllDay
                              ? 'All day'
                              : '${DateFormat('h:mm a').format(event.startTime)} – ${DateFormat('h:mm a').format(event.endTime)}',
                          style: AppTypography.bodySmall(secondaryColor),
                        ),
                        if (event.location != null) ...[
                          const SizedBox(width: 12),
                          Icon(Icons.location_on_rounded, size: 12, color: secondaryColor),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(event.location!, style: AppTypography.bodySmall(secondaryColor), overflow: TextOverflow.ellipsis),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      )
          .animate()
          .fadeIn(delay: Duration(milliseconds: index * 80), duration: 350.ms)
          .slideX(begin: 0.1, end: 0, delay: Duration(milliseconds: index * 80)),
    );
  }
}

class _AddEventSheet extends ConsumerStatefulWidget {
  final DateTime selectedDay;
  const _AddEventSheet({required this.selectedDay});

  @override
  ConsumerState<_AddEventSheet> createState() => _AddEventSheetState();
}

class _AddEventSheetState extends ConsumerState<_AddEventSheet> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _locationController = TextEditingController();
  late DateTime _startTime;
  late DateTime _endTime;
  bool _isAllDay = false;
  int _colorValue = 0xFF4ECDC4;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _startTime = DateTime(widget.selectedDay.year, widget.selectedDay.month, widget.selectedDay.day, now.hour, 0);
    _endTime = _startTime.add(const Duration(hours: 1));
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _locationController.dispose();
    super.dispose();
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
      padding: EdgeInsets.fromLTRB(24, 16, 24, MediaQuery.of(context).viewInsets.bottom + 24),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: secondaryColor.withOpacity(0.3), borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 20),
            Text('New Event', style: AppTypography.headlineMedium(textColor)),
            const SizedBox(height: 20),

            TextField(
              controller: _titleController,
              style: AppTypography.bodyLarge(textColor),
              decoration: const InputDecoration(hintText: 'Event title'),
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _locationController,
              style: AppTypography.bodyMedium(textColor),
              decoration: const InputDecoration(hintText: 'Location (optional)', prefixIcon: Icon(Icons.location_on_outlined)),
            ),
            const SizedBox(height: 16),

            SwitchListTile(
              title: Text('All day', style: AppTypography.bodyMedium(textColor)),
              value: _isAllDay,
              onChanged: (v) => setState(() => _isAllDay = v),
              activeColor: AppColors.auroraTeal,
              contentPadding: EdgeInsets.zero,
            ),

            if (!_isAllDay) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: _TimePickerButton(label: 'Start', time: _startTime, onPick: (t) => setState(() => _startTime = t))),
                  const SizedBox(width: 12),
                  Expanded(child: _TimePickerButton(label: 'End', time: _endTime, onPick: (t) => setState(() => _endTime = t))),
                ],
              ),
            ],
            const SizedBox(height: 16),

            // Color
            Text('Color', style: AppTypography.labelMedium(secondaryColor)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: AppColors.habitColors.map((c) => GestureDetector(
                onTap: () => setState(() => _colorValue = c.value),
                child: Container(
                  width: 32, height: 32,
                  decoration: BoxDecoration(
                    color: c, shape: BoxShape.circle,
                    border: Border.all(color: _colorValue == c.value ? Colors.white : Colors.transparent, width: 2),
                  ),
                ),
              )).toList(),
            ),
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: GradientButton(
                label: 'Save Event',
                gradient: AppColors.insightGradient,
                icon: Icons.event_rounded,
                onPressed: _titleController.text.trim().isNotEmpty ? _saveEvent : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveEvent() async {
    await ref.read(eventProvider.notifier).addEvent(
      title: _titleController.text.trim(),
      description: _descController.text.trim().isEmpty ? null : _descController.text.trim(),
      startTime: _startTime,
      endTime: _endTime,
      isAllDay: _isAllDay,
      colorValue: _colorValue,
      location: _locationController.text.trim().isEmpty ? null : _locationController.text.trim(),
    );
    if (mounted) Navigator.pop(context);
  }
}

class _TimePickerButton extends StatelessWidget {
  final String label;
  final DateTime time;
  final ValueChanged<DateTime> onPick;

  const _TimePickerButton({required this.label, required this.time, required this.onPick});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: () async {
        final t = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(time));
        if (t != null) onPick(DateTime(time.year, time.month, time.day, t.hour, t.minute));
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.lightCard,
          borderRadius: BorderRadius.circular(AppTheme.borderRadius),
          border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder, width: 0.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: AppTypography.labelSmall(isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary)),
            const SizedBox(height: 4),
            Text(DateFormat('h:mm a').format(time), style: AppTypography.titleSmall(isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary)),
          ],
        ),
      ),
    );
  }
}
