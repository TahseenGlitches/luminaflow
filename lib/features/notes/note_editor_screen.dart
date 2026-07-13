import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../data/models/note_model.dart';
import '../../providers/note_provider.dart';

class NoteEditorScreen extends ConsumerStatefulWidget {
  final String? noteId;
  const NoteEditorScreen({super.key, this.noteId});

  @override
  ConsumerState<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends ConsumerState<NoteEditorScreen> {
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  Timer? _autosaveTimer;
  bool _isFocusMode = false;
  bool _hasChanges = false;
  NoteModel? _existingNote;
  final _tagController = TextEditingController();
  final List<String> _tags = [];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _contentController = TextEditingController();
    _loadNote();

    _titleController.addListener(_onTextChanged);
    _contentController.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _autosaveTimer?.cancel();
    _titleController.removeListener(_onTextChanged);
    _contentController.removeListener(_onTextChanged);
    _titleController.dispose();
    _contentController.dispose();
    _tagController.dispose();
    if (_hasChanges) _saveNote();
    super.dispose();
  }

  void _loadNote() {
    if (widget.noteId != null) {
      final noteState = ref.read(noteProvider);
      final note = noteState.notes.firstWhere(
        (n) => n.id == widget.noteId,
        orElse: () => NoteModel(
          id: '',
          title: '',
          content: '',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      );
      if (note.id.isNotEmpty) {
        _existingNote = note;
        _titleController.text = note.title;
        _contentController.text = note.content;
        _tags.addAll(note.tags);
      }
    }
  }

  void _onTextChanged() {
    if (!_hasChanges) setState(() => _hasChanges = true);
    _autosaveTimer?.cancel();
    _autosaveTimer = Timer(const Duration(seconds: 2), _saveNote);
  }

  Future<void> _saveNote() async {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();

    if (title.isEmpty && content.isEmpty) return;

    if (_existingNote != null) {
      await ref.read(noteProvider.notifier).updateNote(
        _existingNote!.copyWith(
          title: title,
          content: content,
          tags: _tags,
        ),
      );
    } else {
      final newNote = await ref.read(noteProvider.notifier).addNote(
        title: title.isEmpty ? 'Untitled' : title,
        content: content,
        tags: _tags,
      );
      setState(() {
        _existingNote = newNote;
        _hasChanges = false;
      });
      return;
    }
    setState(() => _hasChanges = false);
  }

  void _addTag(String tag) {
    final cleaned = tag.trim().toLowerCase().replaceAll(' ', '-');
    if (cleaned.isNotEmpty && !_tags.contains(cleaned)) {
      setState(() => _tags.add(cleaned));
      _tagController.clear();
      _hasChanges = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final secondaryColor = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final bgColor = isDark ? AppColors.darkBackground : AppColors.lightBackground;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            // App bar
            if (!_isFocusMode)
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        _autosaveTimer?.cancel();
                        if (_hasChanges) _saveNote();
                        Navigator.pop(context);
                      },
                      icon: Icon(Icons.arrow_back_ios_rounded, color: textColor),
                    ),
                    const Spacer(),
                    if (_hasChanges)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Text(
                          'Saving...',
                          style: AppTypography.labelSmall(secondaryColor),
                        ).animate().fadeIn(),
                      ),
                    IconButton(
                      onPressed: () => setState(() => _isFocusMode = true),
                      icon: Icon(Icons.fullscreen_rounded, color: secondaryColor),
                      tooltip: 'Focus mode',
                    ),
                    IconButton(
                      onPressed: () => _saveNote(),
                      icon: const Icon(Icons.save_rounded, color: AppColors.auroraTeal),
                      tooltip: 'Save',
                    ),
                  ],
                ).animate().fadeIn(),
              ),

            // Focus mode header
            if (_isFocusMode)
              GestureDetector(
                onTap: () => setState(() => _isFocusMode = false),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: secondaryColor.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ),
              ),

            // Editor
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Date stamp
                    if (!_isFocusMode)
                      Text(
                        DateFormat('EEEE, MMMM d, yyyy').format(DateTime.now()),
                        style: AppTypography.labelSmall(secondaryColor.withOpacity(0.6)),
                      ).animate().fadeIn(delay: 100.ms),

                    const SizedBox(height: 12),

                    // Title field
                    TextField(
                      controller: _titleController,
                      style: AppTypography.displaySmall(textColor),
                      maxLines: null,
                      keyboardType: TextInputType.multiline,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText: 'Title',
                        hintStyle: AppTypography.displaySmall(
                          secondaryColor.withOpacity(0.4),
                        ),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                        filled: false,
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Content field
                    TextField(
                      controller: _contentController,
                      style: AppTypography.bodyLarge(textColor).copyWith(
                        height: 1.8,
                      ),
                      maxLines: null,
                      keyboardType: TextInputType.multiline,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText: 'Start writing...',
                        hintStyle: AppTypography.bodyLarge(
                          secondaryColor.withOpacity(0.4),
                        ).copyWith(height: 1.8),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                        filled: false,
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Tags section
                    if (!_isFocusMode) ...[
                      Divider(
                        color: secondaryColor.withOpacity(0.2),
                        thickness: 0.5,
                      ),
                      const SizedBox(height: 12),

                      // Tags
                      if (_tags.isNotEmpty)
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: _tags.map((tag) => GestureDetector(
                            onTap: () => setState(() {
                              _tags.remove(tag);
                              _hasChanges = true;
                            }),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.goldenAmber.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: AppColors.goldenAmber.withOpacity(0.3),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text('#$tag', style: AppTypography.labelSmall(AppColors.goldenAmber)),
                                  const SizedBox(width: 4),
                                  Icon(Icons.close_rounded, size: 10, color: AppColors.goldenAmber),
                                ],
                              ),
                            ),
                          )).toList(),
                        ),

                      const SizedBox(height: 8),

                      // Tag input
                      Row(
                        children: [
                          const Icon(Icons.tag_rounded, size: 16, color: AppColors.goldenAmber),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _tagController,
                              style: AppTypography.bodySmall(textColor),
                              decoration: InputDecoration(
                                hintText: 'Add tag...',
                                hintStyle: AppTypography.bodySmall(
                                  secondaryColor.withOpacity(0.5),
                                ),
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.zero,
                                filled: false,
                              ),
                              onSubmitted: _addTag,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // Word count
                      Text(
                        '${_contentController.text.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length} words',
                        style: AppTypography.labelSmall(secondaryColor.withOpacity(0.5)),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
