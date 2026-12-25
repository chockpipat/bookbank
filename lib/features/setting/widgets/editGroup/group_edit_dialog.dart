// ────────── Dart & Flutter ──────────
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

// ────────── Theme & Localization ──────────
import 'package:tangrao/core/theme/app_theme.dart';
import 'package:tangrao/core/localization/app_localizations.dart';
import 'package:tangrao/core/localization/localization_provider.dart';

// ────────── Data ──────────
import 'package:tangrao/data/database.dart';

// ────────── Group widgets ──────────
import 'package:tangrao/features/setting/widgets/editGroup/group_avatar.dart';
import 'package:tangrao/features/setting/widgets/editGroup/group_images.dart';
import 'package:tangrao/features/setting/widgets/editGroup/providers/group_settings_provider.dart';
import 'package:tangrao/features/setting/widgets/quick_note_icons.dart';

/// How a group's avatar is sourced.
enum _AvatarMode { icon, appImage, upload }

class GroupEditDialog extends StatefulWidget {
  final GroupSettings groupSettings;
  final bool isNew;

  const GroupEditDialog({
    super.key,
    required this.groupSettings,
    this.isNew = false,
  });

  @override
  State<GroupEditDialog> createState() => _GroupEditDialogState();
}

class _GroupEditDialogState extends State<GroupEditDialog> {
  late TextEditingController _nameController;
  late TextEditingController _amountController;
  late bool _savingsGoalEnabled;

  _AvatarMode _avatarMode = _AvatarMode.icon;
  String? _iconKey;
  String? _imagePath;

  // ────────── Lifecycle ──────────
  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.groupSettings.groupName,
    );

    _amountController = TextEditingController(
      text: widget.groupSettings.savingsGoalAmount.toStringAsFixed(2),
    );

    _savingsGoalEnabled = widget.groupSettings.savingsGoalEnabled;

    final settings = widget.groupSettings;
    if (settings.imagePath != null && settings.imagePath!.isNotEmpty) {
      _imagePath = settings.imagePath;
      _avatarMode = settings.imagePath!.startsWith('assets/')
          ? _AvatarMode.appImage
          : _AvatarMode.upload;
      _iconKey = null;
    } else {
      _iconKey = settings.iconKey ?? 'lucide:tag';
      _imagePath = null;
      _avatarMode = _AvatarMode.icon;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  // ────────── Avatar pickers ──────────

  Future<void> _pickIcon() async {
    final key = await showQuickNoteIconPicker(context);
    if (key != null && mounted) {
      setState(() {
        _avatarMode = _AvatarMode.icon;
        _iconKey = key;
        _imagePath = null;
      });
    }
  }

  Future<void> _pickUploadImage() async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );
      if (picked == null || !mounted) return;

      final savedPath = await _saveImageToAppDir(File(picked.path));
      if (!mounted) return;

      setState(() {
        _avatarMode = _AvatarMode.upload;
        _imagePath = savedPath;
        _iconKey = null;
      });
    } catch (_) {
      // Ignore picker errors (e.g. permission denied or unsupported platform).
    }
  }

  /// Copy an uploaded image into the app's documents directory and return its path.
  Future<String> _saveImageToAppDir(File source) async {
    final dir = await getApplicationDocumentsDirectory();
    final groupDir = Directory(p.join(dir.path, 'group_images'));
    if (!await groupDir.exists()) {
      await groupDir.create(recursive: true);
    }
    final ext = p.extension(source.path);
    final fileName =
        'group_${DateTime.now().millisecondsSinceEpoch}${ext.isEmpty ? '.png' : ext}';
    final dest = await source.copy(p.join(groupDir.path, fileName));
    return dest.path;
  }

  // ────────── Save ──────────
  Future<void> _saveSettings() async {
    if (_nameController.text.trim().isEmpty) return;

    final String? iconKey;
    final String? imagePath;
    switch (_avatarMode) {
      case _AvatarMode.icon:
        iconKey = _iconKey;
        imagePath = null;
      case _AvatarMode.appImage:
      case _AvatarMode.upload:
        iconKey = null;
        imagePath = _imagePath;
    }

    final savingsAmount = _savingsGoalEnabled
        ? double.tryParse(_amountController.text) ?? 0.0
        : 0.0;

    final updatedSettings = GroupSettings(
      id: widget.groupSettings.id,
      groupId: widget.groupSettings.groupId,
      groupName: _nameController.text.trim(),
      iconKey: iconKey,
      imagePath: imagePath,
      savingsGoalEnabled: _savingsGoalEnabled,
      savingsGoalAmount: savingsAmount,
      sortOrder: widget.groupSettings.sortOrder,
    );

    if (!mounted) return;
    final groupProvider = Provider.of<GroupSettingsProvider>(
      context,
      listen: false,
    );
    if (widget.isNew) {
      await groupProvider.addGroup(
        groupName: _nameController.text.trim(),
        iconKey: iconKey,
        imagePath: imagePath,
        savingsGoalEnabled: _savingsGoalEnabled,
        savingsGoalAmount: savingsAmount,
      );
    } else {
      await groupProvider.updateGroupSettings(updatedSettings);
    }
    // ignore: use_build_context_synchronously
    Navigator.of(context).pop(true);
  }

  // ────────── Avatar section builders ──────────
  Widget _modeButton(
    ThemeData theme,
    _AvatarMode mode,
    String label,
    IconData icon,
  ) {
    final selected = _avatarMode == mode;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _avatarMode = mode),
        child: Container(
          height: 40.h,
          decoration: BoxDecoration(
            color: selected
                ? theme.colorScheme.primary.withValues(alpha: 0.15)
                : theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(
              color: selected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.outline,
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16.sp,
                color: selected
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurface,
              ),
              SizedBox(width: 6.w),

              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: selected
                        ? theme.colorScheme.primary
                        : theme.colorScheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ────────── Icon content ──────────
  Widget _buildIconContent(ThemeData theme, AppLocalizations loc) {
    return Row(
      children: [
        GroupAvatar(iconKey: _iconKey, size: 56.w, borderRadius: 12.r),
        SizedBox(width: 12.w),
        Expanded(
          child: SizedBox(
            height: 44.h,
            child: OutlinedButton.icon(
              onPressed: _pickIcon,
              icon: Icon(Icons.emoji_emotions_outlined, size: 18.sp),
              label: Text(loc.chooseIcon, style: TextStyle(fontSize: 12.sp)),
              style: OutlinedButton.styleFrom(
                foregroundColor: theme.colorScheme.onSurface,
                side: BorderSide(color: theme.colorScheme.outline),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ────────── App image content ──────────
  Widget _buildAppImageContent(ThemeData theme) {
    return SizedBox(
      height: 200.h,
      child: GridView.builder(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          mainAxisSpacing: 10.w,
          crossAxisSpacing: 10.w,
          childAspectRatio: 1,
        ),
        itemCount: kGroupImages.length,
        itemBuilder: (context, index) {
          final path = kGroupImages[index];
          final selected = _imagePath == path;
          return GestureDetector(
            onTap: () {
              setState(() {
                _avatarMode = _AvatarMode.appImage;
                _imagePath = path;
                _iconKey = null;
              });
            },
            child: Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: selected
                      ? theme.colorScheme.primary
                      : Colors.transparent,
                  width: selected ? 3 : 0,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(9.r),
                child: SizedBox.expand(
                  child: buildGroupImage(path, fit: BoxFit.cover),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ────────── Upload content ──────────
  Widget _buildUploadContent(ThemeData theme, AppLocalizations loc) {
    if (_imagePath != null && _imagePath!.isNotEmpty) {
      return SizedBox(
        height: 150.h,
        child: Stack(
          children: [
            // Background image
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12.r),
                child: Image.file(
                  File(_imagePath!),
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: theme.colorScheme.surfaceContainerHighest,
                    child: Center(
                      child: Icon(
                        Icons.broken_image_outlined,
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.5,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Close button
            Positioned(
              top: 6,
              right: 6,
              child: GestureDetector(
                onTap: () => setState(() => _imagePath = null),
                child: Container(
                  padding: EdgeInsets.all(4.r),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface.withValues(alpha: 0.9),
                    shape: BoxShape.circle,
                    border: Border.all(color: theme.colorScheme.outline),
                  ),
                  child: Icon(
                    Icons.close,
                    size: 14.sp,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
            ),

            // Upload button
            Positioned(
              bottom: 6,
              left: 6,
              right: 6,
              child: SizedBox(
                height: 36.h,
                child: OutlinedButton.icon(
                  onPressed: _pickUploadImage,
                  icon: Icon(LucideIcons.upload, size: 14.sp),
                  label: Text(
                    loc.chooseImage,
                    style: TextStyle(fontSize: 11.sp),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: theme.colorScheme.onSurface,
                    side: BorderSide(color: theme.colorScheme.outline),
                    backgroundColor: theme.colorScheme.surface.withValues(
                      alpha: 0.9,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    // ────────── Upload button ──────────
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 100.h,
            child: OutlinedButton.icon(
              onPressed: _pickUploadImage,
              icon: Icon(LucideIcons.upload, size: 16.sp),
              label: Text(loc.chooseImage, style: TextStyle(fontSize: 12.sp)),
              style: OutlinedButton.styleFrom(
                foregroundColor: theme.colorScheme.onSurface,
                side: BorderSide(color: theme.colorScheme.outline),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ────────── Avatar section ──────────
  Widget _buildAvatarSection(ThemeData theme, AppLocalizations loc) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(loc.avatar, style: TextStyle(fontSize: AppSize.xs.sp)),
        SizedBox(height: 8),

        // Mode selector
        Row(
          children: [
            _modeButton(
              theme,
              _AvatarMode.icon,
              loc.icon,
              Icons.emoji_emotions_outlined,
            ),
            SizedBox(width: 8.w),
            _modeButton(
              theme,
              _AvatarMode.appImage,
              loc.appImage,
              LucideIcons.images,
            ),
            SizedBox(width: 8.w),
            _modeButton(
              theme,
              _AvatarMode.upload,
              loc.uploadImage,
              LucideIcons.upload,
            ),
          ],
        ),
        SizedBox(height: 12),

        // Mode content
        switch (_avatarMode) {
          _AvatarMode.icon => _buildIconContent(theme, loc),
          _AvatarMode.appImage => _buildAppImageContent(theme),
          _AvatarMode.upload => _buildUploadContent(theme, loc),
        },
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = context.watch<LocalizationProvider>().loc;
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    final locProvider = Provider.of<LocalizationProvider>(context);

    return Container(
      width: 400,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 24,
          bottom: 24 + keyboardHeight,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ────────── Header ──────────
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                InkWell(
                  onTap: () => Navigator.of(context).pop(),
                  child: Icon(Icons.close, color: theme.colorScheme.onSurface),
                ),
              ],
            ),

            // ────────── Title ──────────
            Text(
              widget.isNew ? '${loc.add} ${loc.group}' : loc.editGroup,
              style: TextStyle(
                fontSize: AppSize.l,
                color: theme.colorScheme.onSurface,
              ),
            ),
            SizedBox(height: 8),

            // ────────── Category Name ──────────
            Container(
              width: double.infinity,
              height: 50.h,
              padding: EdgeInsets.symmetric(horizontal: 8.w),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(7.r),
                border: Border.all(color: theme.colorScheme.outline),
              ),
              child: TextFormField(
                controller: _nameController,
                style: TextStyle(fontSize: 12.sp, height: 2.5),
                keyboardType: TextInputType.text,
                decoration: InputDecoration(
                  labelText: loc.addCategory,
                  floatingLabelBehavior: FloatingLabelBehavior.never,
                  labelStyle: TextStyle(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                    fontSize: 12.sp,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            SizedBox(height: 16),

            // ────────── Avatar Selection ──────────
            _buildAvatarSection(theme, loc),
            SizedBox(height: 16),

            // ────────── Savings Goal Switch ──────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  loc.enableSavingsGoal,
                  style: TextStyle(fontSize: AppSize.xs.sp),
                ),
                Transform.scale(
                  scale: 0.8,
                  child: Switch(
                    padding: EdgeInsets.zero,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    value: _savingsGoalEnabled,
                    onChanged: (value) {
                      setState(() {
                        _savingsGoalEnabled = value;
                      });
                    },
                    activeThumbColor: theme.colorScheme.primary,
                    inactiveTrackColor: theme.colorScheme.surface,
                    trackOutlineColor: WidgetStateProperty.all(
                      theme.colorScheme.primary,
                    ),
                    thumbColor: WidgetStateProperty.all(
                      theme.colorScheme.primary,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 8),

            // ────────── Savings Goal Amount ──────────
            if (_savingsGoalEnabled) ...[
              Text(
                loc.savingsGoalAmount,
                style: TextStyle(
                  fontSize: AppSize.xs.sp,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              SizedBox(height: 8),

              Container(
                width: double.infinity,
                height: 50.h,
                padding: EdgeInsets.symmetric(horizontal: 8.w),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(7.r),
                  border: Border.all(color: theme.colorScheme.outline),
                ),
                child: TextField(
                  controller: _amountController,
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: '0.00',
                    prefixIcon: SizedBox(
                      width: 24.w,
                      child: Center(
                        child: Text(
                          locProvider.currencySymbol,
                          style: TextStyle(
                            fontSize: 16.sp,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                      ),
                    ),
                    floatingLabelBehavior: FloatingLabelBehavior.never,
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide.none,
                    ),
                  ),
                  style: TextStyle(fontSize: 12.sp, height: 1.2),
                ),
              ),
              SizedBox(height: 16),
            ],

            // ────────── Save Button ──────────
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _saveSettings,
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: theme.colorScheme.onPrimary,
                  padding: EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(loc.save, style: TextStyle(fontSize: 14.sp)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
