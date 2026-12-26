// ────────── Packages ──────────
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

// ────────── Localization ──────────
import 'package:tangrao/core/localization/localization_provider.dart';

// ────────── Database ──────────
import 'package:tangrao/data/database.dart';
import 'package:tangrao/data/db_helper.dart';

// ────────── Records Utils ──────────
import 'package:tangrao/features/records/utils/record_filter.dart';
import 'package:tangrao/features/records/utils/record_utils.dart';
import 'package:tangrao/features/transaction/transaction_screen.dart';

// ────────── Widgets ──────────
import 'package:tangrao/features/records/widgets/record_list.dart';
import 'package:tangrao/features/records/widgets/filter_bottom_sheet.dart';
import 'package:tangrao/Widgets/select_date_time.dart';
import 'package:tangrao/features/setting/widgets/editGroup/providers/group_settings_provider.dart';
import 'package:tangrao/Widgets/has_error.dart';

class RecordScreen extends StatefulWidget {
  const RecordScreen({super.key});

  @override
  State<RecordScreen> createState() => _RecordScreenState();
}

class _RecordScreenState extends State<RecordScreen> {
  List<MyData> _allTransactions = [];
  RecordFilters _filters = const RecordFilters();
  bool _isLoading = true;
  bool _hasError = false;

  final TextEditingController _searchController = TextEditingController();
  final Set<int> _selectedIds = {};
  final Set<int> _deletingIds = {};
  bool _isMultiSelectMode = false;
  DateTime? _selectedDateTime;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    try {
      final data = await DatabaseHelper.instance.getAllData();
      if (!mounted) return;
      setState(() {
        _allTransactions = data;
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

  // ────────── Filtered Transactions ──────────
  List<MyData> get _filteredTransactions {
    final query = _searchController.text.trim().toLowerCase();

    // Filter by type (income/expense/transfer/all)
    var filtered = _allTransactions.where((item) {
      if (_filters.type == RecordFilter.income && item.moneyType != 'income') {
        return false;
      }
      if (_filters.type == RecordFilter.expense &&
          item.moneyType != 'expense') {
        return false;
      }
      if (_filters.type == RecordFilter.transfer &&
          item.moneyType != 'transfer') {
        return false;
      }
      // Transfers store the source wallet in moneyList and the
      // destination wallet in moneyGroup, so match either side.
      final isTransfer = item.moneyType == 'transfer';
      if (_filters.moneyList != null) {
        final matches = isTransfer
            ? item.moneyList == _filters.moneyList ||
                  item.moneyGroup == _filters.moneyList
            : item.moneyList == _filters.moneyList;
        if (!matches) return false;
      }
      // Transfers have no category; exclude them when one is selected.
      if (_filters.category != null) {
        if (isTransfer || item.moneyGroup != _filters.category) {
          return false;
        }
      }
      return true;
    }).toList();

    // Date Filter
    if (_selectedDateTime != null) {
      final selectedDateStr = DateFormat(
        'yyyy-MM-dd',
      ).format(_selectedDateTime!);
      filtered = filtered.where((item) {
        final date = item.date;
        return date != null && date.startsWith(selectedDateStr);
      }).toList();
    }

    // Search Filter
    if (query.isNotEmpty) {
      final locProvider = Provider.of<LocalizationProvider>(
        context,
        listen: false,
      );
      final loc = locProvider.loc;
      final groupProvider = Provider.of<GroupSettingsProvider>(
        context,
        listen: false,
      );
      filtered = filtered.where((item) {
        final name = getItemName(
          item,
          anonymousText: loc.anonymous,
        ).toLowerCase();
        final groupName =
            groupProvider.getGroupSettings(item.moneyGroup)?.groupName ?? '';
        return name.contains(query) || groupName.toLowerCase().contains(query);
      }).toList();
    }

    return filtered;
  }

  // ────────── Selection Toggle ──────────
  void _toggleSelection(int id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
        if (_selectedIds.isEmpty) {
          _isMultiSelectMode = false;
        }
      } else {
        _selectedIds.add(id);
        _isMultiSelectMode = true;
      }
    });
  }

  // ────────── Selection Clearing ──────────
  void _clearSelection() {
    setState(() {
      _selectedIds.clear();
      _isMultiSelectMode = false;
    });
  }

  // ────────── Selected Records Deletion ──────────
  Future<void> _deleteSelectedRecords() async {
    if (_selectedIds.isEmpty) return;

    final locProvider = Provider.of<LocalizationProvider>(
      context,
      listen: false,
    );
    final loc = locProvider.loc;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
          side: BorderSide(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        title: Text(loc.delete),
        content: Text('${loc.delete} ${_selectedIds.length} ${loc.records}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(loc.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(loc.delete, style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    // Execute deletion if confirmed
    if (confirmed == true && mounted) {
      setState(() => _deletingIds.addAll(_selectedIds));
      for (final id in _selectedIds) {
        await DatabaseHelper.instance.deleteData(id);
      }
      _deletingIds.clear();
      _clearSelection();
      await _loadData();
    }
  }

  // ────────── Single Record Deletion ──────────
  Future<void> _deleteRecord(MyData item) async {
    final loc = Provider.of<LocalizationProvider>(context, listen: false).loc;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
          side: BorderSide(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        title: Text(loc.confirmDelete),
        content: Text(
          '${loc.delete} ${getItemName(item, anonymousText: loc.anonymous)}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(loc.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(loc.delete, style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted && item.id != null) {
      setState(() => _deletingIds.add(item.id!));
      await DatabaseHelper.instance.deleteData(item.id!);
      _deletingIds.remove(item.id);
      await _loadData();
    }
  }

  // ────────── Record Row Builder ──────────
  Widget _buildRecordRow(MyData item, {bool showDateHeader = true}) {
    return RecordListItem(
      item: item,
      isMultiSelectMode: _isMultiSelectMode,
      isSelected: _selectedIds.contains(item.id ?? 0),
      isDelete: item.id != null && _deletingIds.contains(item.id),
      showDateHeader: showDateHeader,
      onTap: () {
        if (_isMultiSelectMode) _toggleSelection(item.id ?? 0);
      },
      onLongPress: () => _toggleSelection(item.id ?? 0),
      onEdit: item.moneyType == 'transfer'
          ? null
          : () {
              Navigator.of(context)
                  .push(
                    MaterialPageRoute(
                      builder: (context) => TransactionScreen(
                        kind: item.moneyType == 'income'
                            ? TransactionKind.income
                            : TransactionKind.expense,
                        existingItem: item,
                      ),
                    ),
                  )
                  .then((result) {
                    if (result == true) _loadData();
                  });
            },
      onDelete: () => _deleteRecord(item),
    );
  }

  // ────────── Search Bar ──────────
  Widget _buildSearchBar() {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final loc = Provider.of<LocalizationProvider>(context, listen: false).loc;

    return Container(
      height: 48.h,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(50.r),
        color: theme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // ────────── Search Icon ──────────
          Icon(Icons.search, size: 20.sp, color: theme.iconTheme.color),
          SizedBox(width: 8.w),

          // ────────── Search Input ──────────
          Expanded(
            child: TextField(
              controller: _searchController,
              style: textTheme.bodySmall?.copyWith(fontSize: 12.sp),
              decoration: InputDecoration(
                hintText: loc.search,
                hintStyle: textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                  fontSize: 12.sp,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),

          // ────────── Clear Search Button ──────────
          if (_searchController.text.isNotEmpty)
            GestureDetector(
              onTap: () {
                _searchController.clear();
                setState(() {});
              },
              child: Icon(
                Icons.close,
                size: 18.sp,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
              ),
            ),
        ],
      ),
    );
  }

  // ────────── Multi-select Bar ──────────
  Widget _buildMultiSelectBar() {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final loc = Provider.of<LocalizationProvider>(context, listen: false).loc;

    return Container(
      height: 48.h,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(50.r),
        color: theme.colorScheme.primary,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // ────────── Selected Count ──────────
          Text(
            '${_selectedIds.length} ${loc.selected}',
            style: textTheme.bodyMedium?.copyWith(
              color: theme.scaffoldBackgroundColor,
            ),
          ),
          const Spacer(),

          // ────────── Close Button ──────────
          InkWell(
            onTap: _clearSelection,
            borderRadius: BorderRadius.circular(20.r),
            child: Padding(
              padding: EdgeInsets.all(8.w),
              child: Icon(
                Icons.close,
                size: 20.sp,
                color: theme.scaffoldBackgroundColor,
              ),
            ),
          ),
          SizedBox(width: 8.w),

          // ────────── Delete Button ──────────
          InkWell(
            onTap: _deleteSelectedRecords,
            borderRadius: BorderRadius.circular(20.r),
            child: Padding(
              padding: EdgeInsets.all(8.w),
              child: Icon(Icons.delete, size: 20.sp, color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredTransactions;
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Consumer2<GroupSettingsProvider, LocalizationProvider>(
      builder: (context, groupProvider, locProvider, child) {
        final loc = locProvider.loc;
        return Scaffold(
          body: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ────────── Header ──────────
                  Container(
                    padding: EdgeInsets.fromLTRB(20.w, 40.h, 20.w, 16.h),
                    height: 120.h,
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
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          LucideIcons.layoutList,
                          size: 24.sp,
                          color: theme.colorScheme.onPrimary,
                        ),
                        SizedBox(width: 16.w),

                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              loc.record,
                              style: textTheme.bodyMedium?.copyWith(
                                fontSize: 16.sp,
                                color: theme.colorScheme.onPrimary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            Text(
                              loc.transactionHistory,
                              style: textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onPrimary.withValues(
                                  alpha: 0.8,
                                ),
                                fontSize: 12.sp,
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),

                        // ────────── Filter button ──────────
                        IconButton(
                          onPressed: () => showRecordFilterSheet(
                            context,
                            groups: groupProvider.groupSettings,
                            currentFilters: _filters,
                            onChanged: (filters) {
                              setState(() => _filters = filters);
                            },
                          ),
                          style: IconButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          icon: Icon(
                            !_filters.isAll
                                ? LucideIcons.filter
                                : LucideIcons.filterX,
                            size: 18.sp,
                            color: _filters.isAll
                                ? theme.colorScheme.onPrimary
                                : theme.colorScheme.primary,
                          ),
                        ),
                        SizedBox(width: 16.w),

                        // ────────── Date picker ──────────
                        IconButton(
                          onPressed: () => showSelectDateTime(
                            context: context,
                            initialDateTime: _selectedDateTime,
                            onDateTimeSelected: (dateTime) {
                              setState(() {
                                _selectedDateTime = dateTime;
                              });
                            },
                          ),
                          style: IconButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          icon: Icon(
                            LucideIcons.calendar,
                            size: 18.sp,
                            color: _selectedDateTime != null
                                ? theme.colorScheme.primary
                                : theme.colorScheme.onPrimary,
                          ),
                        ),

                        // ────────── Clear date filter ──────────
                        if (_selectedDateTime != null)
                          IconButton(
                            onPressed: () {
                              setState(() {
                                _selectedDateTime = null;
                              });
                            },
                            icon: Icon(
                              LucideIcons.x,
                              size: 18.sp,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                      ],
                    ),
                  ),
                  // ────────── Content ──────────
                  Expanded(
                    child: Transform.translate(
                      offset: Offset(0, -10.h),
                      child: Container(
                        width: double.infinity,
                        padding: EdgeInsets.fromLTRB(20.w, 40.h, 20.w, 80.h),
                        decoration: BoxDecoration(
                          color: theme.scaffoldBackgroundColor,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(14.r),
                            topRight: Radius.circular(14.r),
                          ),
                        ),
                        child: _isLoading
                            ? const Center(child: CircularProgressIndicator())
                            : _hasError
                            // ────────── Error State ──────────
                            ? Haserror(loadData: _loadData)
                            : filtered.isEmpty
                            // ────────── Empty State ──────────
                            ? Center(
                                child: Text(
                                  loc.noRecord,
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: theme.colorScheme.onSurface
                                        .withValues(alpha: 0.5),
                                  ),
                                ),
                              )
                            // ────────── Records List ──────────
                            : ListView.builder(
                                padding: EdgeInsets.zero,
                                itemCount: filtered.length,
                                itemBuilder: (context, index) {
                                  final showDateHeader =
                                      index == 0 ||
                                      filtered[index - 1].date !=
                                          filtered[index].date;
                                  return _buildRecordRow(
                                    filtered[index],
                                    showDateHeader: showDateHeader,
                                  );
                                },
                              ),
                      ),
                    ),
                  ),
                ],
              ),

              // ────────── Floating Search / Multi-select Bar ──────────
              Positioned(
                top: 90.h,
                left: 20.w,
                right: 20.w,
                child: _isMultiSelectMode
                    ? _buildMultiSelectBar()
                    : _buildSearchBar(),
              ),
            ],
          ),
        );
      },
    );
  }
}
