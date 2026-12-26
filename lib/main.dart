// ────────── Packages & Providers ──────────
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:provider/provider.dart';
import 'package:material_ui/material_ui.dart' as material_ui;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:tangrao/features/onboarding/providers/onboarding_provider.dart';
import 'package:tangrao/features/transaction/transaction_scan/providers/slip_scan_provider.dart';

// ────────── Theme & Localization ──────────
import 'package:tangrao/core/settings/app_settings_provider.dart';
import 'package:tangrao/core/theme/app_theme.dart';
import 'package:tangrao/core/localization/localization_provider.dart';

// ────────── Widgets ──────────
import 'package:tangrao/features/setting/widgets/editGroup/providers/group_settings_provider.dart';
import 'package:tangrao/features/setting/widgets/spending_limit/providers/spending_limit_provider.dart';
import 'package:tangrao/features/notebook/providers/note_provider.dart';
import 'package:tangrao/features/onboarding/onboarding_page_1.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  // initialize database factory for desktop platforms
  if (Platform.isLinux || Platform.isWindows || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MultiProvider(
          // ────────── Add more providers here ──────────
          providers: [
            ChangeNotifierProvider(create: (_) => GroupSettingsProvider()),
            ChangeNotifierProvider(create: (_) => ThemeProvider()),
            ChangeNotifierProvider(create: (_) => NoteProvider()),
            ChangeNotifierProvider(create: (_) => LocalizationProvider()),
            ChangeNotifierProvider(create: (_) => OnboardingProvider()),
            ChangeNotifierProvider(create: (_) => SlipScanProvider()),
            ChangeNotifierProvider(create: (_) => SpendingLimitProvider()),
            ChangeNotifierProvider(create: (_) => AppSettingsProvider()),
          ],

          // ────────── Theme Provider ──────────
          child: Consumer<ThemeProvider>(
            builder: (context, themeProvider, child) {
              return MaterialApp(
                debugShowCheckedModeBanner: false,
                theme: AppTheme.lightTheme,
                darkTheme: AppTheme.darkTheme,
                themeMode: themeProvider.isDarkMode
                    ? ThemeMode.dark
                    : ThemeMode.light,
                locale: context.watch<LocalizationProvider>().locale,
                localizationsDelegates:
                    material_ui.GlobalMaterialLocalizations.delegates,
                home: const OnboardingWrapper(),

                // ────────── Add responsive breakpoints ──────────
                builder: (context, widget) {
                  return ResponsiveBreakpoints.builder(
                    breakpoints: const [
                      Breakpoint(start: 0, end: 450, name: MOBILE),
                      Breakpoint(start: 451, end: 800, name: TABLET),
                      Breakpoint(start: 801, end: 1920, name: DESKTOP),
                      Breakpoint(start: 1921, end: double.infinity, name: '4K'),
                    ],
                    child: widget!,
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}
