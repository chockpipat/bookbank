// ────────── Packages ──────────
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

// ────────── Theme & Localization ──────────
import 'package:tangrao/core/localization/localization_provider.dart';

// ────────── Database ──────────
import 'package:tangrao/data/database.dart';
import 'package:tangrao/data/db_helper.dart';

// ────────── Widgets ──────────
import 'package:tangrao/features/setting/widgets/editGroup/group_edit_dialog.dart';
import 'package:tangrao/features/setting/widgets/editGroup/group_avatar.dart';
import 'package:tangrao/features/setting/widgets/editGroup/providers/group_settings_provider.dart';
import 'package:tangrao/Widgets/has_error.dart';

class EditGroupSgreen extends StatefulWidget {
  const EditGroupSgreen({super.key});

  @override
  State<EditGroupSgreen> createState() => _EditGroupSgreenState();
}

class _EditGroupSgreenState extends State<EditGroupSgreen> {
  List<GroupSettings> _groupSettings = [];
  bool _isLoading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _loadGroupSettings();
  }

  // ────────── Load Group Settings ──────────
  Future<void> _loadGroupSettings() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    try {
      final settings = await DatabaseHelper.instance.getAllGroupSettings();
      if (!mounted) return;
      setState(() {
        _groupSettings = settings;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _hasError = true;
      });
    }
  }

  // ────────── Edit Group ──────────
  Future<void> _editGroup(GroupSettings settings) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) =>
          Dialog(child: GroupEditDialog(groupSettings: settings)),
    );
    if (result == true) {
      await _loadGroupSettings();
    }
  }

  // ────────── Delete Group ──────────
  Future<void> _deleteGroup(GroupSettings group) async {
    final loc = Provider.of<LocalizationProvider>(context, listen: false).loc;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
          side: BorderSide(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        title: Text(loc.confirmDelete),
        content: Text('${loc.delete} "${group.groupName}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(loc.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(loc.delete, style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final groupProvider = Provider.of<GroupSettingsProvider>(
        context,
        listen: false,
      );
      await groupProvider.deleteGroupSettings(group);
      if (!mounted) return;
      await _loadGroupSettings();
    }
  }

  // ────────── Reorder Groups ──────────
  Future<void> _onReorder(int oldIndex, int newIndex) async {
    setState(() {
      final item = _groupSettings.removeAt(oldIndex);
      _groupSettings.insert(newIndex, item);
    });

    if (!mounted) return;
    await context.read<GroupSettingsProvider>().reorderGroupSettings(
      _groupSettings,
    );
  }

  // ────────── Add Group ──────────
  Future<void> _addGroup() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => Dialog(
        child: GroupEditDialog(
          isNew: true,
          groupSettings: GroupSettings(
            groupId: '',
            groupName: '',
            iconKey: 'lucide:tag',
            savingsGoalEnabled: false,
            savingsGoalAmount: 0,
          ),
        ),
      ),
    );
    if (result == true) {
      await _loadGroupSettings();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = context.watch<LocalizationProvider>().loc;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: theme.colorScheme.surface,
        foregroundColor: theme.colorScheme.onSurface,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(LucideIcons.chevronLeft, size: 28.sp),
        ),

        title: Text(loc.editGroup, style: TextStyle(fontSize: 14.sp)),
      ),

      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _hasError
          ? Center(child: Haserror(loadData: _loadGroupSettings))
          : _groupSettings.isEmpty
          ? Center(
              child: Text(
                loc.noCategory,
                style: TextStyle(
                  fontSize: 12.sp,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                ),
              ),
            )
          : ReorderableListView.builder(
              padding: EdgeInsets.fromLTRB(20.w, 15.h, 20.w, 100.h),
              buildDefaultDragHandles: false,
              itemCount: _groupSettings.length,
              onReorderItem: _onReorder,
              itemBuilder: (context, index) {
                final group = _groupSettings[index];
                return _GroupTile(
                  key: ValueKey(group.id ?? group.groupId),
                  index: index,
                  group: group,
                  onEdit: () => _editGroup(group),
                  onDelete: () => _deleteGroup(group),
                );
              },
            ),

      floatingActionButton: FloatingActionButton(
        onPressed: _addGroup,
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
        child: Icon(LucideIcons.plus, size: 24.sp),
      ),
    );
  }
}

// ────────── Group Tile ──────────
class _GroupTile extends StatelessWidget {
  const _GroupTile({
    super.key,
    required this.index,
    required this.group,
    this.onEdit,
    this.onDelete,
  });

  final int index;
  final GroupSettings group;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ReorderableDragStartListener(
      index: index,
      child: Container(
        width: double.infinity,
        height: 60.h,
        alignment: Alignment.centerLeft,
        margin: EdgeInsets.only(bottom: 8.h),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: ListTile(
          contentPadding: EdgeInsets.symmetric(horizontal: 16.w),
          leading: GroupAvatar(
            iconKey: group.iconKey,
            imagePath: group.imagePath,
            size: 40,
            borderRadius: 10,
            backgroundColor: theme.scaffoldBackgroundColor,
            iconColor: theme.colorScheme.primary,
          ),
          title: Text(group.groupName, style: TextStyle(fontSize: 12.sp)),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                onPressed: onEdit,
                icon: Icon(
                  LucideIcons.pencil,
                  size: 18.sp,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
              IconButton(
                onPressed: onDelete,
                icon: Icon(LucideIcons.trash2, size: 18.sp, color: Colors.red),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
