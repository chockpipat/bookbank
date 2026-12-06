import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import 'package:tangrao/Widgets/versionInfo.dart';
import 'package:tangrao/core/theme/app_theme.dart';
import 'package:tangrao/core/localization/localization_provider.dart';

class AboutSgreen extends StatelessWidget {
  const AboutSgreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = context.watch<LocalizationProvider>().loc;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: theme.colorScheme.surface,
        foregroundColor: theme.colorScheme.onSurface,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(LucideIcons.chevronLeft, size: 28.sp),
        ),
        title: Text(loc.about, style: TextStyle(fontSize: 14.sp)),
      ),
      body: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 30.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ────────── App Icon and Name ──────────
            Center(
              child: Column(
                children: [
                  Consumer<ThemeProvider>(
                    builder: (context, themeProvider, child) {
                      return Image.asset(
                        'lib/core/icons/tangrao_logo1.png',
                        width: 35.w,
                        height: 35.h,
                      );
                    },
                  ),
                  SizedBox(height: 12),

                  Text(
                    'Tangrao',
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  SizedBox(height: 4),

                  const VersionInfo(),
                ],
              ),
            ),
            SizedBox(height: 20),

            // ────────── Description ──────────
            Text(
              loc.appDescription,
              style: TextStyle(
                fontSize: 14.sp,
                color: theme.colorScheme.onSurface,
              ),
            ),
            SizedBox(height: 24),

            // ────────── Developer Info ──────────
            Text(
              loc.developer,
              style: TextStyle(
                fontSize: 12.sp,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 4),

            Text(
              'Chockpipat Kongdee',
              style: TextStyle(
                fontSize: 14.sp,
                color: theme.colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
