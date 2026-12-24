// ────────── Packages ──────────
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

// ────────── Widgets ──────────
import 'package:tangrao/Widgets/dashboard_range_picker.dart';
import 'package:tangrao/features/dashboard/widgets/dashboard_period.dart';

// ────────── Data ──────────
import 'package:tangrao/data/database.dart';

// ────────── Localization ──────────
import 'package:tangrao/core/localization/localization_provider.dart';

// ────────── Pie slice data ──────────
class _PieSlice {
  _PieSlice({
    required this.value,
    required this.color,
    required this.name,
    required this.amountText,
    required this.percentText,
  });

  final double value;
  final Color color;
  final String name;
  final String amountText;
  final String percentText;
}

// ────────── Expense donut chart ──────────
// Shows expenses by category (including Cash Box) as a donut chart
// with leader lines. Has its own monthly/yearly period selector.
class ExpensePieChart extends StatefulWidget {
  final List<MyData> transactions;
  final Map<String, String> categoryNames;

  const ExpensePieChart({
    super.key,
    required this.transactions,
    required this.categoryNames,
  });

  @override
  State<ExpensePieChart> createState() => _ExpensePieChartState();
}

class _ExpensePieChartState extends State<ExpensePieChart>
    with DashboardPeriodMixin<ExpensePieChart> {
  @override
  void initState() {
    super.initState();
    // Pie chart only supports monthly / yearly periods
    mode = DashboardPickMode.month;
    selectCurrentPeriod();
  }

  static const _palette = [
    Color.fromARGB(255, 0, 48, 124),
    Color.fromARGB(255, 110, 9, 0),
    Color.fromARGB(255, 114, 85, 0),
    Color.fromARGB(255, 0, 97, 26),
    Color.fromARGB(255, 170, 72, 0),
    Color.fromARGB(255, 100, 0, 110),
    Color.fromARGB(255, 0, 120, 130),
    Color.fromARGB(255, 170, 15, 70),
    Color.fromARGB(255, 80, 50, 30),
    Color.fromARGB(255, 70, 90, 100),
    Color.fromARGB(255, 120, 150, 50),
  ];

  static const _cashBoxId = 'CashBox';
  static const _cashBoxColor = Color.fromARGB(255, 206, 206, 206);

  // ────────── Build ──────────

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locProvider = context.watch<LocalizationProvider>();
    final loc = locProvider.loc;

    final rangeTx = widget.transactions.where(inRange).toList();

    // ────────── Aggregate expenses by category ──────────
    // Empty moneyGroup means Cash Box (see cash_box.dart / home_screen.dart)
    final totals = <String, double>{};
    var total = 0.0;
    for (final t in rangeTx) {
      if (t.moneyType != 'expense') continue;
      final groupId = (t.moneyGroup.isEmpty || t.moneyGroup == _cashBoxId)
          ? _cashBoxId
          : t.moneyGroup;
      totals[groupId] = (totals[groupId] ?? 0) + t.amount.toDouble();
      total += t.amount.toDouble();
    }

    final sorted = totals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final slices = total <= 0
        ? <_PieSlice>[]
        : [
            for (var i = 0; i < sorted.length; i++)
              _PieSlice(
                value: sorted[i].value,
                color: sorted[i].key == _cashBoxId
                    ? _cashBoxColor
                    : _palette[i % _palette.length],
                name: sorted[i].key == _cashBoxId
                    ? loc.cashBox
                    : (widget.categoryNames[sorted[i].key] ?? sorted[i].key),
                amountText: locProvider.formatAmount(sorted[i].value),
                percentText:
                    '${(sorted[i].value / total * 100).toStringAsFixed(1)}%',
              ),
          ];

    const chartHeight = 140.0;

    final chart = Container(
      margin: EdgeInsets.only(top: 18.h),
      height: chartHeight.h,
      width: double.infinity,
      child: slices.isEmpty
          ? Center(
              child: Text(
                loc.notEnoughData,
                style: TextStyle(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                  fontSize: 12.sp,
                ),
              ),
            )
          : CustomPaint(painter: _ExpensePiePainter(slices: slices)),
    );

    // ────────── Legend list ──────────
    final legend = slices.isEmpty
        ? const SizedBox.shrink()
        : Column(
            children: [
              SizedBox(height: 12.h),
              for (final s in slices)
                Padding(
                  padding: EdgeInsets.symmetric(
                    vertical: 4.h,
                    horizontal: 55.w,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 10.w,
                        height: 10.w,
                        decoration: BoxDecoration(
                          color: s.color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      SizedBox(width: 8.w),

                      Expanded(
                        child: Text(
                          s.name,
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: theme.colorScheme.onSurface,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      SizedBox(width: 8.w),

                      Text(
                        s.amountText,
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      SizedBox(width: 4.w),

                      SizedBox(
                        width: 44.w,
                        child: Text(
                          s.percentText,
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            fontSize: 11.sp,
                            color: theme.colorScheme.onSurface.withValues(
                              alpha: 0.55,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          );

    // ────────── Period buttons (monthly / yearly) ──────────
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            DashboardModeButton(
              label: loc.periodMonthly,
              isSelected: mode == DashboardPickMode.month,
              onPressed: () => onModeChanged(DashboardPickMode.month),
            ),
            SizedBox(width: 6.w),

            DashboardModeButton(
              label: loc.periodYearly,
              isSelected: mode == DashboardPickMode.year,
              onPressed: () => onModeChanged(DashboardPickMode.year),
            ),

            const Spacer(),
            DashboardRangeButton(label: rangeLabel, onPressed: openPicker),
          ],
        ),

        SizedBox(height: 8.h),
        chart,
        legend,
      ],
    );
  }
}

// ────────── Donut chart painter ──────────
class _ExpensePiePainter extends CustomPainter {
  _ExpensePiePainter({required this.slices});

  final List<_PieSlice> slices;

  @override
  void paint(Canvas canvas, Size size) {
    if (slices.isEmpty) return;

    final total = slices.fold<double>(0, (sum, s) => sum + s.value);
    if (total <= 0) return;

    const pad = 12.0;
    final outerRadius = math.min(size.width, size.height) / 2 - pad;
    final innerRadius = outerRadius * 0.80; // donut hole
    final ringWidth = outerRadius - innerRadius;
    final midRadius = (outerRadius + innerRadius) / 2;
    final center = Offset(size.width / 2, size.height / 2);
    final rect = Rect.fromCircle(center: center, radius: midRadius);

    final slicePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = ringWidth
      ..strokeCap = StrokeCap.round;

    var startAngle = -math.pi / 2;

    // Round caps extend ringWidth/2 along the tangent at each end,
    // so shrink each sweep by the angular length both caps occupy
    // (ringWidth / midRadius) plus extra visual gap for cleaner separation.
    final capGap = ringWidth / midRadius + 0.08;

    for (final slice in slices) {
      final sweep = slice.value / total * 2 * math.pi;
      final drawSweep = sweep > capGap ? sweep - capGap : sweep * 0.5;

      slicePaint.color = slice.color;
      final drawStart = sweep > capGap
          ? startAngle + capGap / 2
          : startAngle + (sweep - drawSweep) / 2;
      canvas.drawArc(rect, drawStart, drawSweep, false, slicePaint);

      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _ExpensePiePainter oldDelegate) => true;
}
