// ────────── Package Imports ──────────
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

// ────────── Local Imports ──────────
import 'package:tangrao/Widgets/select_date_time.dart';
import 'package:tangrao/core/localization/localization_provider.dart';
import 'package:tangrao/core/theme/app_theme.dart';
import 'package:tangrao/data/database.dart';
import 'package:tangrao/data/db_helper.dart';
import 'package:tangrao/utils/calculations.dart';

// ────────── Widgets ──────────
import 'package:tangrao/features/transaction/transaction_in_out/transaction_amount.dart';
import 'package:tangrao/features/transaction/transaction_in_out/transaction_note.dart';
import 'package:tangrao/features/transaction/transaction_in_out/transaction_wallwt.dart';
import 'package:tangrao/features/transaction/transaction_in_out/transaction_category.dart';
import 'package:tangrao/features/transaction/transaction_in_out/confirm_transaction_dialog.dart';
import 'package:tangrao/Widgets/hasError.dart';

class TransactionScreen extends StatefulWidget {
  final String title;
  final MyData? existingItem;

  const TransactionScreen({super.key, required this.title, this.existingItem});

  @override
  State<TransactionScreen> createState() => _TransactionScreenState();
}

class _TransactionScreenState extends State<TransactionScreen> {
  DateTime? _selectedDateTime;
  bool _loadingBalance = true;
  bool _hasError = false;

  String _amount = '';
  String _note = '';
  String _wallet = 'bank';
  String _transferFrom = 'bank';
  String _transferTo = 'cash';
  String? _category;
  double _totalBalance = 0;
  bool _isErrorAmount = false;
  bool _isInsufficientFunds = false;

  bool get _isIncome => widget.title == 'Tang in';
  bool get _isTransfer => widget.title == 'Transfer';

  @override
  void initState() {
    super.initState();
    _selectedDateTime = DateTime.now();

    // ────────── Prefill form when editing an existing record ──────────
    final existing = widget.existingItem;
    if (existing != null) {
      _amount = existing.amount.toString();
      _note = existing.title == 'Anonymous' ? '' : (existing.title ?? '');
      _wallet = existing.moneyList;
      _category = existing.moneyGroup.isEmpty ? null : existing.moneyGroup;
      _transferFrom = existing.moneyList;
      _transferTo = existing.moneyGroup;
      final parsedDate = DateTime.tryParse(existing.date ?? '');
      if (parsedDate != null) {
        _selectedDateTime = parsedDate;
      }
    }

    _loadBalance();
  }

  // ────────── Load Balance ──────────
  Future<void> _loadBalance() async {
    try {
      final data = await DatabaseHelper.instance.getAllData();
      if (!mounted) return;
      setState(() {
        _totalBalance = FinancialCalculations(data).sumAll();
        _loadingBalance = false;
      });
    } catch (_) {
      setState(() {
        _hasError = true;
        _loadingBalance = false;
      });
    }
  }

  // ────────── Show success snackbar (same style as AddTransactionScreen) ──────────
  void _showSuccessSnackBar(String message) {
    final isTablet = ResponsiveBreakpoints.of(context).isTablet;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + 20.h,
          left: 16.w,
          right: 16.w,
        ),
        backgroundColor: Colors.green,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        content: Container(
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(color: AppColors.background, width: 3),
            ),
          ),
          padding: EdgeInsets.only(left: 8.w),
          child: Row(
            children: [
              Icon(
                Icons.check_circle_outline,
                color: AppColors.background,
                size: isTablet ? 24.sp : 20.sp,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  message,
                  style: TextStyle(
                    color: AppColors.background,
                    fontSize: isTablet ? 16.sp : 14.sp,
                  ),
                ),
              ),
            ],
          ),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // ────────── Close screen after save (same logic as AddTransactionScreen) ──────────
  void _closeAfterSave() {
    if (Navigator.canPop(context)) {
      Navigator.pop(context, true);
    } else {
      setState(() {
        _amount = '';
        _note = '';
        _category = null;
        _isErrorAmount = false;
        _isInsufficientFunds = false;
      });
    }
  }

  // ────────── Save Transfer ──────────
  Future<void> _saveTransfer() async {
    final loc = context.read<LocalizationProvider>().loc;

    final amount = num.tryParse(_amount);
    if (amount == null || amount <= 0) {
      setState(() {
        _isErrorAmount = true;
        _isInsufficientFunds = false;
      });
      return;
    }

    final data = await DatabaseHelper.instance.getAllData();
    if (!mounted) return;
    final calc = FinancialCalculations(data);
    final sourceBalance = _transferFrom == 'bank'
        ? calc.sumBank()
        : calc.sumCash();
    if (amount > sourceBalance) {
      setState(() {
        _isErrorAmount = false;
        _isInsufficientFunds = true;
      });
      return;
    }

    final date = _selectedDateTime ?? DateTime.now();
    final item = MyData(
      id: widget.existingItem?.id,
      amount: amount,
      moneyType: 'transfer',
      moneyList: _transferFrom,
      moneyGroup: _transferTo,
      date: DateFormat('yyyy-MM-dd').format(date),
      title: 'Money Position',
    );

    if (widget.existingItem == null) {
      await DatabaseHelper.instance.insertData(item);
    } else {
      await DatabaseHelper.instance.updateData(item);
    }

    if (!mounted) return;
    _showSuccessSnackBar(
      widget.existingItem == null ? loc.transferSuccess : loc.updatedSuccess,
    );
    _closeAfterSave();
  }

  // ────────── Validate, show confirmation popup, then bookmark ──────────
  Future<void> _onBookmarkPressed() async {
    final amount = num.tryParse(_amount);
    if (amount == null || amount <= 0) {
      setState(() {
        _isErrorAmount = true;
      });
      return;
    }

    final result = await showDialog<ConfirmResult>(
      context: context,
      builder: (context) => ConfirmTransactionDialog(
        isIncome: _isIncome,
        amount: amount,
        note: _note,
        wallet: _wallet,
        category: _category,
        dateTime: _selectedDateTime,
      ),
    );
    if (result == null || !mounted) return;

    Navigator.pop(context);
    await _bookmarkTransaction(
      amount,
      iconKey: result.iconKey,
      colorValue: result.colorValue,
    );
  }

  // ────────── Bookmark transaction as urgent item ──────────
  Future<void> _bookmarkTransaction(
    num amount, {
    String? iconKey,
    int? colorValue,
  }) async {
    final loc = context.read<LocalizationProvider>().loc;

    final note = _note.trim();

    final item = UrgentItem(
      note: note,
      amount: amount,
      account: _wallet,
      moneyType: _isIncome ? 'income' : 'expense',
      category: (_category == null || _category!.isEmpty)
          ? 'CashBox'
          : _category!,
      icon: iconKey,
      colorValue: colorValue,
      createdAt: DateTime.now().toIso8601String(),
    );

    await DatabaseHelper.instance.insertUrgentItem(item);
    if (!mounted) return;
    _showSuccessSnackBar(loc.bookmarkSaved);
  }

  // ────────── Save Transaction ──────────
  Future<void> _saveTransaction() async {
    if (_isTransfer) {
      await _saveTransfer();
      return;
    }

    final loc = context.read<LocalizationProvider>().loc;

    final amount = num.tryParse(_amount);
    if (amount == null || amount <= 0) {
      setState(() {
        _isErrorAmount = true;
      });
      return;
    }

    final date = _selectedDateTime ?? DateTime.now();
    final item = MyData(
      id: widget.existingItem?.id,
      amount: amount,
      moneyType: _isIncome ? 'income' : 'expense',
      moneyList: _wallet,
      moneyGroup: _category ?? '',
      date: DateFormat('yyyy-MM-dd').format(date),
      title: _note.isNotEmpty ? _note : 'Anonymous',
    );

    if (widget.existingItem == null) {
      await DatabaseHelper.instance.insertData(item);
    } else {
      await DatabaseHelper.instance.updateData(item);
    }

    if (!mounted) return;
    _showSuccessSnackBar(
      widget.existingItem == null ? loc.addedSuccess : loc.updatedSuccess,
    );
    _closeAfterSave();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locProvider = Provider.of<LocalizationProvider>(context);
    final loc = locProvider.loc;

    return Scaffold(
      appBar: AppBar(
        // ────────── Back button ──────────
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            LucideIcons.chevronLeft,
            color: theme.colorScheme.onSurface,
            size: 28.sp,
          ),
        ),

        // ────────── Tital ──────────
        title: Row(
          children: [
            // Icon Container
            Container(
              width: 35.w,
              height: 35.h,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary,
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Icon(
                _isIncome
                    ? LucideIcons.arrowDownToLine
                    : LucideIcons.arrowUpFromLine,
                color: theme.colorScheme.onPrimary,
                size: 20.sp,
              ),
            ),
            SizedBox(width: 12.w),

            // Title and Balance
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.title, style: TextStyle(fontSize: 14.sp)),
                SizedBox(height: 2.h),

                // Total Balance
                Text(
                  locProvider.formatAmount(_totalBalance),
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: theme.colorScheme.outline,
                  ),
                ),
              ],
            ),
          ],
        ),

        // ────────── Info ──────────
        actions: [
          IconButton(
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) {
                  return AlertDialog(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                    title: Text("Info"),
                    content: Text("This is an info dialog"),
                    actions: [
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        child: Text("Close"),
                      ),
                    ],
                  );
                },
              );
            },
            icon: Icon(LucideIcons.info, size: 20.sp),
          ),
        ],
      ),

      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.title == "Transfer") ...[
            Expanded(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20.w, 15.h, 20.w, 0),
                child: Form(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ────────── Amount input ──────────
                        TransactionAmount(
                          initialValue: _amount.isEmpty ? null : _amount,
                          onChanged: (value) {
                            setState(() {
                              _amount = value ?? '';
                              _isErrorAmount = false;
                            });
                          },
                        ),

                        // Error messages
                        if (_isErrorAmount || _isInsufficientFunds)
                          Row(
                            children: [
                              Icon(
                                LucideIcons.alertCircle,
                                color: Colors.red,
                                size: 12.w,
                              ),
                              SizedBox(width: 8.w),
                              Text(
                                _isInsufficientFunds
                                    ? loc.transferAmountNotEnough
                                    : loc.pleaseEnterAmount,
                                style: TextStyle(
                                  color: Colors.red,
                                  fontSize: 12.sp,
                                ),
                              ),
                            ],
                          ),
                        SizedBox(height: 24.h),

                        Center(
                          child: Text(
                            '${_transferFrom == 'bank' ? loc.bank : loc.cash} → ${_transferTo == 'bank' ? loc.bank : loc.cash}',
                            style: TextStyle(
                              fontSize: 16.sp,
                              color: theme.colorScheme.outline,
                            ),
                          ),
                        ),
                        SizedBox(height: 20.h),

                        // ────────── Bank to Cash transfer ──────────
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // From wallet (tap to select)
                            _TransferWalletLabel(
                              label: loc.bank,
                              isSelected: _transferFrom == 'bank',
                              onTap: () {
                                setState(() {
                                  _transferFrom = 'bank';
                                  _transferTo = 'cash';
                                });
                              },
                            ),
                            SizedBox(width: 10.w),

                            // Swap direction
                            IconButton(
                              onPressed: () {
                                setState(() {
                                  final tmp = _transferFrom;
                                  _transferFrom = _transferTo;
                                  _transferTo = tmp;
                                });
                              },
                              icon: Icon(
                                LucideIcons.arrowLeftRight,
                                color: theme.colorScheme.onSurface,
                                size: 20.sp,
                              ),
                              style: IconButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: Size(32.w, 32.h),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                            ),
                            SizedBox(width: 10.w),

                            // To wallet (tap to select)
                            _TransferWalletLabel(
                              label: loc.cash,
                              isSelected: _transferFrom == 'cash',
                              onTap: () {
                                setState(() {
                                  _transferFrom = 'cash';
                                  _transferTo = 'bank';
                                });
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ] else ...[
            Expanded(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20.w, 15.h, 20.w, 0),
                child: Form(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Amount input
                        TransactionAmount(
                          initialValue: _amount.isEmpty ? null : _amount,
                          onChanged: (value) {
                            setState(() {
                              _amount = value ?? '';
                              _isErrorAmount = false;
                            });
                          },
                        ),

                        // Error message for amount
                        if (_isErrorAmount)
                          Row(
                            children: [
                              Icon(
                                LucideIcons.alertCircle,
                                color: Colors.red,
                                size: 12.w,
                              ),
                              SizedBox(width: 8.w),
                              Text(
                                loc.pleaseEnterAmount,
                                style: TextStyle(
                                  color: Colors.red,
                                  fontSize: 12.sp,
                                ),
                              ),
                            ],
                          ),
                        SizedBox(height: 18.h),

                        // Note input
                        TransactionNote(
                          initialValue: _note.isEmpty ? null : _note,
                          onChanged: (value) => _note = value,
                        ),
                        SizedBox(height: 18.h),

                        // Wallet selection
                        TransactionWallwt(
                          initialWallet: _wallet,
                          onChanged: (value) => _wallet = value,
                        ),
                        SizedBox(height: 18.h),

                        // Category selection
                        _loadingBalance
                            ? const Center(child: CircularProgressIndicator())
                            : _hasError
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    loc.category,
                                    style: TextStyle(
                                      color: theme.colorScheme.onSurface,
                                      fontSize: 12.sp,
                                    ),
                                  ),
                                  SizedBox(height: 24.h),
                                  Haserror(loadData: _loadBalance),
                                ],
                              )
                            : TransactionCategory(
                                initialCategory: _category,
                                onChanged: (value) => _category = value,
                              ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],

          Padding(
            padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 50.h),
            child: Column(
              children: [
                // ────────── Calendar Button ──────────
                FilledButton.icon(
                  onPressed: () => showSelectDateTime(
                    context: context,
                    initialDateTime: _selectedDateTime,
                    onDateTimeSelected: (dateTime) {
                      setState(() {
                        _selectedDateTime = dateTime;
                      });
                    },
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: theme.colorScheme.surface,
                    foregroundColor: theme.colorScheme.onSurface,
                    minimumSize: Size(double.infinity, 50.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(7),
                    ),
                  ),
                  icon: Icon(LucideIcons.calendar, size: 18),
                  label: Text(
                    _selectedDateTime != null
                        ? '${_selectedDateTime!.day}/${_selectedDateTime!.month}/${_selectedDateTime!.year} ${_selectedDateTime!.hour}:${_selectedDateTime!.minute.toString().padLeft(2, '0')}'
                        : loc.selectDateTime,
                    style: TextStyle(fontSize: 12.sp),
                  ),
                ),
                SizedBox(height: 18.h),

                // ────────── Save Button ──────────
                SizedBox(
                  height: 50.h,
                  child: Row(
                    children: [
                      // Save button
                      Expanded(
                        child: FilledButton(
                          onPressed: _saveTransaction,
                          style: FilledButton.styleFrom(
                            backgroundColor: theme.colorScheme.primary,
                            foregroundColor: theme.colorScheme.onPrimary,
                            minimumSize: Size(double.infinity, 50.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(7),
                            ),
                          ),
                          child: Text(
                            _isTransfer ? loc.transfer : loc.save,
                            style: TextStyle(fontSize: 14.sp),
                          ),
                        ),
                      ),

                      // Bookmark button
                      if (!_isTransfer) ...[
                        SizedBox(width: 12.w),

                        IconButton(
                          onPressed: _onBookmarkPressed,
                          icon: Icon(LucideIcons.bookmark),
                          style: IconButton.styleFrom(
                            backgroundColor: theme.colorScheme.surface,
                            foregroundColor: theme.colorScheme.onSurface,
                            minimumSize: Size(45.h, 45.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(7),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ────────── Transfer Wallet Label ──────────
class _TransferWalletLabel extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _TransferWalletLabel({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(7.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isSelected
              ? theme.colorScheme.primary
              : theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(7.r),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 16.sp,
            color: isSelected
                ? theme.colorScheme.onPrimary
                : theme.colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}
