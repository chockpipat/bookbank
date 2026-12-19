import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:tangrao/Widgets/popup_delete.dart';

import 'package:tangrao/core/localization/localization_provider.dart';
import 'package:tangrao/data/database.dart';
import 'package:tangrao/data/db_helper.dart';
import 'package:tangrao/features/setting/widgets/quick_note_icons.dart';

// ────────── Main Widget Class ──────────
class UrgentItemsManageScreen extends StatefulWidget {
  const UrgentItemsManageScreen({super.key});

  @override
  State<UrgentItemsManageScreen> createState() =>
      _UrgentItemsManageScreenState();
}

// ────────── Main State Class ──────────
class _UrgentItemsManageScreenState extends State<UrgentItemsManageScreen> {
  List<UrgentItem> _items = [];
  List<GroupSettings> _groups = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  // ────────── Load urgent items & categories ──────────
  Future<void> _loadData() async {
    try {
      final items = await DatabaseHelper.instance.getUrgentItems();
      final groups = await DatabaseHelper.instance.getAllGroupSettings();
      if (!mounted) return;
      setState(() {
        _items = items;
        _groups = groups;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  // ────────── Display helpers ──────────
  String _categoryName(UrgentItem item) {
    final loc = context.read<LocalizationProvider>().loc;
    if (item.category == 'CashBox') return loc.cashBox;
    for (final g in _groups) {
      if (g.groupId == item.category) return g.groupName;
    }
    return item.category;
  }

  // ────────── Get title lable ──────────
  String _titleOf(UrgentItem item) {
    if (item.note.isNotEmpty) return item.note;
    return _categoryName(item);
  }

  // ────────── Get type label ──────────
  String _typeLabel(UrgentItem item) {
    final loc = context.read<LocalizationProvider>().loc;
    return item.moneyType == 'income' ? loc.income : loc.expense;
  }

  // ────────── Get account label ──────────
  String _accountLabel(UrgentItem item) {
    final loc = context.read<LocalizationProvider>().loc;
    return item.account == 'cash' ? loc.cash : loc.bank;
  }

  // ────────── Get color for type ──────────
  Color _typeColor(UrgentItem item) {
    if (item.colorValue != null) return Color(item.colorValue!);
    return item.moneyType == 'income'
        ? Colors.green
        : const Color.fromARGB(255, 146, 41, 0);
  }

  // ────────── Get icon for type ──────────
  IconData _typeIcon(UrgentItem item) {
    return item.moneyType == 'income'
        ? LucideIcons.arrowDownToLine
        : LucideIcons.arrowUpFromLine;
  }

  // ────────── Show snackbar ──────────
  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError ? Colors.red : Colors.green,
        content: Text(message),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // ────────── Delete urgent item ──────────
  Future<void> _confirmDelete(UrgentItem item) async {
    final loc = context.read<LocalizationProvider>().loc;

    if (item.id == null) return;

    await DatabaseHelper.instance.deleteUrgentItem(item.id!);
    if (!mounted) return;
    _showSnackBar(loc.urgentItemDeleted);
    _loadData();
  }

  // ────────── Edit urgent item ──────────
  Future<void> _showEditDialog(UrgentItem item) async {
    final updated = await showDialog<bool>(
      context: context,
      builder: (dialogContext) =>
          _UrgentItemEditDialog(item: item, groups: _groups),
    );

    if (updated == true) {
      _loadData();
    }
  }

  // ────────── Build ──────────
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = context.read<LocalizationProvider>().loc;

    return Scaffold(
      // ────────── App Bar ──────────
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(LucideIcons.chevronLeft, size: 24.sp),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(loc.urgentItems, style: TextStyle(fontSize: 14.sp)),
      ),

      // ────────── Body ──────────
      body: _isLoading
          ? Center(
              child: CircularProgressIndicator(
                color: theme.colorScheme.primary,
              ),
            )
          : _items.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    LucideIcons.bookmark,
                    size: 40.sp,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                  ),
                  SizedBox(height: 12.h),

                  Text(
                    loc.noUrgentItems,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
            )
          : ReorderableListView.builder(
              buildDefaultDragHandles: false,
              padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 20.h),
              itemCount: _items.length,
              onReorderItem: _onReorder,
              itemBuilder: (context, index) {
                final item = _items[index];
                return _buildItemCard(item, index);
              },
            ),
    );
  }

  // ────────── Reorder items ──────────
  Future<void> _onReorder(int oldIndex, int newIndex) async {
    setState(() {
      final item = _items.removeAt(oldIndex);
      _items.insert(newIndex, item);
    });
    await DatabaseHelper.instance.updateUrgentItemsOrder(_items);
  }

  // ────────── Item Card ──────────
  Widget _buildItemCard(UrgentItem item, int index) {
    final theme = Theme.of(context);
    final locProvider = context.read<LocalizationProvider>();
    final loc = locProvider.loc;
    final color = _typeColor(item);

    return Container(
      key: ValueKey(item.id),
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Row(
        children: [
          // ────────── Drag handle ──────────
          ReorderableDragStartListener(
            index: index,
            child: Padding(
              padding: EdgeInsets.only(right: 8.w),
              child: Icon(
                LucideIcons.gripVertical,
                size: 20.sp,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
              ),
            ),
          ),

          // ────────── Type icon ──────────
          Container(
            width: 40.w,
            height: 40.h,
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(7.r),
            ),
            child:
                buildQuickNoteIcon(
                  item.icon,
                  size: 20.sp,
                  color: Colors.white,
                ) ??
                Icon(_typeIcon(item), color: Colors.white, size: 20.sp),
          ),
          SizedBox(width: 12.w),

          // ────────── Title & details ──────────
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      _titleOf(item),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    SizedBox(width: 12.w),

                    Text(
                      '${item.moneyType == 'income' ? '' : '-'}${locProvider.formatAmount(item.amount.toDouble())}',
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 4.h),

                Text(
                  '${_typeLabel(item)} • ${_accountLabel(item)} • ${_categoryName(item)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 8.w),

          // Edit button
          IconButton(
            onPressed: () => _showEditDialog(item),
            icon: Icon(LucideIcons.pencil, size: 18.sp),
            color: theme.colorScheme.onSurface,
            tooltip: loc.edit,
          ),

          // Delete button
          IconButton(
            onPressed: () => showDialog(
              context: context,
              builder: (context) => PopupDelete(
                title: loc.confirmDelete,
                content: loc.confirmDeleteUrgent,
                onPressed: () {
                  Navigator.of(context).pop();
                  _confirmDelete(item);
                },
              ),
            ),
            icon: Icon(LucideIcons.trash2, size: 18.sp),
            color: Colors.red,
            tooltip: loc.delete,
          ),
        ],
      ),
    );
  }
}

// ────────── Edit Dialog ──────────
class _UrgentItemEditDialog extends StatefulWidget {
  final UrgentItem item;
  final List<GroupSettings> groups;

  const _UrgentItemEditDialog({required this.item, required this.groups});

  @override
  State<_UrgentItemEditDialog> createState() => _UrgentItemEditDialogState();
}

class _UrgentItemEditDialogState extends State<_UrgentItemEditDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;
  late String _account;
  late String _moneyType;
  late String _category;
  String? _iconKey;
  Color? _selectedColor;
  bool _saving = false;

  // ────────── Color palette (same set as group edit) ──────────
  static const List<Color> _palette = [
    Color.fromARGB(255, 0, 77, 140),
    Color.fromARGB(255, 0, 121, 4),
    Color.fromARGB(255, 117, 0, 138),
    Color.fromARGB(255, 130, 0, 43),
    Color.fromARGB(255, 151, 68, 0),
    Color.fromARGB(255, 0, 79, 22),
    Color.fromARGB(255, 148, 146, 0),
  ];

  Color get _typeColor => widget.item.moneyType == 'income'
      ? Colors.green
      : const Color.fromARGB(255, 146, 41, 0);

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(
      text: widget.item.amount.toString(),
    );
    _noteController = TextEditingController(text: widget.item.note);
    _account = widget.item.account;
    _moneyType = widget.item.moneyType;
    _category = widget.item.category;
    _iconKey = widget.item.icon;
    _selectedColor = widget.item.colorValue != null
        ? Color(widget.item.colorValue!)
        : null;

    // Default icon follows the quick note's icon
    if (_iconKey == null) {
      DatabaseHelper.instance.getQuickNoteIcon(widget.item.note).then((key) {
        if (!mounted || _iconKey != null) return;
        setState(() => _iconKey = key);
      });
    }
  }

  // ────────── Pick icon ──────────
  Future<void> _pickIcon() async {
    final key = await showQuickNoteIconPicker(context);
    if (key != null && mounted) {
      setState(() => _iconKey = key);
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  // ────────── Category label ──────────
  String _categoryLabel(String categoryId) {
    final loc = context.read<LocalizationProvider>().loc;
    if (categoryId == 'CashBox') return loc.cashBox;
    for (final g in widget.groups) {
      if (g.groupId == categoryId) return g.groupName;
    }
    return categoryId;
  }

  // ────────── Save ──────────
  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final amount = num.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) return;

    setState(() => _saving = true);

    final note = _noteController.text.trim();

    final updated = UrgentItem(
      id: widget.item.id,
      note: note,
      amount: amount,
      account: _account,
      moneyType: _moneyType,
      category: _category,
      icon: _iconKey,
      colorValue: _selectedColor?.toARGB32() ?? widget.item.colorValue,
      createdAt: widget.item.createdAt,
      sortOrder: widget.item.sortOrder,
    );

    await DatabaseHelper.instance.updateUrgentItem(updated);
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = context.read<LocalizationProvider>().loc;

    // Ensure the current category is selectable even if its group was deleted
    final categoryIds = <String>['CashBox'];
    for (final g in widget.groups) {
      categoryIds.add(g.groupId);
    }

    if (!categoryIds.contains(_category)) {
      categoryIds.add(_category);
    }

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),
      title: Text(loc.editUrgentItem),
      content: SizedBox(
        width: double.maxFinite,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ────────── Amount ──────────
                TextFormField(
                  controller: _amountController,
                  style: TextStyle(fontSize: 12.sp),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: loc.amount,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(7.r),
                    ),
                  ),
                  validator: (value) {
                    final amount = num.tryParse(value?.trim() ?? '');
                    if (amount == null || amount <= 0) {
                      return loc.pleaseEnterAmount;
                    }
                    return null;
                  },
                ),
                SizedBox(height: 12.h),

                // ────────── Note ──────────
                TextFormField(
                  controller: _noteController,
                  style: TextStyle(fontSize: 12.sp),
                  decoration: InputDecoration(
                    labelText: loc.note,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                ),
                SizedBox(height: 12.h),

                // ────────── Money position (account) ──────────
                DropdownButtonFormField<String>(
                  initialValue: _account,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: theme.colorScheme.onSurface,
                  ),
                  decoration: InputDecoration(
                    labelText: loc.moneyPosition,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                  items: [
                    DropdownMenuItem(value: 'bank', child: Text(loc.bank)),
                    DropdownMenuItem(value: 'cash', child: Text(loc.cash)),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => _account = value);
                  },
                ),
                SizedBox(height: 12.h),

                // ────────── Income / Expense ──────────
                DropdownButtonFormField<String>(
                  initialValue: _moneyType,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: theme.colorScheme.onSurface,
                  ),
                  decoration: InputDecoration(
                    labelText: loc.type,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                  items: [
                    DropdownMenuItem(value: 'income', child: Text(loc.income)),
                    DropdownMenuItem(
                      value: 'expense',
                      child: Text(loc.expense),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => _moneyType = value);
                  },
                ),
                SizedBox(height: 12.h),

                // ────────── Category ──────────
                DropdownButtonFormField<String>(
                  initialValue: _category,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: theme.colorScheme.onSurface,
                  ),
                  decoration: InputDecoration(
                    labelText: loc.category,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                  items: categoryIds
                      .map(
                        (id) => DropdownMenuItem(
                          value: id,
                          child: Text(
                            _categoryLabel(id),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) setState(() => _category = value);
                  },
                ),
                SizedBox(height: 16.h),

                // ────────── Icon ──────────
                Text(loc.icon, style: TextStyle(fontSize: 12.sp)),
                SizedBox(height: 8.h),

                Builder(
                  builder: (context) {
                    final currentColor = _selectedColor ?? _typeColor;
                    return InkWell(
                      onTap: _pickIcon,
                      borderRadius: BorderRadius.circular(10.r),
                      child: Container(
                        width: 44.w,
                        height: 44.h,
                        padding: EdgeInsets.all(8.w),
                        decoration: BoxDecoration(
                          color: currentColor,
                          borderRadius: BorderRadius.circular(7.r),
                        ),
                        child:
                            buildQuickNoteIcon(
                              _iconKey,
                              size: 22.sp,
                              color: Colors.white,
                            ) ??
                            Icon(
                              _moneyType == 'income'
                                  ? LucideIcons.arrowDownToLine
                                  : LucideIcons.arrowUpFromLine,
                              size: 22.sp,
                              color: Colors.white,
                            ),
                      ),
                    );
                  },
                ),
                SizedBox(height: 12.h),

                // ────────── Color ──────────
                Text(loc.color, style: TextStyle(fontSize: 12.sp)),
                SizedBox(height: 8.h),

                SizedBox(
                  height: 35.h,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _palette.length,
                    itemBuilder: (context, index) {
                      final color = _palette[index];
                      final isSelected =
                          color.toARGB32() ==
                          (_selectedColor ?? _typeColor).toARGB32();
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
      ),

      actions: [
        SizedBox(
          width: 80.w,
          height: 50.h,
          child: TextButton(
            onPressed: _saving ? null : () => Navigator.pop(context, false),
            child: Text(loc.cancel, style: TextStyle(fontSize: 12.sp)),
          ),
        ),

        SizedBox(
          width: 100.w,
          height: 50.h,
          child: FilledButton(
            onPressed: _saving ? null : _save,
            style: FilledButton.styleFrom(
              backgroundColor: theme.colorScheme.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(7.r),
              ),
            ),
            child: _saving
                ? SizedBox(
                    width: 16.w,
                    height: 16.h,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: theme.colorScheme.onPrimary,
                    ),
                  )
                : Text(loc.save, style: TextStyle(fontSize: 12.sp)),
          ),
        ),
      ],
    );
  }
}
