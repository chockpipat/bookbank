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

    final chartHeight = slices.isEmpty
        ? 180.0
        : (slices.length * 40).clamp(200.0, 460.0);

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
          : CustomPaint(
              painter: _ExpensePiePainter(
                slices: slices,
                nameStyle: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onSurface,
                ),
                subStyle: TextStyle(
                  fontSize: 10.sp,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
                ),
              ),
            ),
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
      ],
    );
  }
}

// ────────── Donut chart painter with leader lines ──────────
class _ExpensePiePainter extends CustomPainter {
  _ExpensePiePainter({
    required this.slices,
    required this.nameStyle,
    required this.subStyle,
  });

  final List<_PieSlice> slices;
  final TextStyle nameStyle;
  final TextStyle subStyle;

  @override
  void paint(Canvas canvas, Size size) {
    if (slices.isEmpty) return;

    final total = slices.fold<double>(0, (sum, s) => sum + s.value);
    if (total <= 0) return;

    const textDirection = TextDirection.ltr;

    // ────────── Measure labels ──────────
    final namePainters = <TextPainter>[];
    final subPainters = <TextPainter>[];
    var maxTextWidth = 0.0;
    var maxBlockHeight = 0.0;

    for (final s in slices) {
      final nameTp = TextPainter(
        text: TextSpan(text: s.name, style: nameStyle),
        textDirection: textDirection,
        maxLines: 1,
        ellipsis: '…',
      )..layout(maxWidth: size.width * 0.4);

      final subTp = TextPainter(
        text: TextSpan(
          text: '${s.amountText}  •  ${s.percentText}',
          style: subStyle,
        ),
        textDirection: textDirection,
        maxLines: 1,
      )..layout();

      namePainters.add(nameTp);
      subPainters.add(subTp);

      final blockH = nameTp.height + subTp.height + 2;
      if (blockH > maxBlockHeight) maxBlockHeight = blockH;
      final w = math.max(nameTp.width, subTp.width);
      if (w > maxTextWidth) maxTextWidth = w;
    }

    // ────────── Layout ──────────
    final sidePad = maxTextWidth + 44; // room for leader line + gap
    final verticalPad = 10.0;
    final availW = size.width - sidePad * 2;
    final availH = size.height - verticalPad * 2;
    final outerRadius = math.min(availW, availH) / 2;
    final innerRadius = outerRadius * 0.70; // donut hole
    final ringWidth = outerRadius - innerRadius;
    final midRadius = (outerRadius + innerRadius) / 2;
    final center = Offset(size.width / 2, size.height / 2);
    final rect = Rect.fromCircle(center: center, radius: midRadius);

    // ────────── Draw donut slices ──────────
    final slicePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = ringWidth
      ..strokeCap = StrokeCap.round;
    final leaderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    var startAngle = -math.pi / 2;
    final labelGap = 6.0;
    final entries = <_LabelEntry>[];

    // Round caps extend ringWidth/2 along the tangent at each end,
    // so shrink each sweep by the angular length both caps occupy
    // (ringWidth / midRadius) plus extra visual gap for cleaner separation.
    final capGap = ringWidth / midRadius + 0.08;

    for (var i = 0; i < slices.length; i++) {
      final slice = slices[i];
      final sweep = slice.value / total * 2 * math.pi;
      final drawSweep = sweep > capGap ? sweep - capGap : sweep * 0.5;

      slicePaint.color = slice.color;
      final drawStart = sweep > capGap
          ? startAngle + capGap / 2
          : startAngle + (sweep - drawSweep) / 2;
      canvas.drawArc(rect, drawStart, drawSweep, false, slicePaint);

      final midAngle = startAngle + sweep / 2;
      final dir = Offset(math.cos(midAngle), math.sin(midAngle));
      final edge = center + dir * (outerRadius + 1);
      final stub = center + dir * (outerRadius + 12);

      // Natural label position along the slice direction
      final labelDist = outerRadius + 30;
      final naturalX = center.dx + dir.dx * labelDist;
      final naturalY = center.dy + dir.dy * labelDist;

      final isRight = dir.dx >= 0;
      final textWidth = math.max(namePainters[i].width, subPainters[i].width);
      final blockH = namePainters[i].height + subPainters[i].height + 2;

      entries.add(
        _LabelEntry(
          index: i,
          edge: edge,
          stub: stub,
          naturalX: naturalX,
          naturalY: naturalY,
          isRight: isRight,
          textWidth: textWidth,
          blockH: blockH,
        ),
      );

      startAngle += sweep;
    }

    // ────────── Resolve label collisions ──────────
    for (final e in entries) {
      final minTop = verticalPad;
      final maxTop = size.height - verticalPad - e.blockH;
      e.top = (e.naturalY - e.blockH / 2).clamp(minTop, maxTop).toDouble();
    }
    entries.sort((a, b) => a.top.compareTo(b.top));

    var prevBottom = verticalPad;
    for (final e in entries) {
      if (e.top < prevBottom) e.top = prevBottom;
      prevBottom = e.top + e.blockH + labelGap;
    }
    final overflow = prevBottom - (size.height - verticalPad);
    if (overflow > 0) {
      for (final e in entries) {
        e.top = (e.top - overflow)
            .clamp(verticalPad, double.infinity)
            .toDouble();
      }
    }

    // ────────── Draw leader lines and labels ──────────
    for (final e in entries) {
      final i = e.index;
      final slice = slices[i];
      final centerY = e.top + e.blockH / 2;

      final textLeft = e.isRight
          ? e.naturalX + 8
          : e.naturalX - 8 - e.textWidth;
      final leaderEndX = e.isRight ? textLeft - 4 : textLeft + e.textWidth + 4;

      leaderPaint.color = slice.color;
      final path = Path()
        ..moveTo(e.edge.dx, e.edge.dy)
        ..lineTo(e.stub.dx, e.stub.dy)
        ..lineTo(leaderEndX, centerY);
      canvas.drawPath(path, leaderPaint);

      // ────────── Label text ──────────
      final nameTp = namePainters[i];
      final subTp = subPainters[i];
      nameTp.paint(canvas, Offset(textLeft, e.top));
      subTp.paint(canvas, Offset(textLeft, e.top + nameTp.height + 2));
    }
  }

  @override
  bool shouldRepaint(covariant _ExpensePiePainter oldDelegate) => true;
}

// ────────── Label entry for collision resolution ──────────
class _LabelEntry {
  _LabelEntry({
    required this.index,
    required this.edge,
    required this.stub,
    required this.naturalX,
    required this.naturalY,
    required this.isRight,
    required this.textWidth,
    required this.blockH,
  });

  final int index;
  final Offset edge;
  final Offset stub;
  final double naturalX;
  final double naturalY;
  final bool isRight;
  final double textWidth;
  final double blockH;
  late double top;
}
