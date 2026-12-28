import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:tangrao/core/localization/localization_provider.dart';

import 'package:tangrao/core/theme/app_theme.dart';

class DashboardSummary extends StatefulWidget {
  final double totalBalance;
  final double? validTodayAmount;
  final double? validTodayLimit;
  final double? monthlyChangePercent;
  final bool isExpanded;
  final VoidCallback? onExpandTap;

  const DashboardSummary({
    super.key,
    required this.totalBalance,
    this.validTodayAmount,
    this.validTodayLimit,
    this.monthlyChangePercent,
    this.isExpanded = false,
    this.onExpandTap,
  });

  @override
  State<DashboardSummary> createState() => _DashboardSummaryState();
}

class _DashboardSummaryState extends State<DashboardSummary> {
  bool isBalanceVisible = true;

  @override
  Widget build(BuildContext context) {
    final locProvider = Provider.of<LocalizationProvider>(context);
    final loc = locProvider.loc;
    final validToday = widget.validTodayAmount ?? widget.totalBalance;
    final validTodayLimit = widget.validTodayLimit;
    final validTodayText = isBalanceVisible
        ? validTodayLimit != null
              ? '${locProvider.formatAmount(validToday)} / ${locProvider.formatAmount(validTodayLimit)}'
              : loc.noLimit
        : '******';
    final change = widget.monthlyChangePercent;
    final changeText = !isBalanceVisible
        ? '***'
        : change == null
        ? '–'
        : '${change >= 0 ? '+' : ''}${change.toStringAsFixed(1)}%';

    return InkWell(
      onTap: widget.onExpandTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.r, vertical: 12.h),
        width: double.infinity,
        decoration: BoxDecoration(
          color: ThemeColors.mainColor,
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Column(
          children: [
            // ────────── Total Balance ──────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ────────── Total Balance Label ──────────
                      Row(
                        children: [
                          Icon(
                            LucideIcons.badgeDollarSign,
                            color: ThemeColors.subtitle,
                            size: 16.sp,
                          ),
                          SizedBox(width: 4.w),

                          Text(
                            loc.totalBalance,
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: ThemeColors.subtitle,
                            ),
                          ),
                          SizedBox(width: 12.w),

                          // Toggle Visibility Button
                          IconButton(
                            onPressed: () {
                              setState(() {
                                isBalanceVisible = !isBalanceVisible;
                              });
                            },
                            style: IconButton.styleFrom(
                              padding: EdgeInsets.zero,
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            icon: Icon(
                              isBalanceVisible
                                  ? LucideIcons.eye
                                  : LucideIcons.eyeOff,
                              color: ThemeColors.subtitle,
                              size: 18.sp,
                            ),
                          ),
                          const Spacer(),

                          // Expand Button
                          IconButton(
                            onPressed: widget.onExpandTap,
                            style: IconButton.styleFrom(
                              padding: EdgeInsets.zero,
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            icon: Icon(
                              widget.isExpanded
                                  ? LucideIcons.chevronUp
                                  : LucideIcons.chevronDown,
                              color: ThemeColors.subtitle,
                              size: 18.sp,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8.h),

                      // ────────── Valid Today Display ──────────
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 2.h,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(50.r),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${loc.validToday} : $validTodayText',
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 8.h),

                      // ────────── Main Balance Display ──────────
                      Row(
                        children: [
                          Text(
                            isBalanceVisible
                                ? locProvider.formatAmount(widget.totalBalance)
                                : '******',
                            style: TextStyle(
                              fontSize: 24.sp,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(width: 12.w),

                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 16.w,
                              vertical: 2.h,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(50.r),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  isBalanceVisible
                                      ? (change != null && change < 0
                                            ? LucideIcons.trendingDown
                                            : LucideIcons.trendingUp)
                                      : null,
                                  color: Colors.white,
                                  size: 12.sp,
                                ),
                                SizedBox(width: 8.w),

                                Text(
                                  changeText,
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
