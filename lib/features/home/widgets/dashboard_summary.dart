import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:tangrao/core/localization/localization_provider.dart';

import 'package:tangrao/core/theme/app_theme.dart';

class DashboardSummary extends StatefulWidget {
  final double totalBalance;

  const DashboardSummary({super.key, required this.totalBalance});

  @override
  State<DashboardSummary> createState() => _DashboardSummaryState();
}

class _DashboardSummaryState extends State<DashboardSummary> {
  bool isBalanceVisible = true;

  @override
  Widget build(BuildContext context) {
    final locProvider = Provider.of<LocalizationProvider>(context);
    final loc = locProvider.loc;

    return Container(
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
                          onPressed: () {},
                          style: IconButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          icon: Icon(
                            LucideIcons.chevronDown,
                            color: ThemeColors.subtitle,
                            size: 18.sp,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 4.h),

                    // ────────── Balance Display Container ──────────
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
                            isBalanceVisible
                                ? 'Valid today : ${locProvider.formatAmount(widget.totalBalance)}'
                                : 'Valid today : ******',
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
                                    ? LucideIcons.trendingUp
                                    : null,
                                color: Colors.white,
                                size: 12.sp,
                              ),
                              SizedBox(width: 8.w),

                              Text(
                                isBalanceVisible ? '12.1%' : '***',
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),

                        TextButton.icon(
                          onPressed: () {},
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.white,
                          ),
                          icon: Icon(LucideIcons.chevronDown),
                          label: Text('USD', style: TextStyle(fontSize: 12.sp)),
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
    );
  }
}
