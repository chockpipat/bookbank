import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import 'package:bookbank/core/localization/app_localizations.dart';
import 'package:bookbank/core/localization/localization_provider.dart';
import 'package:bookbank/data/database.dart';
import 'package:bookbank/features/transaction/transaction_scan/providers/slip_scan_provider.dart';

class TransactionScan extends StatelessWidget {
  const TransactionScan({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = context.read<LocalizationProvider>().loc;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 62.h,
        actionsPadding: EdgeInsets.symmetric(horizontal: 20.w),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            LucideIcons.chevronLeft,
            color: theme.colorScheme.onSurface,
            size: 28.sp,
          ),
        ),
        title: Text(
          loc.scanImages,
          style: TextStyle(color: theme.colorScheme.onSurface, fontSize: 14.sp),
        ),
        actions: [
          IconButton(
            onPressed: () => _showInfoDialog(context, loc.scanImagesInfo),
            icon: Icon(
              LucideIcons.info,
              color: theme.colorScheme.onSurface,
              size: 18.sp,
            ),
          ),
        ],
      ),
      body: Consumer<SlipScanProvider>(
        builder: (context, provider, _) {
          if (!provider.isSupported) {
            return _MessageBody(message: loc.scanUnsupported);
          }

          return Padding(
            padding: EdgeInsets.fromLTRB(20.w, 15.h, 20.w, 100.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        loc.scanAutoDetect,
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ),
                    Transform.scale(
                      scale: 0.6,
                      child: Switch(
                        value: provider.enabled,
                        onChanged: (value) => provider.setEnabled(value),
                        activeThumbColor: theme.colorScheme.onSurface
                            .withValues(alpha: 0.8),
                        inactiveTrackColor: theme.colorScheme.surface,
                        trackOutlineColor: WidgetStateProperty.all(
                          theme.colorScheme.onSurface,
                        ),
                        thumbColor: WidgetStateProperty.all(
                          theme.colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16.h),

                if (!provider.permissionGranted)
                  _PermissionCard(
                    message: loc.scanPermissionRequired,
                    buttonLabel: loc.grantPermission,
                    onPressed: provider.isScanning
                        ? null
                        : () => provider.scanNewImages(),
                  )
                else
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: provider.isScanning
                          ? null
                          : () => _scanNow(context, provider),
                      icon: provider.isScanning
                          ? SizedBox(
                              width: 16.w,
                              height: 16.h,
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                          : Icon(LucideIcons.scan, size: 18.sp),
                      label: Text(
                        provider.isScanning
                            ? loc.scanningInProgress
                            : loc.scanNow,
                        style: TextStyle(fontSize: 12.sp),
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: theme.colorScheme.onSurface,
                        foregroundColor: theme.colorScheme.surface,
                        minimumSize: Size(double.infinity, 48.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(7.r),
                        ),
                      ),
                    ),
                  ),

                if (provider.lastError != null) ...[
                  SizedBox(height: 12.h),
                  Text(
                    provider.lastError!,
                    style: TextStyle(color: Colors.red, fontSize: 12.sp),
                  ),
                ],

                SizedBox(height: 20.h),
                Row(
                  children: [
                    Text(
                      loc.items,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    const Spacer(),
                    FilterChip(
                      label: Text(
                        loc.showAll,
                        style: TextStyle(fontSize: 10.sp),
                      ),
                      selected: provider.showAllScans,
                      onSelected: (_) => provider.toggleShowAllScans(),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
                SizedBox(height: 8.h),

                Expanded(
                  child: provider.visibleScans.isEmpty
                      ? Center(
                          child: Text(
                            loc.noScansFound,
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: theme.colorScheme.outline,
                            ),
                          ),
                        )
                      : ListView.separated(
                          itemCount: provider.visibleScans.length,
                          separatorBuilder: (_, _) => SizedBox(height: 8.h),
                          itemBuilder: (context, index) {
                            final scan = provider.visibleScans[index];
                            return _SlipScanCard(
                              scan: scan,
                              isReference: provider.referenceScanId == scan.id,
                              onReview: () => _openReview(context, scan),
                              onRetry: () => provider.retryScan(scan),
                              onUseTemplate: () =>
                                  _toggleTemplate(context, provider, scan),
                              onDismiss: () async {
                                final previousStatus = scan.status;
                                await provider.dismissScan(scan);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(loc.scanDismissed),
                                      action: SnackBarAction(
                                        label: loc.undo,
                                        onPressed: () =>
                                            provider.restoreDismissedScan(
                                              scan,
                                              previousStatus,
                                            ),
                                      ),
                                    ),
                                  );
                                }
                              },
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _scanNow(BuildContext context, SlipScanProvider provider) async {
    final result = await provider.scanAllImages();
    if (!context.mounted) return;
    final loc = context.read<LocalizationProvider>().loc;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result.added > 0 ? loc.addedSuccess : loc.scanFinished),
      ),
    );
  }

  Future<void> _toggleTemplate(
    BuildContext context,
    SlipScanProvider provider,
    SlipScan scan,
  ) async {
    final loc = context.read<LocalizationProvider>().loc;
    try {
      if (provider.referenceScanId == scan.id) {
        await provider.clearReference();
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(loc.templateCleared)));
        }
      } else {
        await provider.setReference(scan);
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(loc.templateSet)));
        }
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(loc.loadFailed)));
      }
    }
  }

  Future<void> _openReview(BuildContext context, SlipScan scan) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => _ReviewSlipDialog(scan: scan),
    );
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.read<LocalizationProvider>().loc.addedSuccess),
        ),
      );
    }
  }

  void _showInfoDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          context.read<LocalizationProvider>().loc.scanImages,
          style: TextStyle(fontSize: 14.sp),
        ),
        content: Text(message, style: TextStyle(fontSize: 12.sp)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.read<LocalizationProvider>().loc.confirm),
          ),
        ],
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14.r),
        ),
      ),
    );
  }
}

class _MessageBody extends StatelessWidget {
  const _MessageBody({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Text(message, textAlign: TextAlign.center),
      ),
    );
  }
}

class _PermissionCard extends StatelessWidget {
  const _PermissionCard({
    required this.message,
    required this.buttonLabel,
    required this.onPressed,
  });

  final String message;
  final String buttonLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Column(
        children: [
          Icon(
            LucideIcons.image,
            size: 28.sp,
            color: theme.colorScheme.primary,
          ),
          SizedBox(height: 10.h),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.sp),
          ),
          SizedBox(height: 12.h),
          FilledButton(
            onPressed: onPressed,
            child: Text(buttonLabel, style: TextStyle(fontSize: 12.sp)),
          ),
        ],
      ),
    );
  }
}

class _SlipScanCard extends StatelessWidget {
  const _SlipScanCard({
    required this.scan,
    required this.isReference,
    required this.onReview,
    required this.onRetry,
    required this.onUseTemplate,
    required this.onDismiss,
  });

  final SlipScan scan;
  final bool isReference;
  final VoidCallback onReview;
  final VoidCallback onRetry;
  final VoidCallback onUseTemplate;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locProvider = context.watch<LocalizationProvider>();
    final loc = locProvider.loc;
    final parsedDate = DateTime.tryParse(scan.dateTime ?? '');
    final dateText = parsedDate == null
        ? '-'
        : DateFormat('dd/MM/yyyy HH:mm').format(parsedDate);

    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SlipThumbnail(path: scan.imagePath),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _StatusChip(label: _statusLabel(loc, scan.status)),
                    const Spacer(),
                    Text(
                      '${(scan.confidence * 100).round()}%',
                      style: TextStyle(
                        fontSize: 10.sp,
                        color: theme.colorScheme.outline,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                Text(
                  scan.amount == null
                      ? '-'
                      : locProvider.formatAmount(scan.amount!.toDouble()),
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  [
                    if (scan.direction == 'income') loc.income,
                    if (scan.direction == 'expense') loc.expense,
                    if (scan.bank != null && scan.bank!.isNotEmpty) scan.bank!,
                    dateText,
                  ].join(' • '),
                  style: TextStyle(
                    fontSize: 10.sp,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                if (scan.status == 'failed' && scan.error != null) ...[
                  SizedBox(height: 4.h),
                  Text(
                    scan.error!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 10.sp, color: Colors.red),
                  ),
                ],
                SizedBox(height: 10.h),
                Row(
                  children: [
                    if (scan.status == 'failed')
                      TextButton.icon(
                        onPressed: onRetry,
                        icon: Icon(LucideIcons.refreshCw, size: 14.sp),
                        label: Text(
                          loc.retry,
                          style: TextStyle(fontSize: 11.sp),
                        ),
                      ),
                    if (scan.status != 'failed')
                      FilledButton.tonal(
                        onPressed: onReview,
                        child: Text(
                          scan.status == 'confirmed'
                              ? loc.statusConfirmed
                              : loc.reviewSlip,
                          style: TextStyle(fontSize: 11.sp),
                        ),
                      ),
                    const Spacer(),
                    IconButton(
                      onPressed: onUseTemplate,
                      icon: Icon(
                        LucideIcons.scan,
                        size: 16.sp,
                        color: isReference
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                      tooltip: loc.useAsTemplate,
                    ),
                    IconButton(
                      onPressed: onDismiss,
                      icon: Icon(LucideIcons.x, size: 16.sp),
                      tooltip: loc.dismissScan,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _statusLabel(AppLocalizations loc, String status) {
    return switch (status) {
      'read' => loc.statusReview,
      'review' => loc.statusReview,
      'failed' => loc.statusFailed,
      'confirmed' => loc.statusConfirmed,
      'not_slip' => loc.statusNotSlip,
      _ => status,
    };
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: theme.colorScheme.onSurface.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(label, style: TextStyle(fontSize: 10.sp)),
    );
  }
}

class _SlipThumbnail extends StatelessWidget {
  const _SlipThumbnail({required this.path});

  final String? path;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filePath = path;
    return Container(
      width: 56.w,
      height: 56.h,
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.3),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: filePath == null || filePath.isEmpty
          ? Icon(LucideIcons.image, size: 22.sp)
          : Image.file(
              File(filePath),
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) =>
                  Icon(LucideIcons.imageOff, size: 22.sp),
            ),
    );
  }
}

class _ReviewSlipDialog extends StatefulWidget {
  const _ReviewSlipDialog({required this.scan});

  final SlipScan scan;

  @override
  State<_ReviewSlipDialog> createState() => _ReviewSlipDialogState();
}

class _ReviewSlipDialogState extends State<_ReviewSlipDialog> {
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;
  late String _direction;
  late DateTime _dateTime;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(
      text: widget.scan.amount?.toString() ?? '',
    );
    _noteController = TextEditingController();
    _direction = widget.scan.direction == 'income' ? 'income' : 'expense';
    _dateTime = DateTime.tryParse(widget.scan.dateTime ?? '') ?? DateTime.now();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = context.read<LocalizationProvider>().loc;
    final scan = widget.scan;

    return AlertDialog(
      title: Text(loc.reviewSlip, style: TextStyle(fontSize: 14.sp)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (scan.bank != null && scan.bank!.isNotEmpty)
              Text('${loc.bankDetected}: ${scan.bank}'),
            SizedBox(height: 12.h),
            TextField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: loc.amount,
                border: const OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 12.h),
            Text(loc.direction, style: TextStyle(fontSize: 12.sp)),
            SizedBox(height: 6.h),
            SegmentedButton<String>(
              segments: [
                ButtonSegment(value: 'income', label: Text(loc.income)),
                ButtonSegment(value: 'expense', label: Text(loc.expense)),
              ],
              selected: {_direction},
              onSelectionChanged: (selection) {
                setState(() => _direction = selection.first);
              },
            ),
            SizedBox(height: 12.h),
            OutlinedButton.icon(
              onPressed: _selectDateTime,
              icon: Icon(LucideIcons.calendar, size: 16.sp),
              label: Text(
                DateFormat('dd/MM/yyyy HH:mm').format(_dateTime),
                style: TextStyle(fontSize: 12.sp),
              ),
            ),
            SizedBox(height: 12.h),
            TextField(
              controller: _noteController,
              decoration: InputDecoration(
                labelText: loc.note,
                border: const OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              '${loc.confidence}: ${(scan.confidence * 100).round()}%',
              style: TextStyle(
                fontSize: 11.sp,
                color: theme.colorScheme.outline,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context, false),
          child: Text(loc.cancel),
        ),
        FilledButton(onPressed: _saving ? null : _save, child: Text(loc.save)),
      ],
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),
    );
  }

  Future<void> _selectDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _dateTime,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_dateTime),
    );
    if (time == null || !mounted) return;
    setState(() {
      _dateTime = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  Future<void> _save() async {
    final amount = num.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) return;

    setState(() => _saving = true);
    final provider = context.read<SlipScanProvider>();
    final transactionId = await provider.confirmScan(
      widget.scan,
      amount: amount,
      direction: _direction,
      dateTime: _dateTime,
      bank: widget.scan.bank,
      note: _noteController.text,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (transactionId != null) Navigator.pop(context, true);
  }
}
