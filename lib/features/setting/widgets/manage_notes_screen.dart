import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import 'package:tangrao/core/localization/localization_provider.dart';
import 'package:tangrao/data/database.dart';
import 'package:tangrao/data/db_helper.dart';

// ────────── Main widget class ──────────
class ManageNotesScreen extends StatefulWidget {
  const ManageNotesScreen({super.key});

  @override
  State<ManageNotesScreen> createState() => _ManageNotesScreenState();
}

// ────────── Main State class ──────────
class _ManageNotesScreenState extends State<ManageNotesScreen> {
  List<QuickNote> _notes = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  // ────────── Load notes ──────────
  Future<void> _loadNotes() async {
    try {
      final notes = await DatabaseHelper.instance.getQuickNotes();
      if (!mounted) return;
      setState(() {
        _notes = notes;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  // ────────── Add note ──────────
  Future<void> _addNote() async {
    final theme = Theme.of(context);
    final loc = context.read<LocalizationProvider>().loc;
    final controller = TextEditingController();

    // ────────── Show dialog to add note ──────────
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        // Border
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14.r),
        ),

        // title
        title: Text(
          loc.addNote,
          style: TextStyle(
            fontSize: 16.sp,
            color: theme.colorScheme.onSurface,
            fontWeight: FontWeight.bold,
          ),
        ),

        // Content
        content: SizedBox(
          width: 300,
          child: Row(
            children: [
              Container(
                width: 40.w,
                height: 40.h,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary,
                  borderRadius: BorderRadius.circular(7.r),
                  border: Border.all(
                    color: theme.colorScheme.primary,
                    width: 2.w, 
                  ),
                ),
              ),
              SizedBox(width: 12.w),

              Expanded(
                child: TextField(
                  controller: controller,
                  autofocus: true,
                  decoration: InputDecoration(hintText: loc.enterQuickNote),
                  onSubmitted: (_) => Navigator.pop(dialogContext, true),
                ),
              ),
            ],
          ),
        ),

        // Buttons
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(loc.cancel),
          ),

          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Theme.of(context).colorScheme.onPrimary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(7.r),
              ),
              minimumSize: Size(90.w, 50.h),
            ),
            child: Text(loc.save),
          ),
        ],
      ),
    );

    // Get the text from the controller
    final text = controller.text.trim();
    controller.dispose();

    // Insert the note if confirmed and text is not empty
    if (confirmed == true && text.isNotEmpty) {
      await DatabaseHelper.instance.insertQuickNote(text);
      await _loadNotes();
    }
  }

  // ────────── Delete note ──────────
  Future<void> _deleteNote(int id) async {
    await DatabaseHelper.instance.deleteQuickNote(id);
    await _loadNotes();
  }

  // ────────── Reorder notes ──────────
  Future<void> _onReorder(int oldIndex, int newIndex) async {
    setState(() {
      final item = _notes.removeAt(oldIndex);
      _notes.insert(newIndex, item);
    });
    await DatabaseHelper.instance.updateQuickNotesOrder(_notes);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = context.watch<LocalizationProvider>().loc;

    return Scaffold(
      // App Bar
      appBar: AppBar(
        backgroundColor: theme.colorScheme.surface,
        foregroundColor: theme.colorScheme.onSurface,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(LucideIcons.chevronLeft, size: 28.sp),
        ),
        title: Text(loc.manageNotes, style: TextStyle(fontSize: 14.sp)),
      ),

      // Body
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _notes.isEmpty
          ? Center(
              child: Text(
                loc.emptyNotes,
                style: TextStyle(
                  fontSize: 12.sp,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                ),
              ),
            )
          : ReorderableListView.builder(
              buildDefaultDragHandles: false,
              padding: EdgeInsets.fromLTRB(20.w, 15.h, 20.w, 100.h),
              itemCount: _notes.length,
              onReorderItem: _onReorder,
              itemBuilder: (context, index) {
                final note = _notes[index];
                return Container(
                  key: ValueKey(note.id),
                  padding: EdgeInsets.symmetric(vertical: 4.h),
                  margin: EdgeInsets.only(bottom: 8.h),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: ListTile(
                    leading: ReorderableDragStartListener(
                      index: index,
                      child: Icon(
                        LucideIcons.gripVertical,
                        size: 20.sp,
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.5,
                        ),
                      ),
                    ),

                    title: Row(
                      children: [
                        Container(
                          width: 40.w,
                          height: 40.h,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary,
                            borderRadius: BorderRadius.circular(7.r),
                            border: Border.all(
                              color: theme.colorScheme.onPrimary,
                              width: 2.w,
                            ),
                          ),
                        ),
                        SizedBox(width: 12.w),

                        Text(
                          note.note,
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),

                    trailing: IconButton(
                      onPressed: () => _deleteNote(note.id!),
                      icon: Icon(
                        LucideIcons.trash2,
                        size: 18.sp,
                        color: Colors.red,
                      ),
                    ),
                  ),
                );
              },
            ),

      // ────────── Floating Action Button ──────────
      floatingActionButton: FloatingActionButton(
        onPressed: _addNote,
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
        child: Icon(LucideIcons.plus, size: 24.sp),
      ),
    );
  }
}
