import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:tangrao/core/theme/app_theme.dart';
import 'package:tangrao/core/localization/localization_provider.dart';
import 'package:tangrao/data/db_helper.dart';

class TransferPopup extends StatefulWidget {
  final String sourceGroupId;
  final String sourceGroupName;
  final Color sourceGroupColor;
  final IconData sourceGroupIcon;
  final double sourceGroupAmount;

  final String targetGroupId;
  final String targetGroupName;
  final Color targetGroupColor;
  final IconData targetGroupIcon;

  const TransferPopup({
    super.key,
    required this.sourceGroupId,
    required this.sourceGroupName,
    required this.sourceGroupColor,
    required this.sourceGroupIcon,
    required this.sourceGroupAmount,
    required this.targetGroupId,
    required this.targetGroupName,
    required this.targetGroupColor,
    required this.targetGroupIcon,
  });

  @override
  State<TransferPopup> createState() => _TransferPopupState();
}

class _TransferPopupState extends State<TransferPopup>
    with SingleTickerProviderStateMixin {
  final TextEditingController _amountController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  String? _errorText;
  double? _latestAmount;
  late AnimationController _animController;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );

    _scaleAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.elasticOut,
    );

    _animController.forward();
    _loadLatestAmount();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  Future<void> _loadLatestAmount() async {
    try {
      final transactions = await DatabaseHelper.instance.getAllData();
      if (!mounted || transactions.isEmpty) return;
      setState(() {
        _latestAmount = transactions.first.amount.toDouble();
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
      _amountController.text = text;
      _errorText = null;
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    _focusNode.dispose();
    _animController.dispose();
    super.dispose();
  }

  void _validate() {
    final text = _amountController.text.trim();
    final amount = double.tryParse(text);
    final loc = context.read<LocalizationProvider>().loc;

    if (text.isEmpty || amount == null || amount <= 0) {
      setState(() => _errorText = loc.pleaseEnterAmount);
      return;
    }

    if (amount > widget.sourceGroupAmount) {
      setState(() => _errorText = loc.transferAmountNotEnough);
      return;
    }

    Navigator.of(context).pop(amount);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locProvider = Provider.of<LocalizationProvider>(context);
    final loc = context.watch<LocalizationProvider>().loc;

    return ScaleTransition(
      scale: _scaleAnim,
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Container(
          padding: EdgeInsets.all(20.r),
          decoration: BoxDecoration(
            color: theme.scaffoldBackgroundColor,
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: theme.colorScheme.outline),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(loc.transferTitle, style: TextStyle(fontSize: 12.sp)),
              SizedBox(height: 20.h),

              // ────────── Source → Target visual ──────────
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _GroupChip(
                    name: widget.sourceGroupName,
                    imageUrl: 'lib/core/images/test.jpeg',
                    icon: null,
                  ),

                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12.w),
                    child: Column(
                      children: [
                        Icon(
                          Icons.arrow_forward_rounded,
                          color: theme.colorScheme.outline,
                          size: 22.sp,
                        ),
                        SizedBox(height: 2.h),

                        Text(
                          loc.transferTo,
                          style: TextStyle(
                            fontSize: AppSize.xs.sp,
                            color: theme.colorScheme.outline,
                          ),
                        ),
                      ],
                    ),
                  ),

                  _GroupChip(
                    name: widget.targetGroupName,
                    imageUrl: 'lib/core/images/test.jpeg',
                    icon: null,
                  ),
                ],
              ),
              SizedBox(height: 16.h),

              // ────────── Balance info ──────────
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(7.r),
                  border: Border.all(
                    color: theme.colorScheme.primary.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.account_balance_wallet_outlined,
                      size: 16.sp,
                      color: theme.colorScheme.primary,
                    ),
                    SizedBox(width: 8.w),

                    Text(
                      '${loc.transferRemaining} ',
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: theme.colorScheme.outline,
                      ),
                    ),

                    Text(
                      locProvider.formatAmount(widget.sourceGroupAmount),
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16.h),

              // ────────── Amount Input ──────────
              TextField(
                controller: _amountController,
                focusNode: _focusNode,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),

                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                ],

                style: TextStyle(fontSize: 12.sp),
                decoration: InputDecoration(
                  hintText: '0.00',
                  hintStyle: TextStyle(
                    color: theme.colorScheme.outline,
                    fontSize: 12.sp,
                  ),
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
                  errorText: _errorText,
                  errorStyle: TextStyle(fontSize: AppSize.xs.sp),
                  focusedErrorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(7.r),
                    borderSide: BorderSide(color: Colors.red, width: 2),
                  ),
                  filled: true,
                  fillColor: theme.colorScheme.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(7.r),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(7.r),
                    borderSide: BorderSide(
                      color: theme.colorScheme.primary,
                      width: 2,
                    ),
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 14.h,
                  ),
                ),

                onChanged: (_) {
                  if (_errorText != null) setState(() => _errorText = null);
                },
                onSubmitted: (_) => _validate(),
              ),
              SizedBox(height: 12.h),

              // ────────── Quick Amount Buttons ──────────
              Row(
                children: [
                  // Latest Transaction Button
                  if (_latestAmount != null)
                    FilledButton.icon(
                      onPressed: () => _applyAmount(_latestAmount!),
                      style: FilledButton.styleFrom(
                        backgroundColor: theme.colorScheme.surface,
                        foregroundColor: theme.colorScheme.onSurface,
                        side: BorderSide(
                          color: theme.colorScheme.outline.withValues(
                            alpha: 0.1,
                          ),
                        ),
                        padding: EdgeInsets.symmetric(horizontal: 10.w),
                        visualDensity: VisualDensity.compact,
                      ),
                      icon: Icon(LucideIcons.rotateCcwClock, size: 16.w),
                      label: Text(
                        '${loc.latest} : ฿ ${_formatAmount(_latestAmount!)}',
                        style: TextStyle(fontSize: 12.sp),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  SizedBox(width: 8.w),

                  // All Amount Button (100%)
                  FilledButton.icon(
                    onPressed: () => _applyAmount(widget.sourceGroupAmount),
                    style: FilledButton.styleFrom(
                      backgroundColor: theme.colorScheme.surface,
                      foregroundColor: theme.colorScheme.onSurface,
                      side: BorderSide(
                        color: theme.colorScheme.outline.withValues(alpha: 0.1),
                      ),
                      padding: EdgeInsets.symmetric(horizontal: 10.w),
                      visualDensity: VisualDensity.compact,
                    ),
                    icon: Icon(LucideIcons.upload, size: 16.w),
                    label: Text(
                      '${loc.all} : 100%',
                      style: TextStyle(fontSize: 12.sp),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 28.h),

              // ────────── Transfer Button ──────────
              SizedBox(
                width: double.infinity,
                height: 45.h,
                child: Expanded(
                  child: ElevatedButton(
                    onPressed: _validate,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.primary,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(7.r),
                      ),
                    ),
                    child: Text(
                      loc.transferMoney,
                      style: TextStyle(
                        fontSize: AppSize.s.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 10.h),

              // ────────── Cancel Button ──────────
              SizedBox(
                width: double.infinity,
                height: 45.h,
                child: Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: TextButton.styleFrom(
                      foregroundColor: Theme.of(context).colorScheme.onSurface,
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(7.r),
                      ),
                    ),
                    child: Text(loc.cancel),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ────────── Helper: Group Chip ──────────

class _GroupChip extends StatelessWidget {
  final String name;
  final IconData? icon;
  final String? imageUrl;

  const _GroupChip({required this.name, this.icon, this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 50.w,
          height: 50.h,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(7.r),
            border: Border.all(
              color: Theme.of(context).colorScheme.onSurface,
              width: 2,
            ),
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
            image: imageUrl != null
                ? DecorationImage(
                    image: AssetImage(imageUrl!),
                    fit: BoxFit.cover,
                  )
                : null,
          ),
          child: icon != null
              ? Icon(icon, color: Theme.of(context).colorScheme.primary)
              : null,
        ),
        SizedBox(height: 6.h),

        SizedBox(
          width: 70.w,
          child: Text(
            name,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: AppSize.xs.sp),
          ),
        ),
      ],
    );
  }
}
