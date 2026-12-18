// ────────── Packages ──────────
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

// ────────── Widgets ──────────
import 'package:tangrao/features/setting/widgets/editGroup/providers/group_settings_provider.dart';
import 'package:tangrao/features/setting/widgets/editGroup/group_avatar.dart';
import 'package:tangrao/features/dashboard/widgets/dashboard.chart.dart';
import 'package:tangrao/features/dashboard/widgets/contribution_graph.dart';

// ────────── Database ──────────
import 'package:tangrao/utils/calculations.dart';
import 'package:tangrao/data/database.dart';
import 'package:tangrao/data/db_helper.dart';

// ────────── Theme & Localization ──────────
import 'package:tangrao/core/theme/app_theme.dart';
import 'package:tangrao/core/localization/localization_provider.dart';

class ChartScreen extends StatefulWidget {
  const ChartScreen({super.key});

  @override
  State<ChartScreen> createState() => _ChartScreenState();
}

class _ChartScreenState extends State<ChartScreen> {
  List<MyData> _transactions = [];

  // Total balance
  double _totalBalance = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  // Helper method to load data from database
  Future<void> _loadData() async {
    final data = await DatabaseHelper.instance.getAllData();
    if (!mounted) return;
    setState(() {
      _transactions = data;
      _calculateData();
    });
  }

  void _calculateData() {
    final calc = FinancialCalculations(_transactions);

    // Calculate total balance
    _totalBalance = calc.sumAll().toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Consumer2<GroupSettingsProvider, LocalizationProvider>(
      builder: (context, groupProvider, locProvider, child) {
        final groupSettings = groupProvider.groupSettings;
        final loc = locProvider.loc;

        // All category IDs: configured groups + any category used in transactions
        final categoryIds = <String>{
          ...groupSettings.map((g) => g.groupId),
          ..._transactions
              .where(
                (t) => t.moneyType != 'transfer' && t.moneyGroup.isNotEmpty,
              )
              .map((t) => t.moneyGroup),
        }.toList();

        final categoryIcons = <String, Widget>{};
        final categoryNames = <String, String>{};

        for (final id in categoryIds) {
          final settings = groupProvider.getGroupSettings(id);
          categoryIcons[id] = GroupAvatar(
            iconKey: settings?.iconKey,
            imagePath: settings?.imagePath,
            size: 20.sp,
            borderRadius: 6,
            iconColor: theme.colorScheme.primary,
          );
          categoryNames[id] = settings?.groupName ?? id;
        }

        return Scaffold(
          backgroundColor: theme.scaffoldBackgroundColor,
          body: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.vertical(
                        bottom: Radius.circular(24.r),
                      ),
                    ),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(20.w, 40.h, 20.w, 50.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ────────── Header ──────────
                          Row(
                            children: [
                              Icon(
                                LucideIcons.chartNoAxesCombined,
                                size: 24.sp,
                                color: theme.iconTheme.color,
                              ),
                              SizedBox(width: 16.w),

                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    loc.dashboard,
                                    style: textTheme.bodyLarge?.copyWith(
                                      fontSize: AppSize.l.sp,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),

                                  Text(
                                    loc.viewStats,
                                    style: textTheme.bodySmall?.copyWith(
                                      fontSize: AppSize.xs.sp,
                                      color: theme.colorScheme.onSurface
                                          .withValues(alpha: 0.5),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          SizedBox(height: 24.h),

                          // ────────── Total Balance ──────────
                          Center(
                            child: Column(
                              children: [
                                Text(
                                  loc.totalBalance,
                                  style: textTheme.bodyLarge?.copyWith(
                                    color: theme.colorScheme.onSurface
                                        .withValues(alpha: 0.5),
                                    fontSize: AppSize.xs.sp,
                                  ),
                                ),
                                Text(
                                  locProvider.formatAmount(_totalBalance),
                                  style: textTheme.bodyLarge?.copyWith(
                                    color: theme.colorScheme.onSurface,
                                    fontSize: AppSize.l.sp,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  Padding(
                    padding: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 24.h),
                    child: Column(
                      children: [
                        // ────────── Chart ──────────
                        DashboardChart(
                          transactions: _transactions,
                          categoryIcons: categoryIcons,
                          categoryNames: categoryNames,
                        ),
                        SizedBox(height: 24.h),

                        Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surface,
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(16.w),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ContributionGraph(transactions: _transactions),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
