import 'package:tangrao/Widgets/lieChart.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tangrao/core/theme/app_theme.dart';
import 'package:tangrao/data/database.dart';
import 'package:tangrao/data/db_helper.dart';
import 'package:tangrao/utils/calculations.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:tangrao/core/localization/localization_provider.dart';

class PopupGroup extends StatefulWidget {
  final String groupName;
  final String groupId;
  final Color groupColor;
  final List<MyData> transactions;
  final IconData icon;
  final double percentage;
  final double? savingsGoalAmount;
  final bool savingsGoalEnabled;
  final double? groupAmount;

  const PopupGroup({
    super.key,
    required this.groupName,
    required this.groupId,
    required this.groupColor,
    required this.transactions,
    required this.icon,
    required this.percentage,
    required this.savingsGoalAmount,
    required this.savingsGoalEnabled,
    required this.groupAmount,
  });

  @override
  State<PopupGroup> createState() => _PopupGroupState();
}

class _PopupGroupState extends State<PopupGroup> {
  List<MyData> _transactions = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final data = await DatabaseHelper.instance.getAllData();
    if (mounted) {
      setState(() {
        _transactions = data;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locProvider = Provider.of<LocalizationProvider>(context);
    final loc = locProvider.loc;

    // Calculate monthly spots for this group
    final calc = FinancialCalculations(_transactions);
    final groupSpots = calc.generateMonthlySpotsForGroup(widget.groupId);

    // Calculate income/expense for current month
    double totalIncome = calc.monthlyGroupIncome(widget.groupId);
    double totalExpense = calc.monthlyGroupExpense(widget.groupId);
    final net = totalIncome - totalExpense;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // ────────── Close button ──────────
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              InkWell(
                onTap: () {
                  Navigator.of(context).pop();
                },
                child: Icon(Icons.close, size: 24.sp),
              ),
            ],
          ),

          // ────────── Header ──────────
          Row(
            children: [
              Row(
                children: [
                  Container(
                    width: 50.w,
                    height: 50.h,
                    decoration: BoxDecoration(
                      border: Border.all(color: widget.groupColor),
                      borderRadius: BorderRadius.circular(10.r),
                      color: widget.groupColor.withValues(alpha: 0.2),
                    ),
                    child: Icon(
                      widget.icon,
                      color: widget.groupColor,
                      size: 24.sp,
                    ),
                  ),
                  SizedBox(width: 8.w),

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.groupName,
                        style: TextStyle(
                          color: theme.colorScheme.outline,
                          fontSize: AppSize.s.sp,
                        ),
                      ),
                      Text(
                        locProvider.formatAmount(net),
                        style: TextStyle(fontSize: AppSize.l.sp),
                      ),
                      SizedBox(height: 8.h),
                    ],
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 8.h),

          // ────────── Percentage Section ──────────
          Row(
            children: [
              Text(
                loc.thisIs,
                style: TextStyle(
                  fontSize: AppSize.xs.sp,
                  color: theme.colorScheme.outline,
                ),
              ),

              Text(
                '${widget.percentage.toStringAsFixed(1)}%',
                style: TextStyle(
                  fontSize: AppSize.s.sp,
                  color: theme.colorScheme.outline,
                ),
              ),

              Text(
                loc.outOfTotal,
                style: TextStyle(
                  fontSize: AppSize.xs.sp,
                  color: theme.colorScheme.outline,
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),

          // ────────── Savings Goal Section ──────────
          if (widget.savingsGoalEnabled && widget.savingsGoalAmount! > 0) ...[
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(loc.target, style: TextStyle(fontSize: AppSize.xs.sp)),
                    const Spacer(),
                    Text(
                      locProvider.formatAmount(widget.savingsGoalAmount!),
                      style: TextStyle(fontSize: AppSize.xs.sp),
                    ),
                  ],
                ),
                SizedBox(height: 5.h),

                ClipRRect(
                  borderRadius: BorderRadius.circular(4.r),
                  child: LinearProgressIndicator(
                    value: (widget.groupAmount! / widget.savingsGoalAmount!)
                        .clamp(0.0, 1.0),
                    backgroundColor: AppColors.grey.withValues(alpha: 0.2),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      widget.groupColor,
                    ),
                    minHeight: 4.h,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),
          ],

          // ────────── Income / Expense summary ──────────
          Row(
            children: [
              Text(
                '${loc.monthlyData}: ',
                style: TextStyle(
                  fontSize: AppSize.xs.sp,
                  color: theme.colorScheme.outline,
                ),
              ),
              Text(
                '${DateFormat('MMMM').format(DateTime.now())} / ${DateTime.now().year}',
                style: TextStyle(fontSize: AppSize.xs.sp),
              ),
            ],
          ),
          SizedBox(height: 8.h),

          // ────────── Income / Expense breakdown ──────────
          Row(
            children: [
              SizedBox(
                width: 10.w,
                height: 10.h,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.green,
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                ),
              ),
              SizedBox(width: 6.w),

              // ────────── Income breakdown ──────────
              Row(
                children: [
                  Text(
                    '${loc.income}: ',
                    style: TextStyle(
                      fontSize: AppSize.xs.sp,
                      color: theme.colorScheme.outline,
                    ),
                  ),
                  Text(
                    locProvider.formatAmount(totalIncome),
                    style: TextStyle(fontSize: AppSize.xs.sp),
                  ),
                ],
              ),
            ],
          ),

          // ────────── Expense breakdown ──────────
          Row(
            children: [
              SizedBox(
                width: 10.w,
                height: 10.h,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                ),
              ),
              SizedBox(width: 6.w),

              // ────────── Expense breakdown ──────────
              Text(
                '${loc.expense}: ',
                style: TextStyle(
                  fontSize: AppSize.xs.sp,
                  color: theme.colorScheme.outline,
                ),
              ),

              Text(
                locProvider.formatAmount(totalExpense),
                style: TextStyle(fontSize: AppSize.xs.sp),
              ),
            ],
          ),
          SizedBox(height: 8.h),

          // ────────── Line Chart ──────────
          SizedBox(
            height: 60.h,
            width: double.infinity,
            child: LineChart(
              LineChartData(
                lineBarsData: createSegmentsWithArea(groupSpots),
                minY: -3000,
                maxY: 3000,
                gridData: FlGridData(show: false),
                titlesData: FlTitlesData(show: false),
                borderData: FlBorderData(show: false),
                minX: 1,
                maxX: 31,
                lineTouchData: LineTouchData(enabled: false),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
