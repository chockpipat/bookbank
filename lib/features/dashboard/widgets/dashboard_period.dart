// ────────── Packages ──────────
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

// ────────── Widgets ──────────
import 'package:tangrao/Widgets/dashboard_range_picker.dart';

// ────────── Data ──────────
import 'package:tangrao/data/database.dart';

// ────────── Localization ──────────
import 'package:tangrao/core/localization/localization_provider.dart';

// ────────── Period state mixin ──────────
// Shared day/month/year period logic used by dashboard charts.
mixin DashboardPeriodMixin<T extends StatefulWidget> on State<T> {
  DashboardPickMode mode = DashboardPickMode.day;
  late DateTime periodStart;
  late DateTime periodEnd;

  @override
  void initState() {
    super.initState();
    selectCurrentPeriod();
  }

  // ────────── Period helpers ──────────

  void selectCurrentPeriod() {
    final now = DateTime.now();
    switch (mode) {
      case DashboardPickMode.day:
        periodStart = DateTime(now.year, now.month, now.day);
        periodEnd = periodStart;
      case DashboardPickMode.month:
        periodStart = DateTime(now.year, now.month);
        periodEnd = DateTime(now.year, now.month + 1, 0);
      case DashboardPickMode.year:
        periodStart = DateTime(now.year);
        periodEnd = DateTime(now.year, 12, 31);
    }
  }

  void onModeChanged(DashboardPickMode newMode) {
    setState(() {
      mode = newMode;
      selectCurrentPeriod();
    });
  }

  Future<void> openPicker() async {
    final result = await showDashboardRangePicker(
      context,
      mode: mode,
      initialStart: periodStart,
      initialEnd: periodEnd == periodStart ? null : periodEnd,
    );
    if (result == null || !mounted) return;

    setState(() {
      switch (mode) {
        case DashboardPickMode.day:
          periodStart = DateTime(
            result.start.year,
            result.start.month,
            result.start.day,
          );
          periodEnd = DateTime(
            result.end.year,
            result.end.month,
            result.end.day,
          );
        case DashboardPickMode.month:
          periodStart = DateTime(result.start.year, result.start.month);
          periodEnd = DateTime(result.end.year, result.end.month + 1, 0);
        case DashboardPickMode.year:
          periodStart = DateTime(result.start.year);
          periodEnd = DateTime(result.start.year, 12, 31);
      }
    });
  }

  // ────────── Data helpers ──────────

  DateTime? parseDate(MyData t) {
    final raw = t.date;
    if (raw == null || raw.isEmpty) return null;
    final d = DateTime.tryParse(raw);
    if (d == null) return null;
    return DateTime(d.year, d.month, d.day);
  }

  bool inRange(MyData t) {
    final d = parseDate(t);
    if (d == null) return false;
    return !d.isBefore(periodStart) && !d.isAfter(periodEnd);
  }

  double sumByType(List<MyData> txs, String type, [DateTime? day]) {
    var sum = 0.0;
    for (final t in txs) {
      if (t.moneyType != type) continue;
      if (day != null) {
        final d = parseDate(t);
        if (d == null ||
            d.year != day.year ||
            d.month != day.month ||
            d.day != day.day) {
          continue;
        }
      }
      sum += t.amount.toDouble();
    }
    return sum;
  }

  double sumByTypeInMonth(List<MyData> txs, String type, int year, int month) {
    var sum = 0.0;
    for (final t in txs) {
      if (t.moneyType != type) continue;
      final d = parseDate(t);
      if (d == null || d.year != year || d.month != month) continue;
      sum += t.amount.toDouble();
    }
    return sum;
  }

  List<DateTime> get daysInRange {
    final days = <DateTime>[];
    var d = periodStart;
    while (!d.isAfter(periodEnd)) {
      days.add(d);
      d = d.add(const Duration(days: 1));
    }
    return days;
  }

  // ────────── Date range label ──────────

  String monthAbbr(int month) {
    final loc = context.read<LocalizationProvider>().loc;
    return [
      loc.monthJan,
      loc.monthFeb,
      loc.monthMar,
      loc.monthApr,
      loc.monthMay,
      loc.monthJun,
      loc.monthJul,
      loc.monthAug,
      loc.monthSep,
      loc.monthOct,
      loc.monthNov,
      loc.monthDec,
    ][month - 1];
  }

  int displayYear(int year) {
    final isThai = context.read<LocalizationProvider>().language.code == 'th';
    return isThai ? year + 543 : year;
  }

  String get rangeLabel {
    final s = periodStart;
    final e = periodEnd;

    switch (mode) {
      case DashboardPickMode.year:
        return '${displayYear(s.year)}';
      case DashboardPickMode.month:
        if (s.year == e.year && s.month == e.month) {
          return '${monthAbbr(s.month)} ${displayYear(s.year)}';
        }
        if (s.year == e.year) {
          return '${monthAbbr(s.month)} - ${monthAbbr(e.month)} ${displayYear(s.year)}';
        }
        return '${monthAbbr(s.month)} ${displayYear(s.year)} - ${monthAbbr(e.month)} ${displayYear(e.year)}';
      case DashboardPickMode.day:
        if (s == e ||
            (s.year == e.year && s.month == e.month && s.day == e.day)) {
          return '${s.day} ${monthAbbr(s.month)} ${displayYear(s.year)}';
        }
        if (s.year == e.year && s.month == e.month) {
          return '${s.day} - ${e.day} ${monthAbbr(s.month)} ${displayYear(s.year)}';
        }
        return '${s.day} ${monthAbbr(s.month)} - ${e.day} ${monthAbbr(e.month)} ${displayYear(e.year)}';
    }
  }
}

// ────────── Day/month/year mode buttons ──────────
class DashboardModeButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String? label;
  final bool isSelected;

  const DashboardModeButton({
    super.key,
    required this.onPressed,
    this.label,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 1.w),
      child: IconButton(
        onPressed: onPressed,
        style: IconButton.styleFrom(
          backgroundColor: isSelected
              ? theme.colorScheme.primary
              : theme.colorScheme.surfaceContainer,
          foregroundColor: isSelected
              ? theme.colorScheme.surface
              : theme.colorScheme.onSurface,
          padding: EdgeInsets.symmetric(horizontal: 12.w),
        ),
        icon: label == null
            ? Icon(LucideIcons.calendar, size: 18.w)
            : Text(
                label ?? '',
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.bold,
                  color: isSelected
                      ? theme.colorScheme.onPrimary
                      : theme.colorScheme.onSurfaceVariant,
                ),
              ),
      ),
    );
  }
}

// ────────── Day/month/year mode buttons ──────────
class DashboardModeButtons extends StatelessWidget {
  final DashboardPickMode mode;
  final ValueChanged<DashboardPickMode> onModeChanged;

  const DashboardModeButtons({
    super.key,
    required this.mode,
    required this.onModeChanged,
  });

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LocalizationProvider>().loc;

    return Row(
      children: [
        DashboardModeButton(
          label: loc.chartDay,
          isSelected: mode == DashboardPickMode.day,
          onPressed: () => onModeChanged(DashboardPickMode.day),
        ),
        DashboardModeButton(
          label: loc.chartMonth,
          isSelected: mode == DashboardPickMode.month,
          onPressed: () => onModeChanged(DashboardPickMode.month),
        ),
        DashboardModeButton(
          label: loc.chartYear,
          isSelected: mode == DashboardPickMode.year,
          onPressed: () => onModeChanged(DashboardPickMode.year),
        ),
      ],
    );
  }
}

// ────────── Date range label button ──────────
class DashboardRangeButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const DashboardRangeButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return FilledButton.icon(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: theme.colorScheme.surface,
        foregroundColor: theme.colorScheme.onSurface,
      ),
      icon: Icon(LucideIcons.calendarDays, size: 18.sp),
      label: Text(
        label,
        style: theme.textTheme.bodySmall?.copyWith(fontSize: 12.sp),
      ),
    );
  }
}
