import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import 'package:tangrao/core/localization/localization_provider.dart';

class MoneyPosition extends StatelessWidget {
  final double bankAmount;
  final double cashAmount;

  const MoneyPosition({
    super.key,
    required this.bankAmount,
    required this.cashAmount,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final locProvider = Provider.of<LocalizationProvider>(context);
    final loc = locProvider.loc;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(12),
          bottomRight: Radius.circular(12),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildBalanceCard(
              context,
              icon: LucideIcons.landmark,
              label: loc.bank,
              amount: bankAmount,
              locProvider: locProvider,
              textTheme: textTheme,
              theme: theme,
            ),
          ),
          SizedBox(width: 12.w),

          Expanded(
            child: _buildBalanceCard(
              context,
              icon: LucideIcons.wallet,
              label: loc.cash,
              amount: cashAmount,
              locProvider: locProvider,
              textTheme: textTheme,
              theme: theme,
            ),
          ),
        ],
      ),
    );
  }

  // ────────── Balance Card ──────────
  Widget _buildBalanceCard(
    BuildContext context, {
    required IconData icon,
    required String label,
    required double amount,
    required LocalizationProvider locProvider,
    required TextTheme textTheme,
    required ThemeData theme,
  }) {
    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 14.sp,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
              SizedBox(width: 6.w),

              Text(
                label,
                style: textTheme.bodySmall?.copyWith(
                  fontSize: 12.sp,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
          SizedBox(height: 6.h),

          Text(
            locProvider.formatAmount(amount),
            style: textTheme.bodySmall?.copyWith(
              fontSize: 15.sp,
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
