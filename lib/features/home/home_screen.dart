// ────────── Packages & Providers ──────────
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:tangrao/features/transaction/transaction_scan/providers/slip_scan_provider.dart';

// ────────── Theme & Localization ──────────
import 'package:tangrao/core/localization/localization_provider.dart';
import 'package:tangrao/core/theme/app_theme.dart';

// ────────── Widgets ──────────
import 'package:tangrao/features/setting/widgets/urgent_items_manage_screen.dart';
import 'package:tangrao/features/setting/widgets/quick_note_icons.dart';
import 'package:tangrao/Widgets/header/header.dart';
import 'package:tangrao/features/home/widgets/dashboard_summary.dart';
import 'package:tangrao/features/home/widgets/money_position.dart';
import 'package:tangrao/features/home/widgets/cash_box.dart';
import 'package:tangrao/features/home/widgets/group_card.dart';
import 'package:tangrao/features/home/popup/transfer_popup.dart';
import 'package:tangrao/features/home/widgets/urgent_items.dart';
import 'package:tangrao/utils/calculations.dart';
import 'package:tangrao/features/home/widgets/menu_items.dart';
import 'package:tangrao/features/setting/widgets/editGroup/edit_group_screen.dart';
import 'package:tangrao/features/setting/widgets/editGroup/group_avatar.dart';
import 'package:tangrao/features/transaction/transaction_screen.dart';
import 'package:tangrao/Widgets/has_error.dart';
import 'package:tangrao/features/transaction/transaction_scan/scan_screen.dart';

// ────────── Database ──────────
import 'package:tangrao/data/database.dart';
import 'package:tangrao/data/db_helper.dart';
import 'package:tangrao/features/setting/widgets/editGroup/providers/group_settings_provider.dart';
import 'package:tangrao/features/setting/widgets/spending_limit/providers/spending_limit_provider.dart';

// ────────── Group Data Model ──────────
class GroupData {
  final String groupId;
  final String groupName;
  final int groupCount;
  final double groupAmount;
  final double percentage;
  final bool savingsGoalEnabled;
  final double savingsGoalAmount;
  final String? iconKey;
  final String? imagePath;

  GroupData({
    required this.groupId,
    required this.groupName,
    required this.groupCount,
    required this.groupAmount,
    required this.percentage,
    this.savingsGoalEnabled = false,
    this.savingsGoalAmount = 0,
    this.iconKey,
    this.imagePath,
  });
}

// ────────── Main HomeScreen Stateful Widget ──────────
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

// ────────── Main HomeScreen State Class ──────────
class _HomeScreenState extends State<HomeScreen> {
  bool _isLoading = true;
  bool _hasError = false;
  bool showMoneyPosition = false;

  List<MyData> _transactions = [];
  List<UrgentItem> _urgentItems = [];
  double _totalBalance = 0;

  // Unallocated amount
  double _unallocatedAmount = 0;
  double _unallocatedPercentage = 0;

  // Totals
  SlipScanProvider? _slipScanProvider;
  int _confirmedSlipCount = 0;

  // Helper methods
  GroupSettings? _findGroupSettings(
    List<GroupSettings> settings,
    String groupId,
  ) {
    for (final s in settings) {
      if (s.groupId == groupId) return s;
    }
    return null;
  }

  // ────────── Urgent item display helpers ──────────
  String _urgentCategoryName(UrgentItem item, GroupSettings? group) {
    final loc = context.read<LocalizationProvider>().loc;
    if (group != null) return group.groupName;
    return item.category == 'CashBox' ? loc.cashBox : item.category;
  }

  String _urgentTitle(UrgentItem item, GroupSettings? group) {
    return item.note.isNotEmpty ? item.note : _urgentCategoryName(item, group);
  }

  String _urgentTypeLabel(UrgentItem item) {
    final loc = context.read<LocalizationProvider>().loc;
    return item.moneyType == 'income' ? loc.income : loc.expense;
  }

  String _urgentAccountLabel(UrgentItem item) {
    final loc = context.read<LocalizationProvider>().loc;
    return item.account == 'cash' ? loc.cash : loc.bank;
  }

  Color _urgentColor(UrgentItem item) {
    if (item.colorValue != null) return Color(item.colorValue!);
    if (item.category == 'CashBox') return Colors.amber;
    return item.moneyType == 'income'
        ? Colors.green
        : const Color.fromARGB(255, 146, 41, 0);
  }

  IconData _urgentIcon(UrgentItem item) {
    if (item.category == 'CashBox') return LucideIcons.box;
    return item.moneyType == 'income'
        ? LucideIcons.arrowDownToLine
        : LucideIcons.arrowUpFromLine;
  }

  /// Avatar widget for an urgent item that belongs to a category group.
  Widget? _urgentAvatar(UrgentItem item, GroupSettings? group) {
    if (group == null) return null;
    return GroupAvatar(
      iconKey: group.iconKey,
      imagePath: group.imagePath,
      size: 20.sp,
      iconColor: Colors.black,
      borderRadius: 6,
    );
  }

  // ────────── Perform urgent item as a real transaction ──────────
  Future<void> _onUrgentItemTap(UrgentItem item) async {
    final locProvider = context.read<LocalizationProvider>();
    final loc = locProvider.loc;
    final group = _findGroupSettings(
      context.read<GroupSettingsProvider>().groupSettings,
      item.category,
    );
    final isIncome = item.moneyType == 'income';
    final amountText =
        '${isIncome ? '' : '-'}${locProvider.formatAmount(item.amount.toDouble())}';

    // ────────── Confirmation popup ──────────
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14.r),
        ),
        title: Text(loc.confirmTransaction, style: TextStyle(fontSize: 14.sp)),

        content: SizedBox(
          width: 400.w,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _urgentTitle(item, group),
                style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 12.h),

              _confirmRow(loc.amount, amountText),
              _confirmRow(loc.type, _urgentTypeLabel(item)),
              _confirmRow(loc.moneyPosition, _urgentAccountLabel(item)),
              _confirmRow(loc.category, _urgentCategoryName(item, group)),
              if (item.note.isNotEmpty) _confirmRow(loc.note, item.note),
            ],
          ),
        ),
        actions: [
          SizedBox(
            width: 80.w,
            height: 50.h,
            child: TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(loc.cancel, style: TextStyle(fontSize: 12.sp)),
            ),
          ),

          SizedBox(
            width: 100.w,
            height: 50.h,
            child: FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(dialogContext).colorScheme.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(7.r),
                ),
              ),
              child: Text(loc.confirm, style: TextStyle(fontSize: 12.sp)),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    // 'CashBox' is not a real group — empty moneyGroup lands in Cash Box
    await DatabaseHelper.instance.insertData(
      MyData(
        amount: item.amount,
        moneyType: item.moneyType,
        moneyList: item.account,
        moneyGroup: item.category == 'CashBox' ? '' : item.category,
        date: DateTime.now().toIso8601String().substring(0, 10),
        title: item.note.isNotEmpty ? item.note : 'Anonymous',
      ),
    );

    if (!mounted) return;

    // ────────── Success snackbar ──────────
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
        content: Row(
          children: [
            Icon(
              Icons.check_circle_outline,
              color: AppColors.background,
              size: 20.sp,
            ),
            SizedBox(width: 12.w),

            Expanded(
              child: Text(
                loc.addedSuccess,
                style: TextStyle(color: AppColors.background, fontSize: 14.sp),
              ),
            ),
          ],
        ),
        duration: const Duration(seconds: 2),
      ),
    );

    await _loadData();
  }

  Widget _confirmRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 3.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120.w,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12.sp,
                color: Theme.of(
                  context,
                ).colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ),

          Expanded(
            child: Text(value, style: TextStyle(fontSize: 13.sp)),
          ),
        ],
      ),
    );
  }

  GroupData _buildGroupData(
    GroupSettings settings,
    FinancialCalculations calc,
  ) {
    return GroupData(
      groupId: settings.groupId,
      groupName: settings.groupName,
      groupCount: calc.groupCount(settings.groupId),
      groupAmount: calc.sumGroup(settings.groupId).toDouble(),
      percentage: calc.calculateGroupPercentage(settings.groupId),
      savingsGoalEnabled: settings.savingsGoalEnabled,
      savingsGoalAmount: settings.savingsGoalAmount,
      iconKey: settings.iconKey,
      imagePath: settings.imagePath,
    );
  }

  Widget _buildGroupCard(GroupData group) {
    return GroupCard(
      groupName: group.groupName,
      groupId: group.groupId,
      groupCount: group.groupCount,
      groupAmount: group.groupAmount,
      iconKey: group.iconKey,
      imagePath: group.imagePath,
      transactions: _transactions,
      percentage: group.percentage,
      savingsGoalEnabled: group.savingsGoalEnabled,
      savingsGoalAmount: group.savingsGoalAmount,
      onTransferDrop: (source) => _onTransferDrop(source, group),
    );
  }

  @override
  void initState() {
    super.initState();
    _slipScanProvider = context.read<SlipScanProvider>()
      ..addListener(_handleSlipScanChanged);
    _confirmedSlipCount = _countConfirmedScans(_slipScanProvider!);
    _loadData();
  }

  @override
  void dispose() {
    _slipScanProvider?.removeListener(_handleSlipScanChanged);
    super.dispose();
  }

  int _countConfirmedScans(SlipScanProvider provider) {
    return provider.scans.where((scan) => scan.status == 'confirmed').length;
  }

  void _handleSlipScanChanged() {
    final provider = _slipScanProvider;
    if (provider == null) return;
    final count = _countConfirmedScans(provider);
    if (count != _confirmedSlipCount) {
      _confirmedSlipCount = count;
      _loadData();
    }
  }

  // ────────── Load data from database ──────────
  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    try {
      final data = await DatabaseHelper.instance.getAllData();
      final urgentItems = await DatabaseHelper.instance.getUrgentItems();
      if (!mounted) return;
      setState(() {
        _transactions = data;
        _urgentItems = urgentItems;
        _calculateTotals();
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _hasError = true;
      });
    }
  }

  // ────────── Calculate financial totals from transactions ──────────
  void _calculateTotals() {
    final calc = FinancialCalculations(_transactions);

    // Calculate total balance
    _totalBalance = calc.sumAll().toDouble();

    // Calculate unallocated amount
    _unallocatedAmount = calc.unallocatedAmount();
    _unallocatedPercentage = calc.calculateUnallocatedPercentage();
  }

  /// ────────── Compute daily spending limit and today's remaining amount ──────────
  ({double remaining, double limit}) _computeDailySpendingLimit(
    FinancialCalculations calc,
    List<GroupSettings> groupSettings,
    SpendingLimitProvider spendingLimit,
  ) {
    final todayStr = DateTime.now().toIso8601String().substring(0, 10);

    final categoryId = spendingLimit.categoryId;
    final isCashBox =
        categoryId == SpendingLimitProvider.cashBoxCategoryId ||
        !groupSettings.any((group) => group.groupId == categoryId);
    final balance = isCashBox
        ? calc.unallocatedAmount()
        : calc.sumGroup(categoryId);
    final limit = dailySpendingLimit(balance);
    final spentToday = _spentTodayForCategory(categoryId, isCashBox, todayStr);

    return (remaining: limit - spentToday, limit: limit);
  }

  /// ────────── Expense already recorded today for the selected category ──────────
  double _spentTodayForCategory(
    String categoryId,
    bool isCashBox,
    String todayStr,
  ) {
    return _transactions
        .where(
          (e) =>
              e.moneyType == 'expense' &&
              e.date == todayStr &&
              (isCashBox ? e.moneyGroup.isEmpty : e.moneyGroup == categoryId),
        )
        .fold(0.0, (sum, e) => sum + e.amount.toDouble());
  }

  /// ────────── Handle transfer drop ──────────
  Future<void> _onTransferDrop(GroupDragData source, GroupData target) async {
    if (!mounted) return;

    final result = await showDialog<double>(
      context: context,
      barrierDismissible: true,
      builder: (_) => TransferPopup(
        sourceGroupId: source.groupId,
        sourceGroupName: source.groupName,
        sourceIconKey: source.iconKey,
        sourceImagePath: source.imagePath,
        sourceGroupAmount: source.groupAmount,
        targetGroupId: target.groupId,
        targetGroupName: target.groupName,
        targetIconKey: target.iconKey,
        targetImagePath: target.imagePath,
      ),
    );

    if (result == null || result <= 0) return;

    final now = DateTime.now().toIso8601String().substring(0, 10);

    await DatabaseHelper.instance.insertData(
      MyData(
        amount: result,
        moneyList: source.groupId,
        moneyType: 'transfer',
        moneyGroup: target.groupId,
        date: now,
        title: 'Transfer: ${source.groupName} → ${target.groupName}',
      ),
    );

    await _loadData();

    // ────────── Show success message ──────────
    if (mounted) {
      final loc = context.read<LocalizationProvider>().loc;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 20.h,
            left: 16.w,
            right: 16.w,
          ),
          backgroundColor: Colors.green,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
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
                  size: 20.sp,
                ),
                SizedBox(width: 12.w),

                Expanded(
                  child: Text(
                    loc.transferSuccess,
                    style: TextStyle(
                      color: AppColors.background,
                      fontSize: 14.sp,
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
  }

  /// ────────── Toggle Money Position dropdown ──────────
  void _toggleMoneyPosition() {
    if (!mounted) return;
    setState(() => showMoneyPosition = !showMoneyPosition);
  }

  // ────────── Build method ──────────
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locProvider = context.read<LocalizationProvider>();
    final loc = locProvider.loc;
    final spendingLimitProvider = context.watch<SpendingLimitProvider>();

    return Consumer<GroupSettingsProvider>(
      builder: (context, groupProvider, child) {
        final groupSettings = groupProvider.groupSettings;
        final calc = FinancialCalculations(_transactions);
        final groups = groupSettings
            .map((s) => _buildGroupData(s, calc))
            .toList();
        double validTodayAmount = _totalBalance;
        double? validTodayLimit;
        if (spendingLimitProvider.enabled) {
          final dailyLimit = _computeDailySpendingLimit(
            calc,
            groupSettings,
            spendingLimitProvider,
          );
          validTodayAmount = dailyLimit.remaining;
          validTodayLimit = dailyLimit.limit;
        }
        final monthlyChangePercent = calc.monthlyNetChangePercentage();

        return Scaffold(
          body: SingleChildScrollView(
            child: Stack(
              children: [
                Column(
                  children: [
                    // ────────── Header ──────────
                    Container(
                      padding: EdgeInsets.fromLTRB(20.w, 40.h, 20.w, 16.h),
                      height: 195.h,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        image: DecorationImage(
                          image: AssetImage('lib/core/images/test.jpeg'),
                          fit: BoxFit.cover,
                          colorFilter: ColorFilter.mode(
                            Colors.black.withValues(alpha: 0.2),
                            BlendMode.darken,
                          ),
                        ),
                      ),
                      child: Header(),
                    ),

                    // ────────── Dashboard Summary (layout spacer) ──────────
                    Offstage(
                      child: DashboardSummary(
                        totalBalance: _totalBalance,
                        validTodayAmount: validTodayAmount,
                        validTodayLimit: validTodayLimit,
                        monthlyChangePercent: monthlyChangePercent,
                      ),
                    ),

                    // ────────── Content ──────────
                    Transform.translate(
                      offset: Offset(0, -10.h),
                      child: Container(
                        width: double.infinity,
                        padding: EdgeInsets.fromLTRB(20.w, 45.h, 20.w, 90.h),
                        decoration: BoxDecoration(
                          color: theme.scaffoldBackgroundColor,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(14.r),
                            topRight: Radius.circular(14.r),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // ────────── Show Money Position Button ──────────
                            if (showMoneyPosition)
                              MoneyPosition(
                                bankAmount: calc.sumBank(),
                                cashAmount: calc.sumCash(),
                              ),
                            SizedBox(height: 30.h),

                            // ────────── Menu Items ──────────
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                MenuItems(
                                  late: loc.income,
                                  icon: LucideIcons.arrowDownToLine,
                                  onPressed: () {
                                    Navigator.of(context)
                                        .push(
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                TransactionScreen(
                                                  kind: TransactionKind.income,
                                                ),
                                          ),
                                        )
                                        .then((_) => _loadData());
                                  },
                                ),

                                MenuItems(
                                  late: loc.expense,
                                  icon: LucideIcons.arrowUpFromLine,
                                  onPressed: () {
                                    Navigator.of(context)
                                        .push(
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                TransactionScreen(
                                                  kind: TransactionKind.expense,
                                                ),
                                          ),
                                        )
                                        .then((_) => _loadData());
                                  },
                                ),

                                MenuItems(
                                  late: loc.transfer,
                                  icon: LucideIcons.repeat,
                                  onPressed: () {
                                    Navigator.of(context)
                                        .push(
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                TransactionScreen(
                                                  kind: TransactionKind.transfer,
                                                ),
                                          ),
                                        )
                                        .then((_) => _loadData());
                                  },
                                ),

                                MenuItems(
                                  late: loc.scanImages,
                                  icon: LucideIcons.scan,
                                  onPressed: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (context) => TransactionScan(),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                            SizedBox(height: 18.h),

                            // ────────── Urgent Items ──────────
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  loc.urgentItems,
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    color: theme.colorScheme.onSurface,
                                  ),
                                ),

                                // Manage button
                                TextButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            const UrgentItemsManageScreen(),
                                      ),
                                    ).then((_) => _loadData());
                                  },
                                  style: TextButton.styleFrom(
                                    backgroundColor: Colors.transparent,
                                    foregroundColor: Colors.transparent,
                                    padding: EdgeInsets.zero,
                                    minimumSize: Size.zero,
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: Text(
                                    loc.manage,
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      color: theme.colorScheme.primary,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 8.h),

                            // Urgent Items List
                            if (_urgentItems.isEmpty)
                              Container(
                                width: double.infinity,
                                height: 95.h,
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.surface,
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                                child: Center(
                                  child: Text(
                                    loc.noUrgentItems,
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      color: theme.colorScheme.onSurface
                                          .withValues(alpha: 0.5),
                                    ),
                                  ),
                                ),
                              )
                            else
                              SizedBox(
                                width: double.infinity,
                                height: 100.h,
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  separatorBuilder: (context, index) {
                                    return const SizedBox(width: 12);
                                  },
                                  itemCount: _urgentItems.length,
                                  itemBuilder: (context, index) {
                                    final item = _urgentItems[index];
                                    final group = _findGroupSettings(
                                      groupSettings,
                                      item.category,
                                    );
                                    final isIncome = item.moneyType == 'income';
                                    final amount =
                                        '${isIncome ? '' : '-'}${locProvider.formatAmount(item.amount.toDouble())}';
                                    final noteIcon = buildQuickNoteIcon(
                                      item.icon,
                                      size: 20.sp,
                                      color: Colors.black,
                                    );

                                    return InkWell(
                                      onTap: () => _onUrgentItemTap(item),
                                      borderRadius: BorderRadius.circular(8.r),
                                      child: UrgentItems(
                                        title: _urgentTitle(item, group),
                                        amount: amount,
                                        icon: _urgentIcon(item),
                                        color: _urgentColor(item),
                                        iconWidget:
                                            noteIcon ??
                                            _urgentAvatar(item, group),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            SizedBox(height: 18.h),

                            // ────────── Cash Box ──────────
                            Text(
                              loc.cashBox,
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: theme.colorScheme.onSurface,
                              ),
                            ),
                            SizedBox(height: 8.h),

                            // Unallocated Summary
                            UnallocatedSummary(
                              unallocatedAmount: _unallocatedAmount,

                              // Callback when a group is dropped onto the cash box
                              onTransferDrop: (source) => _onTransferDrop(
                                source,
                                GroupData(
                                  groupId: 'CashBox',
                                  groupName: loc.cashBox,
                                  groupCount: 0,
                                  groupAmount: _unallocatedAmount,
                                  iconKey: 'lucide:wallet',
                                  percentage: _unallocatedPercentage,
                                ),
                              ),
                            ),
                            SizedBox(height: 18.h),

                            // ────────── Category Header ──────────
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  loc.group,
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    color: theme.colorScheme.onSurface,
                                  ),
                                ),

                                // Edit Category Button
                                TextButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            const EditGroupSgreen(),
                                      ),
                                    );
                                  },
                                  style: TextButton.styleFrom(
                                    backgroundColor: Colors.transparent,
                                    foregroundColor: Colors.transparent,
                                    padding: EdgeInsets.zero,
                                    minimumSize: Size.zero,
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: Text(
                                    loc.manage,
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      color: theme.colorScheme.primary,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 8.h),

                            // ────────── Category Cards (2 per row) ──────────
                            if (_isLoading)
                              Center(
                                child: Padding(
                                  padding: EdgeInsets.symmetric(vertical: 24.h),
                                  child: CircularProgressIndicator(
                                    color: theme.colorScheme.primary,
                                  ),
                                ),
                              )
                            else if (_hasError)
                              Padding(
                                padding: EdgeInsets.symmetric(vertical: 24.h),
                                child: Haserror(loadData: _loadData),
                              )
                            else if (groups.isNotEmpty) ...[
                              for (var i = 0; i < groups.length; i += 2) ...[
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(child: _buildGroupCard(groups[i])),
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: i + 1 < groups.length
                                          ? _buildGroupCard(groups[i + 1])
                                          : const SizedBox.shrink(),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 12.h),
                              ],
                            ] else ...[
                              Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SizedBox(height: 50.h),

                                    // Empty State Icon
                                    Container(
                                      width: 60.w,
                                      height: 60.h,
                                      decoration: BoxDecoration(
                                        color:
                                            theme.colorScheme.surfaceContainer,
                                        borderRadius: BorderRadius.circular(
                                          50.r,
                                        ),
                                      ),
                                      child: Icon(
                                        LucideIcons.folderX,
                                        size: 34.sp,
                                        color: theme.colorScheme.onSurface
                                            .withValues(alpha: 0.5),
                                      ),
                                    ),
                                    SizedBox(height: 8.h),

                                    Text(
                                      loc.noCategory,
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        color: theme.colorScheme.onSurface
                                            .withValues(alpha: 0.5),
                                      ),
                                    ),
                                    SizedBox(height: 12.h),

                                    // Add Category Button
                                    FilledButton.icon(
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                const EditGroupSgreen(),
                                          ),
                                        );
                                      },
                                      style: FilledButton.styleFrom(
                                        backgroundColor: Colors.transparent,
                                        foregroundColor:
                                            theme.colorScheme.onSurface,
                                      ),
                                      icon: Icon(LucideIcons.plus),
                                      label: Text(
                                        loc.addCategory,
                                        style: TextStyle(fontSize: 12.sp),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            SizedBox(height: 30.h),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                // ────────── Dashboard Summary + Money Position Dropdown ──────────
                Positioned(
                  top: 126.h,
                  left: 20.w,
                  right: 20.w,
                  child: DashboardSummary(
                    totalBalance: _totalBalance,
                    validTodayAmount: validTodayAmount,
                    validTodayLimit: validTodayLimit,
                    monthlyChangePercent: monthlyChangePercent,
                    isExpanded: showMoneyPosition,
                    onExpandTap: _toggleMoneyPosition,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
