// ────────── Packages & Providers ──────────
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:tangrao/features/setting/widgets/editGroup/providers/group_settings_provider.dart';
import 'package:tangrao/features/setting/widgets/privacy_policy_dialog.dart';
import 'package:tangrao/features/notebook/providers/note_provider.dart';
import 'package:tangrao/core/settings/app_settings_provider.dart';

// ────────── Widgets ──────────
import 'package:tangrao/features/setting/widgets/about_sgreen.dart';
import 'package:tangrao/features/setting/widgets/editGroup/edit_group_screen.dart';
import 'package:tangrao/features/setting/widgets/manage_notes_screen.dart';
import 'package:tangrao/features/setting/widgets/currency_setting_screen.dart';
import 'package:tangrao/features/setting/widgets/language_setting_screen.dart';
import 'package:tangrao/features/transaction/transaction_scan/providers/slip_scan_provider.dart';
import 'package:tangrao/features/setting/widgets/spending_limit/spending_limit_screen.dart';

// ────────── Theme & Localization ──────────
import 'package:tangrao/core/localization/localization_provider.dart';
import 'package:tangrao/core/theme/app_theme.dart';

import 'package:tangrao/data/db_helper.dart';

class SettingScreen extends StatefulWidget {
  const SettingScreen({super.key});

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

// ────────── Setting Menu Item ──────────
class SettingMenuItem {
  final String title;
  final IconData icon;
  final VoidCallback? onTap;
  final ValueChanged<bool>? onSwitchChanged;
  bool switchValue = false;
  String? showData;
  bool segmentedButton = false;
  ValueChanged<String>? onSegmentedChanged;
  bool offChevronRight = false;

  SettingMenuItem({
    required this.title,
    required this.icon,
    this.onTap,
    this.onSwitchChanged,
    this.switchValue = false,
    this.showData,
    this.segmentedButton = false,
    this.onSegmentedChanged,
    this.offChevronRight = false,
  });

  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = context.read<LocalizationProvider>().loc;

    return onSwitchChanged != null
        ? Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Row(
              children: [
                Icon(icon, size: 16.sp, color: theme.colorScheme.onSurface),
                SizedBox(width: 12.w),

                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                Spacer(),

                if (!segmentedButton)
                  Transform.scale(
                    scale: 0.6,
                    child: Switch(
                      value: switchValue,
                      onChanged: onSwitchChanged,
                      activeThumbColor: theme.colorScheme.primary,
                    ),
                  ),

                if (segmentedButton)
                  _SettingSegmentedButton(onChanged: onSegmentedChanged),
              ],
            ),
          )
        : Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: InkWell(
              onTap: onTap,
              child: Row(
                children: [
                  Icon(
                    icon,
                    size: 16.sp,
                    color: title == loc.deleteData
                        ? Colors.red
                        : theme.colorScheme.onSurface,
                  ),
                  SizedBox(width: 12.w),

                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: title == loc.deleteData
                          ? Colors.red
                          : theme.colorScheme.onSurface,
                    ),
                  ),
                  Spacer(),

                  if (showData != null)
                    Text(
                      showData!,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: theme.colorScheme.outline,
                      ),
                    ),
                  SizedBox(width: 8.w),

                  if (!offChevronRight)
                    Icon(
                      Icons.chevron_right,
                      size: 18.sp,
                      color: theme.colorScheme.outline,
                    ),
                ],
              ),
            ),
          );
  }
}

// ────────── Backing Classes ──────────
class SettingBackingClasses {
  static Widget settingMenuItem({
    required BuildContext context,
    required String title,
    required Widget? child,
  }) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontSize: 14.sp,
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.onSurface,
          ),
        ),
        SizedBox(height: 8.h),

        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(vertical: 8.h),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: child ?? const SizedBox.shrink(),
        ),
      ],
    );
  }
}

// ────────── Segmented Button ──────────
class _SettingSegmentedButton extends StatefulWidget {
  const _SettingSegmentedButton({this.onChanged});

  final ValueChanged<String>? onChanged;

  @override
  State<_SettingSegmentedButton> createState() =>
      _SettingSegmentedButtonState();
}

class _SettingSegmentedButtonState extends State<_SettingSegmentedButton> {
  String _selected = 'off';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = context.read<LocalizationProvider>().loc;

    return SegmentedButton<String>(
      segments: [
        ButtonSegment(value: 'all', label: Text(loc.all)),
        ButtonSegment(value: 'pin', label: Text(loc.pin)),
        ButtonSegment(value: 'off', label: Text(loc.off)),
      ],
      selected: {_selected},
      showSelectedIcon: false,
      onSelectionChanged: (selection) {
        setState(() => _selected = selection.first);
        widget.onChanged?.call(_selected);
      },
      style: ButtonStyle(
        visualDensity: VisualDensity.compact,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        textStyle: WidgetStatePropertyAll(
          TextStyle(fontSize: 12.sp, color: theme.colorScheme.onSurface),
        ),
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? theme.colorScheme.primary
              : theme.colorScheme.surface,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? theme.colorScheme.onPrimary
              : theme.colorScheme.onSurface,
        ),
      ),
    );
  }
}

// ────────── Screen State ──────────
class _SettingScreenState extends State<SettingScreen> {
  int _quickNotesCount = 0;

  @override
  void initState() {
    super.initState();
    _loadQuickNotesCount();
  }

  Future<void> _loadQuickNotesCount() async {
    final notes = await DatabaseHelper.instance.getQuickNotes();
    if (mounted) {
      setState(() => _quickNotesCount = notes.length);
    }
  }

  // ────────── Export all transactions to a CSV file ──────────
  Future<void> _exportData() async {
    final loc = context.read<LocalizationProvider>().loc;
    try {
      final rows = await DatabaseHelper.instance.getAllData();
      String cell(String? value) =>
          '"${(value ?? '').replaceAll('"', '""').replaceAll('\n', ' ')}"';

      final buffer = StringBuffer()
        ..writeln(
          'id,date,title,type,position,group,amount,source,occurredAt',
        );
      for (final t in rows) {
        buffer.writeln(
          [
            t.id ?? '',
            cell(t.date),
            cell(t.title),
            cell(t.moneyType),
            cell(t.moneyList),
            cell(t.moneyGroup),
            t.amount,
            cell(t.source),
            cell(t.occurredAt),
          ].join(','),
        );
      }

      final dir = await getApplicationDocumentsDirectory();
      final exportDir = Directory('${dir.path}/exports');
      if (!await exportDir.exists()) {
        await exportDir.create(recursive: true);
      }
      final file = File(
        '${exportDir.path}/transactions_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.csv',
      );
      await file.writeAsString(buffer.toString());

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(loc.exportDataSuccessAt(file.path))),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(loc.exportFailed)));
    }
  }

  // ────────── Delete all local data after confirmation ──────────
  Future<void> _deleteAllData() async {
    final loc = context.read<LocalizationProvider>().loc;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(loc.deleteData),
        content: Text(loc.confirmDeleteAllData),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(loc.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(loc.confirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    await DatabaseHelper.instance.clearAllData();
    if (!mounted) return;

    final groupProvider = context.read<GroupSettingsProvider>();
    final noteProvider = context.read<NoteProvider>();
    final scanProvider = context.read<SlipScanProvider>();
    await groupProvider.refresh();
    await noteProvider.loadNotes();
    await scanProvider.loadScans();
    _loadQuickNotesCount();

    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(loc.dataDeleted)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locProvider = context.watch<LocalizationProvider>();
    final loc = locProvider.loc;

    return Scaffold(
      body: Padding(
        padding: EdgeInsets.fromLTRB(20.w, 40.h, 20.w, 70.h),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ────────── Header ──────────
              Row(
                children: [
                  Icon(
                    LucideIcons.settings,
                    size: 24.sp,
                    color: theme.colorScheme.onSurface,
                  ),
                  SizedBox(width: 12.w),

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        loc.settings,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontSize: AppSize.l.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      Text(
                        loc.settingsSubtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: AppSize.xs.sp,
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: 20.h),

              // ────────── General Settings ──────────
              SettingBackingClasses.settingMenuItem(
                context: context,
                title: loc.generalSettings,
                child: Column(
                  children: [
                    SettingMenuItem(
                      title: loc.editGroup,
                      icon: LucideIcons.folderEdit,
                      showData:
                          '${context.watch<GroupSettingsProvider>().groupSettings.length}',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const EditGroupSgreen(),
                          ),
                        );
                      },
                    ).build(context),

                    SettingMenuItem(
                      title: loc.darkTheme,
                      icon: LucideIcons.moon,
                      onTap: () {},
                      switchValue: context.watch<ThemeProvider>().isDarkMode,
                      onSwitchChanged: (_) =>
                          context.read<ThemeProvider>().toggleTheme(),
                    ).build(context),

                    SettingMenuItem(
                      title: loc.changeLanguage,
                      icon: LucideIcons.globe,
                      showData: locProvider.language.label,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const LanguageSettingScreen(),
                          ),
                        );
                      },
                    ).build(context),

                    SettingMenuItem(
                      title: loc.changeCurrency,
                      icon: LucideIcons.circleDollarSign,
                      showData: locProvider.currency.code,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const CurrencySettingScreen(),
                          ),
                        );
                      },
                    ).build(context),

                    SettingMenuItem(
                      title: loc.manageNotes,
                      icon: LucideIcons.bookOpen,
                      showData: '$_quickNotesCount',
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ManageNotesScreen(),
                          ),
                        );
                        _loadQuickNotesCount();
                      },
                    ).build(context),
                  ],
                ),
              ),
              SizedBox(height: 20.h),

              // ────────── Advanced settings ──────────
              SettingBackingClasses.settingMenuItem(
                context: context,
                title: loc.advancedSettings,
                child: Column(
                  children: [
                    SettingMenuItem(
                      title: loc.negativeAmount,
                      icon: LucideIcons.banknoteX,
                      switchValue: context
                          .watch<AppSettingsProvider>()
                          .negativeAmountEnabled,
                      onSwitchChanged: (value) => context
                          .read<AppSettingsProvider>()
                          .setNegativeAmountEnabled(value),
                    ).build(context),

                    SettingMenuItem(
                      title: loc.scanAutoSlip,
                      icon: LucideIcons.scan,
                      switchValue: context.watch<SlipScanProvider>().enabled,
                      onSwitchChanged: (value) =>
                          context.read<SlipScanProvider>().setEnabled(value),
                    ).build(context),

                    SettingMenuItem(
                      title: loc.setSpendingLimits,
                      icon: LucideIcons.currency,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SpendingLimitScreen(),
                          ),
                        );
                      },
                    ).build(context),
                  ],
                ),
              ),
              SizedBox(height: 20.h),

              // ────────── Additional Settings ──────────
              SettingBackingClasses.settingMenuItem(
                context: context,
                title: loc.additionalSettings,
                child: Column(
                  children: [
                    SettingMenuItem(
                      title: loc.about,
                      icon: LucideIcons.info,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const AboutSgreen(),
                          ),
                        );
                      },
                    ).build(context),

                    SettingMenuItem(
                      title: loc.privacyPolicy,
                      icon: LucideIcons.fileText,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const PrivacyPolicyDialog(),
                          ),
                        );
                      },
                    ).build(context),

                    const Divider(color: Colors.grey),

                    SettingMenuItem(
                      title: '${loc.downloadData} (.csv)',
                      icon: LucideIcons.download,
                      offChevronRight: true,
                      onTap: _exportData,
                    ).build(context),

                    SettingMenuItem(
                      title: loc.deleteData,
                      icon: LucideIcons.trash,
                      offChevronRight: true,
                      onTap: _deleteAllData,
                    ).build(context),
                  ],
                ),
              ),
              SizedBox(height: 100.h),
            ],
          ),
        ),
      ),
    );
  }
}
