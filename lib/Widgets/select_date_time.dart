// ────────── Package Imports ──────────
import 'package:flutter/material.dart';
import 'package:cupertino_calendar_picker/cupertino_calendar_picker.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

// ────────── theme & localization ──────────
import 'package:tangrao/core/localization/localization_provider.dart';

const double _calendarUiScale = 0.7;

// ────────── Functions ──────────
Future<void> showSelectDateTime({
  required BuildContext context,
  DateTime? initialDateTime,
  required Function(DateTime) onDateTimeSelected,
}) {
  return showDialog(
    context: context,
    builder: (context) => SelectDateTime(
      initialDateTime: initialDateTime,
      onDateTimeSelected: onDateTimeSelected,
    ),
  );
}

// ────────── Widget ──────────
class SelectDateTime extends StatefulWidget {
  final DateTime? initialDateTime;
  final Function(DateTime) onDateTimeSelected;

  const SelectDateTime({
    super.key,
    this.initialDateTime,
    required this.onDateTimeSelected,
  });

  @override
  State<SelectDateTime> createState() => _SelectDateTimeState();
}

// ────────── State ──────────
class _SelectDateTimeState extends State<SelectDateTime> {
  DateTime? _selectedDateTime;

  @override
  void initState() {
    super.initState();
    _selectedDateTime = widget.initialDateTime;
  }

  @override
  Widget build(BuildContext context) {
    final locProvider = Provider.of<LocalizationProvider>(context);
    final loc = locProvider.loc;
    final mainColor = Theme.of(
      context,
    ).colorScheme.onPrimary.withValues(alpha: 0.3);
    final monthPickerDecoration =
        CalendarMonthPickerDecoration.withDynamicColor(
          context,
          mainColor: mainColor,
        );
    TextStyle dayTextStyle(CalendarMonthPickerDayStyle style) =>
        style.textStyle.copyWith(fontSize: (16 / _calendarUiScale).sp);
    final mediaQuery = MediaQuery.of(context);
    final weekdayDecoration = CalendarWeekdayDecoration.withDynamicColor(
      context,
    );
    final headerDecoration = CalendarHeaderDecoration.withDynamicColor(
      context,
      mainColor: mainColor,
    );
    final footerDecoration = CalendarFooterDecoration.withDynamicColor(context);

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),
      title: Text(
        loc.selectDateTime,
        style: TextStyle(
          fontSize: 16.sp,
          color: Theme.of(context).colorScheme.onPrimary,
          fontWeight: FontWeight.bold,
        ),
      ),
      backgroundColor: Theme.of(context).colorScheme.primary,
      content: SizedBox(
        width: 400.w,
        child: MediaQuery(
          data: mediaQuery.copyWith(
            textScaler: TextScaler.linear(
              mediaQuery.textScaler.scale(1.0) * _calendarUiScale,
            ),
          ),
          child: CupertinoCalendar(
            minimumDateTime: DateTime.now().subtract(
              const Duration(days: 3650),
            ),
            maximumDateTime: DateTime.now().add(const Duration(days: 3650)),
            initialDateTime: _selectedDateTime ?? DateTime.now(),
            currentDateTime: DateTime.now(),
            timeLabel: loc.time,
            mode: CupertinoCalendarMode.dateTime,
            mainColor: mainColor,
            monthPickerDecoration: monthPickerDecoration.copyWith(
              defaultDayStyle: CalendarMonthPickerDefaultDayStyle(
                textStyle: dayTextStyle(monthPickerDecoration.defaultDayStyle!),
              ),
              currentDayStyle: CalendarMonthPickerCurrentDayStyle(
                textStyle: dayTextStyle(monthPickerDecoration.currentDayStyle!),
              ),
              selectedDayStyle: CalendarMonthPickerSelectedDayStyle(
                textStyle: dayTextStyle(
                  monthPickerDecoration.selectedDayStyle!,
                ),
                backgroundCircleColor: monthPickerDecoration
                    .selectedDayStyle!
                    .backgroundCircleColor,
              ),
              selectedCurrentDayStyle:
                  CalendarMonthPickerSelectedCurrentDayStyle(
                    textStyle: dayTextStyle(
                      monthPickerDecoration.selectedCurrentDayStyle!,
                    ),
                    backgroundCircleColor: monthPickerDecoration
                        .selectedCurrentDayStyle!
                        .backgroundCircleColor,
                  ),
              disabledDayStyle: CalendarMonthPickerDisabledDayStyle(
                textStyle: dayTextStyle(
                  monthPickerDecoration.disabledDayStyle!,
                ),
              ),
            ),
            weekdayDecoration: weekdayDecoration.copyWith(
              textStyle: weekdayDecoration.textStyle.copyWith(
                fontSize: (10 / _calendarUiScale).sp,
              ),
            ),
            headerDecoration: headerDecoration.copyWith(
              monthDateStyle: headerDecoration.monthDateStyle.copyWith(
                fontSize: (14 / _calendarUiScale).sp,
              ),
            ),
            footerDecoration: footerDecoration.copyWith(
              timeLabelStyle: footerDecoration.timeLabelStyle.copyWith(
                fontSize: (14 / _calendarUiScale).sp,
              ),
              timeStyle: footerDecoration.timeStyle.copyWith(
                fontSize: (17 / _calendarUiScale).sp,
              ),
              dayPeriodTextStyle: footerDecoration.dayPeriodTextStyle.copyWith(
                fontSize: (13 / _calendarUiScale).sp,
              ),
            ),
            onDateTimeChanged: (dateTime) {
              setState(() {
                _selectedDateTime = dateTime;
              });
            },
          ),
        ),
      ),

      // ────────── Actions ──────────
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.onPrimary,
            minimumSize: Size(80.w, 50.h),
          ),
          child: Text(loc.cancel, style: TextStyle(fontSize: 12.sp)),
        ),
        SizedBox(width: 4.w),

        FilledButton(
          onPressed: () {
            if (_selectedDateTime != null) {
              widget.onDateTimeSelected(_selectedDateTime!);
            }
            Navigator.pop(context);
          },
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.onPrimary,
            foregroundColor: Theme.of(context).colorScheme.primary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.r),
            ),
            minimumSize: Size(80.w, 50.h),
          ),
          child: Text(loc.confirm, style: TextStyle(fontSize: 12.sp)),
        ),
      ],
    );
  }
}
