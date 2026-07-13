import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/note_model.dart';
import '../../providers/note_provider.dart';
import '../../shared/widgets/glass_card.dart';

class NotesScreen extends ConsumerStatefulWidget {
  const NotesScreen({super.key});

  @override
  ConsumerState<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends ConsumerState<NotesScreen> {
  final _searchController = TextEditingController();
  bool _showSearch = false;
  bool _isGridView = true;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final noteState = ref.watch(noteProvider);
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
                    AppColors.goldenAmber.withOpacity(isDark ? 0.15 : 0.08),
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
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Sanctuary', style: AppTypography.displaySmall(textColor)),
                            Text(
                              '${noteState.filteredNotes.length} notes',
                              style: AppTypography.bodySmall(
                                isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          setState(() => _showSearch = !_showSearch);
                          if (!_showSearch) {
                            _searchController.clear();
                            ref.read(noteProvider.notifier).setSearchQuery('');
                          }
                        },
                        icon: Icon(
                          _showSearch ? Icons.close_rounded : Icons.search_rounded,
                          color: textColor,
                        ),
                      ),
                      IconButton(
                        onPressed: () => setState(() => _isGridView = !_isGridView),
                        icon: Icon(
                          _isGridView ? Icons.view_list_rounded : Icons.grid_view_rounded,
                          color: textColor,
                        ),
                      ),
                    ],
                  ).animate().fadeIn(),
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
                            onChanged: (v) => ref.read(noteProvider.notifier).setSearchQuery(v),
                            decoration: const InputDecoration(
                              hintText: 'Search notes...',
                              prefixIcon: Icon(Icons.search_rounded),
                            ),
                            autofocus: true,
                          ),
                        )
                      : const SizedBox.shrink(),
                ),

                const SizedBox(height: 16),

                // Notes grid/list
                Expanded(
                  child: noteState.isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : noteState.filteredNotes.isEmpty
                          ? _buildEmpty(context, isDark, textColor)
                          : _isGridView
                              ? _buildGrid(context, noteState.filteredNotes, isDark)
                              : _buildList(context, noteState.filteredNotes, isDark),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/note-editor'),
        backgroundColor: AppColors.goldenAmber,
        child: const Icon(Icons.edit_rounded, color: Colors.white),
      ).animate().scale(delay: 300.ms, curve: Curves.elasticOut),
    );
  }

  Widget _buildEmpty(BuildContext context, bool isDark, Color textColor) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('📝', style: TextStyle(fontSize: 60)),
          const SizedBox(height: 16),
          Text('Your sanctuary awaits', style: AppTypography.headlineSmall(textColor)),
          const SizedBox(height: 8),
          Text(
            'Capture your thoughts, ideas, and reflections',
            style: AppTypography.bodyMedium(
              isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          GradientButton(
            label: 'Write First Note',
            gradient: AppColors.noteGradient,
            icon: Icons.edit_rounded,
            onPressed: () => context.push('/note-editor'),
          ),
        ],
      ).animate().fadeIn().scale(begin: const Offset(0.9, 0.9)),
    );
  }

  Widget _buildGrid(BuildContext context, List<NoteModel> notes, bool isDark) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 100),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.85,
      ),
      itemCount: notes.length,
      itemBuilder: (_, i) => _NoteCard(note: notes[i], isDark: isDark, index: i, isGrid: true),
    );
  }

  Widget _buildList(BuildContext context, List<NoteModel> notes, bool isDark) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 100),
      itemCount: notes.length,
      itemBuilder: (_, i) => _NoteCard(note: notes[i], isDark: isDark, index: i, isGrid: false),
    );
  }
}

class _NoteCard extends ConsumerWidget {
  final NoteModel note;
  final bool isDark;
  final int index;
  final bool isGrid;

  const _NoteCard({
    required this.note,
    required this.isDark,
    required this.index,
    required this.isGrid,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textColor = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final secondaryColor = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final cardBg = note.colorValue != null && note.colorValue != 0
        ? Color(note.colorValue!).withOpacity(0.9)
        : (isDark ? AppColors.darkCard : AppColors.lightCard);

    final card = GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        context.push('/note-editor?id=${note.id}');
      },
      onLongPress: () {
        HapticFeedback.mediumImpact();
        _showOptionsSheet(context, ref);
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
          border: Border.all(
            color: note.isPinned
                ? AppColors.goldenAmber.withOpacity(0.4)
                : (isDark ? AppColors.darkBorder : AppColors.lightBorder).withOpacity(0.3),
            width: note.isPinned ? 1.5 : 0.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Pin indicator
            if (note.isPinned)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Icon(Icons.push_pin_rounded, size: 14, color: AppColors.goldenAmber),
              ),

            // Title
            Text(
              note.title.isEmpty ? 'Untitled' : note.title,
              style: AppTypography.titleMedium(textColor),
              maxLines: isGrid ? 2 : 1,
              overflow: TextOverflow.ellipsis,
            ),

            if (!isGrid) const SizedBox(height: 4),
            if (isGrid) const SizedBox(height: 6),

            // Preview
            if (isGrid)
              Expanded(
                child: Text(
                  note.preview,
                  style: AppTypography.bodySmall(secondaryColor),
                  maxLines: 5,
                  overflow: TextOverflow.ellipsis,
                ),
              )
            else
              Text(
                note.preview,
                style: AppTypography.bodySmall(secondaryColor),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),

            const SizedBox(height: 8),

            // Tags
            if (note.tags.isNotEmpty)
              Wrap(
                spacing: 4,
                children: note.tags.take(3).map((tag) => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.goldenAmber.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text('#$tag', style: AppTypography.labelSmall(AppColors.goldenAmber)),
                )).toList(),
              ),

            const SizedBox(height: 6),

            // Date
            Text(
              _formatDate(note.updatedAt),
              style: AppTypography.labelSmall(secondaryColor.withOpacity(0.7)),
            ),
          ],
        ),
      ),
    );

    return Padding(
      padding: EdgeInsets.only(bottom: isGrid ? 0 : 10),
      child: card,
    )
        .animate()
        .fadeIn(delay: Duration(milliseconds: index * 60), duration: 350.ms)
        .scale(
          begin: const Offset(0.95, 0.95),
          end: const Offset(1, 1),
          delay: Duration(milliseconds: index * 60),
        );
  }

  void _showOptionsSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.push_pin_rounded, color: AppColors.goldenAmber),
                title: Text(note.isPinned ? 'Unpin' : 'Pin'),
                onTap: () {
                  Navigator.pop(ctx);
                  ref.read(noteProvider.notifier).togglePin(note.id);
                },
              ),
              ListTile(
                leading: const Icon(Icons.edit_rounded),
                title: const Text('Edit'),
                onTap: () {
                  Navigator.pop(ctx);
                  context.push('/note-editor?id=${note.id}');
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
                title: const Text('Delete', style: TextStyle(color: AppColors.error)),
                onTap: () {
                  Navigator.pop(ctx);
                  ref.read(noteProvider.notifier).deleteNote(note.id);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    if (date.year == now.year && date.month == now.month && date.day == now.day) {
      return DateFormat('h:mm a').format(date);
    }
    return DateFormat('MMM d').format(date);
  }
}
