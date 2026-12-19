import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import 'package:tangrao/core/localization/localization_provider.dart';
import 'package:tangrao/data/db_helper.dart';
import 'package:tangrao/features/setting/widgets/editGroup/providers/group_settings_provider.dart';
import 'package:tangrao/features/setting/widgets/quick_note_icons.dart';

// ────────── Confirm Result ──────────
class ConfirmResult {
  final String? iconKey;
  final int? colorValue;

  const ConfirmResult({this.iconKey, this.colorValue});
}

// ────────── Main Confirmation Popup ──────────
class ConfirmTransactionDialog extends StatefulWidget {
  final bool isIncome;
  final num amount;
  final String note;
  final String wallet;
  final String? category;
  final DateTime? dateTime;

  const ConfirmTransactionDialog({
    super.key,
    required this.isIncome,
    required this.amount,
    required this.note,
    required this.wallet,
    required this.category,
    required this.dateTime,
  });

  @override
  State<ConfirmTransactionDialog> createState() =>
      _ConfirmTransactionDialogState();
}

// ────────── Main State Class ──────────
class _ConfirmTransactionDialogState extends State<ConfirmTransactionDialog> {
  // Color palette (same set as group edit)
  static const List<Color> _palette = [
    Color.fromARGB(255, 0, 77, 140),
    Color.fromARGB(255, 0, 121, 4),
    Color.fromARGB(255, 117, 0, 138),
    Color.fromARGB(255, 130, 0, 43),
    Color.fromARGB(255, 151, 68, 0),
    Color.fromARGB(255, 0, 79, 22),
    Color.fromARGB(255, 148, 146, 0),
  ];

  String? _iconKey;
  Color? _selectedColor;

  @override
  void initState() {
    super.initState();
    _selectedColor = null;

    // Default icon follows the quick note's icon
    DatabaseHelper.instance.getQuickNoteIcon(widget.note).then((key) {
      if (!mounted || _iconKey != null) return;
      setState(() => _iconKey = key ?? 'lucide:banknote');
    });
  }

  // ────────── Icon Picker ──────────
  Future<void> _pickIcon() async {
    final key = await showQuickNoteIconPicker(context);
    if (key != null && mounted) {
      setState(() => _iconKey = key);
    }
  }

  // ────────── Row Helper ──────────
  Widget _row(ThemeData theme, String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 3.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 12.sp, color: theme.colorScheme.outline),
          ),
          SizedBox(width: 16.w),

          Flexible(
            child: Text(
              value.isEmpty ? '-' : value,
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface,
              ),
              textAlign: TextAlign.right,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locProvider = context.read<LocalizationProvider>();
    final loc = locProvider.loc;
    final groupProvider = context.read<GroupSettingsProvider>();

    final currentColor = _selectedColor ?? theme.colorScheme.primary;

    String walletLabel(String wallet) => wallet == 'bank' ? loc.bank : loc.cash;

    final typeLabel = widget.isIncome ? loc.income : loc.expense;

    final positionLabel = walletLabel(widget.wallet);

    final categoryLabel = (widget.category == null || widget.category!.isEmpty)
        ? loc.cashBox
        : (groupProvider.getGroupSettings(widget.category!)?.groupName ??
              widget.category!);

    final noteLabel = widget.note.trim().isEmpty
        ? loc.anonymous
        : widget.note.trim();

    final dateText = widget.dateTime != null
        ? DateFormat('dd/MM/yyyy HH:mm').format(widget.dateTime!)
        : '-';

    final amountText =
        '${widget.isIncome ? '+' : '-'}'
        '${locProvider.formatAmount(widget.amount.toDouble())}';

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),

      title: Text(
        loc.confirmTransaction,
        style: TextStyle(
          fontSize: 16.sp,
          fontWeight: FontWeight.bold,
          color: theme.colorScheme.onSurface,
        ),
      ),

      content: SizedBox(
        width: 340.w,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ────────── Amount and note row ──────────
              Row(
                children: [
                  // Icons
                  InkWell(
                    onTap: _pickIcon,
                    borderRadius: BorderRadius.circular(10.r),
                    child: Container(
                      width: 44.w,
                      height: 44.h,
                      padding: EdgeInsets.all(8.w),
                      decoration: BoxDecoration(
                        color: currentColor,
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child:
                          buildQuickNoteIcon(
                            _iconKey,
                            size: 22.sp,
                            color: Colors.white,
                          ) ??
                          Icon(
                            LucideIcons.tag,
                            size: 22.sp,
                            color: Colors.white,
                          ),
                    ),
                  ),
                  SizedBox(width: 12.w),

                  // Amount and note
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        amountText,
                        style: TextStyle(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),

                      Text(
                        '${loc.note}: $noteLabel',
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: 12.h),

              // ────────── Details rows ──────────
              _row(theme, loc.type, typeLabel),
              _row(theme, loc.moneyPosition, positionLabel),
              _row(theme, loc.category, categoryLabel),
              _row(theme, loc.date, dateText),

              Divider(height: 24.h, color: theme.colorScheme.outline),

              // ────────── Color ──────────
              Text(
                loc.color,
                style: TextStyle(
                  fontSize: 12.sp,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              SizedBox(height: 8.h),

              SizedBox(
                height: 35.h,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _palette.length,
                  itemBuilder: (context, index) {
                    final color = _palette[index];
                    final isSelected =
                        color.toARGB32() == currentColor.toARGB32();
                    return GestureDetector(
                      onTap: () {
                        setState(() => _selectedColor = color);
                      },
                      child: Container(
                        width: 35.w,
                        height: 35.h,
                        margin: EdgeInsets.only(right: 8.w),
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(20.r),
                          border: Border.all(
                            color: isSelected
                                ? theme.colorScheme.onSurface
                                : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: isSelected
                            ? Icon(
                                Icons.check,
                                color: Colors.white,
                                size: 14.sp,
                              )
                            : null,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),

      actions: [
        SizedBox(
          width: 80.w,
          height: 50.h,
          child: TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(loc.cancel, style: TextStyle(fontSize: 12.sp)),
          ),
        ),

        SizedBox(
          height: 50.h,
          width: 100.w,
          child: FilledButton(
            onPressed: () => Navigator.pop(
              context,
              ConfirmResult(
                iconKey: _iconKey,
                colorValue: currentColor.toARGB32(),
              ),
            ),
            style: FilledButton.styleFrom(
              backgroundColor: theme.colorScheme.primary,
              foregroundColor: theme.colorScheme.onPrimary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(7.r),
              ),
            ),
            child: Text(loc.confirm, style: TextStyle(fontSize: 12.sp)),
          ),
        ),
      ],
    );
  }
}
