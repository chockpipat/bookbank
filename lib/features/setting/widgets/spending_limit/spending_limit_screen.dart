import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import 'package:tangrao/core/localization/localization_provider.dart';
import 'package:tangrao/features/setting/widgets/editGroup/group_avatar.dart';
import 'package:tangrao/features/setting/widgets/editGroup/providers/group_settings_provider.dart';
import 'package:tangrao/features/setting/widgets/spending_limit/providers/spending_limit_provider.dart';

class SpendingLimitScreen extends StatelessWidget {
  const SpendingLimitScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = context.watch<LocalizationProvider>().loc;
    final spendingLimit = context.watch<SpendingLimitProvider>();

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        backgroundColor: theme.colorScheme.surface,
        elevation: 0,
        leading: IconButton(
          icon: Icon(LucideIcons.arrowLeft, color: theme.colorScheme.onSurface),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          loc.setSpendingLimits,
          style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.onSurface,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 24.h),
        children: [
          // ────────── Enable switch ──────────
          Material(
            color: theme.colorScheme.surfaceContainer,
            borderRadius: BorderRadius.circular(14.r),
            child: SwitchListTile(
              value: spendingLimit.enabled,
              onChanged: (value) =>
                  context.read<SpendingLimitProvider>().setEnabled(value),
              secondary: Icon(
                LucideIcons.currency,
                color: theme.colorScheme.primary,
                size: 20.sp,
              ),
              title: Text(
                loc.enableSpendingLimit,
                style: TextStyle(
                  fontSize: 14.sp,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              subtitle: Text(
                loc.spendingLimitSubtitle,
                style: TextStyle(
                  fontSize: 12.sp,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
              activeThumbColor: theme.colorScheme.primary,
            ),
          ),
          SizedBox(height: 20.h),

          // ────────── Category selection ──────────
          Text(
            loc.selectSpendingCategory,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface,
            ),
          ),
          SizedBox(height: 8.h),

          Consumer<GroupSettingsProvider>(
            builder: (context, groupProvider, child) {
              final groups = groupProvider.groupSettings;
              final validIds = <String>{
                SpendingLimitProvider.cashBoxCategoryId,
                ...groups.map((group) => group.groupId),
              };
              final selectedId = validIds.contains(spendingLimit.categoryId)
                  ? spendingLimit.categoryId
                  : SpendingLimitProvider.cashBoxCategoryId;

              return Column(
                children: [
                  _CategoryTile(
                    title: loc.cashBox,
                    iconKey: 'lucide:wallet',
                    isSelected:
                        selectedId == SpendingLimitProvider.cashBoxCategoryId,
                    onTap: () => context
                        .read<SpendingLimitProvider>()
                        .setCategory(SpendingLimitProvider.cashBoxCategoryId),
                  ),
                  ...groups.map(
                    (group) => _CategoryTile(
                      title: group.groupName,
                      iconKey: group.iconKey,
                      imagePath: group.imagePath,
                      isSelected: selectedId == group.groupId,
                      onTap: () => context
                          .read<SpendingLimitProvider>()
                          .setCategory(group.groupId),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  final String title;
  final String? iconKey;
  final String? imagePath;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryTile({
    required this.title,
    this.iconKey,
    this.imagePath,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Material(
        color: theme.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(14.r),
        child: InkWell(
          borderRadius: BorderRadius.circular(14.r),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: Row(
              children: [
                GroupAvatar(
                  iconKey: iconKey,
                  imagePath: imagePath,
                  size: 40.sp,
                  borderRadius: 10.r,
                  iconColor: theme.colorScheme.primary,
                ),
                SizedBox(width: 14.w),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.w500,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
                if (isSelected)
                  Icon(
                    LucideIcons.check,
                    color: theme.colorScheme.primary,
                    size: 20.sp,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
