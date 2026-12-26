import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import 'package:tangrao/core/localization/localization_provider.dart';
import 'package:tangrao/data/database.dart';
import 'package:tangrao/features/transaction/transaction_scan/providers/slip_scan_provider.dart';

class Notifications extends StatelessWidget {
  const Notifications({super.key});

  static String _formatTime(SlipScan scan) {
    final raw = scan.updatedAt ?? scan.createdAt ?? scan.dateTime;
    if (raw == null || raw.isEmpty) return '';
    final parsed = DateTime.tryParse(raw);
    if (parsed == null) return '';
    return DateFormat('dd/MM HH:mm').format(parsed.toLocal());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locProvider = context.watch<LocalizationProvider>();
    final loc = locProvider.loc;
    final scans = context.watch<SlipScanProvider>().actionableScans;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 62.h,
        actionsPadding: EdgeInsets.symmetric(horizontal: 20.w),

        // ────────── Back button ──────────
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            LucideIcons.chevronLeft,
            color: theme.colorScheme.onSurface,
            size: 28.sp,
          ),
        ),

        // ────────── Title ──────────
        title: Text(
          loc.notifications,
          style: TextStyle(color: theme.colorScheme.onSurface, fontSize: 14.sp),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 100.h),
        child: scans.isEmpty
            ? Center(
                child: Text(
                  loc.noNotifications,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                  ),
                ),
              )
            : ListView.builder(
                itemCount: scans.length,
                itemBuilder: (context, index) {
                  final scan = scans[index];
                  final failed = scan.status == 'failed';
                  final parts = <String>[
                    if (scan.amount != null)
                      locProvider.formatAmount(scan.amount!.toDouble()),
                    if (scan.direction == 'income')
                      loc.income
                    else if (scan.direction == 'expense')
                      loc.expense,
                    if (failed) loc.statusFailed else loc.statusReview,
                  ];

                  return NotificationItem(
                    title: scan.bank ?? loc.reviewSlip,
                    description: parts.join(' • '),
                    time: _formatTime(scan),
                    type: failed ? 'info' : 'scan',
                  );
                },
              ),
      ),
    );
  }
}

class NotificationItem extends StatelessWidget {
  final String title;
  final String description;
  final String time;
  final String type;

  const NotificationItem({
    required this.title,
    required this.description,
    required this.time,
    required this.type,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.all(16.w),
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.1),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            decoration: BoxDecoration(
              color: type == 'scan'
                  ? Colors.green.withValues(alpha: 0.1)
                  : type == 'note'
                  ? Colors.yellow.withValues(alpha: 0.1)
                  : theme.colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(50.r),
            ),
            padding: EdgeInsets.all(8.w),
            child: Icon(
              type == 'scan'
                  ? LucideIcons.scanLine
                  : type == 'note'
                  ? LucideIcons.bookmark
                  : LucideIcons.info,
              color: type == 'scan'
                  ? Colors.green
                  : type == 'note'
                  ? Colors.yellow
                  : theme.colorScheme.primary,
              size: 18.sp,
            ),
          ),
          SizedBox(width: 18.w),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: theme.colorScheme.onSurface,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 4.h),

                Text(
                  description,
                  style: TextStyle(
                    color: theme.colorScheme.outline,
                    fontSize: 12.sp,
                  ),
                ),
              ],
            ),
          ),

          Text(
            time,
            style: TextStyle(color: theme.colorScheme.outline, fontSize: 12.sp),
          ),
        ],
      ),
    );
  }
}
