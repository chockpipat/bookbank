// ────────── Packages & Providers ──────────
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

// ────────── localization && Theme ──────────
import 'package:tangrao/core/localization/localization_provider.dart';
import 'package:tangrao/core/theme/app_theme.dart';

// ────────── Widget ──────────
import 'package:tangrao/features/home/widgets/notifications.dart';

class Header extends StatelessWidget {
  const Header({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Consumer<LocalizationProvider>(
      builder: (context, locProvider, child) {
        final loc = locProvider.loc;

        return Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // ────────── App name and logo ──────────
                Row(
                  children: [
                    Image.asset(
                      'lib/core/icons/tangrao_logo1.png',
                      width: 35.w,
                      height: 35.h,
                    ),
                    SizedBox(width: 8.w),

                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Tangrao',
                          style: TextStyle(
                            color: theme.colorScheme.onPrimary,
                            fontWeight: FontWeight.bold,
                            fontSize: 20.sp,
                          ),
                        ),

                        Text(
                          loc.headerDescription,
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: ThemeColors.subtitle,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                // ────────── warn button ──────────
                IconButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const Notifications(),
                      ),
                    );
                  },
                  style: IconButton.styleFrom(
                    backgroundColor: theme.colorScheme.secondary,
                  ),
                  icon: Icon(LucideIcons.bell, size: 18.sp),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
