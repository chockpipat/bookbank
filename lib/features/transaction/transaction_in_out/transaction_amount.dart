import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:tangrao/core/localization/localization_provider.dart';
import 'package:tangrao/data/db_helper.dart';

class TransactionAmount extends StatefulWidget {
  final Function(String?)? onChanged;
  final Function(String?)? onSaved;
  final String? initialValue;

  const TransactionAmount({
    super.key,
    this.onChanged,
    this.onSaved,
    this.initialValue,
  });

  @override
  State<TransactionAmount> createState() => _TransactionAmountState();
}

class _TransactionAmountState extends State<TransactionAmount> {
  final TextEditingController controller = TextEditingController();

  double? _latestAmount;

  @override
  void initState() {
    super.initState();
    controller.text = widget.initialValue ?? '';
    _loadAmounts();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  // ────────── Load latest amount ──────────
  Future<void> _loadAmounts() async {
    try {
      final transactions = await DatabaseHelper.instance.getAllData();
      if (!mounted || transactions.isEmpty) return;

      // Latest transaction by date (fall back to insertion order on ties)
      final sorted = [...transactions]
        ..sort((a, b) {
          final da = DateTime.tryParse(a.date ?? '') ?? DateTime(1970);
          final db = DateTime.tryParse(b.date ?? '') ?? DateTime(1970);
          final cmp = db.compareTo(da);
          return cmp != 0 ? cmp : (b.id ?? 0).compareTo(a.id ?? 0);
        });
      final latest = sorted.first.amount.toDouble();

      setState(() {
        _latestAmount = latest;
      });
    } catch (_) {}
  }

  String _formatAmount(double amount) {
    if (amount == amount.truncateToDouble()) {
      return amount.toStringAsFixed(0);
    }
    return amount.toStringAsFixed(2);
  }

  void _applyAmount(double amount) {
    final text = _formatAmount(amount);
    setState(() {
      controller.text = text;
    });
    widget.onChanged?.call(text);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locProvider = context.watch<LocalizationProvider>();
    final loc = locProvider.loc;

    return Form(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ────────── Amount Input ──────────
          Text(
            loc.amount,
            style: TextStyle(
              fontSize: 12.sp,
              color: theme.colorScheme.onSurface,
            ),
          ),
          SizedBox(height: 8.h),

          // Amount Input
          Container(
            width: double.infinity,
            height: 50.h,
            padding: EdgeInsets.symmetric(horizontal: 8.w),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(7.r),
            ),
            child: TextFormField(
              controller: controller,
              style: TextStyle(fontSize: 12.sp),
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: '0.00',
                prefixIcon: SizedBox(
                  width: 24.w,
                  child: Center(
                    child: Text(
                      locProvider.currencySymbol,
                      style: TextStyle(
                        fontSize: 16.sp,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ),
                ),
                floatingLabelBehavior: FloatingLabelBehavior.never,
                labelStyle: TextStyle(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                  fontSize: 12.sp,
                ),
                enabledBorder: OutlineInputBorder(borderSide: BorderSide.none),
                focusedBorder: OutlineInputBorder(borderSide: BorderSide.none),
              ),
              onChanged: widget.onChanged,
              onSaved: widget.onSaved,
            ),
          ),
          SizedBox(height: 8.h),

          // ────────── Quick Amount Buttons ──────────
          if (_latestAmount != null)
            Row(
              children: [
                // Latest Transaction Button
                FilledButton.icon(
                  onPressed: () => _applyAmount(_latestAmount!),
                  style: FilledButton.styleFrom(
                    backgroundColor: theme.colorScheme.surface,
                    foregroundColor: theme.colorScheme.onSurface,
                    side: BorderSide(color: theme.colorScheme.surface),
                  ),
                  icon: Icon(LucideIcons.rotateCcwClock, size: 16.w),
                  label: Text(
                    '${loc.latest} : ${locProvider.formatAmount(_latestAmount!)}',
                    style: TextStyle(fontSize: 12.sp),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
