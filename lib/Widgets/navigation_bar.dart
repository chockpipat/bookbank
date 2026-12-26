// ────────── Package Imports ──────────
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:tangrao/core/localization/localization_provider.dart';

// ────────── Widgets ──────────
import 'package:tangrao/features/home/home_screen.dart';
import 'package:tangrao/features/dashboard/dashboard_screen.dart';
import 'package:tangrao/features/records/record_screen.dart';
import 'package:tangrao/features/notebook/notebook_screen.dart';
import 'package:tangrao/features/setting/setting_screen.dart';

// ────────── Stateful Widget ──────────
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

// ────────── State Management ──────────
class _HomePageState extends State<HomePage> {
  int currentIndex = 0;
  final Key _homeKey = UniqueKey();
  final Key _recordKey = UniqueKey();

  // Pages to navigate
  List<Widget> get pages => [
    HomeScreen(key: _homeKey),
    RecordScreen(key: _recordKey),
    const ChartScreen(),
    const NoteBookScreen(),
    const SettingScreen(),
  ];

  // ────────── Build navigation item ──────────
  Widget _buildNavItem(int index, IconData icon, String label) {
    bool isSelected = currentIndex == index;
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: () {
        setState(() {
          currentIndex = index;
        });
      },

      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 50.w,
        height: 50.h,
        decoration: BoxDecoration(
          color: isSelected
              ? theme.colorScheme.primary.withValues(alpha: 0.2)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icons
            Icon(
              icon,
              color: isSelected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.outline,
              size: 18.sp,
            ),
            SizedBox(height: 2.h),

            // label
            Text(
              label,
              style: TextStyle(
                color: isSelected
                    ? theme.colorScheme.primary
                    : theme.colorScheme.outline,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                fontSize: 10.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ────────── Build the navigation bar ──────────
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locProvider = Provider.of<LocalizationProvider>(context);
    final loc = locProvider.loc;

    return Scaffold(
      extendBody: true,
      // IndexedStack keeps every tab alive so switching tabs does not
      // rebuild screens or refetch their data.
      body: IndexedStack(index: currentIndex, children: pages),
      bottomNavigationBar: SafeArea(
        child: SizedBox(
          height: 80.h,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Black bar
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  height: 65.h,
                  padding: EdgeInsets.only(top: 6.h),
                  decoration: BoxDecoration(
                    color: theme.scaffoldBackgroundColor,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(14.r),
                      topRight: Radius.circular(14.r),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: theme.colorScheme.shadow.withValues(alpha: 0.2),
                        blurRadius: 10.r,
                        offset: Offset(0, -2.h),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildNavItem(0, LucideIcons.layoutDashboard, loc.home),
                      _buildNavItem(1, LucideIcons.layoutList, loc.record),
                      _buildNavItem(
                        2,
                        LucideIcons.chartNoAxesCombined,
                        loc.charts,
                      ),
                      _buildNavItem(3, LucideIcons.notepadText, loc.notes),
                      _buildNavItem(4, LucideIcons.settings, loc.settings),
                    ],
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
