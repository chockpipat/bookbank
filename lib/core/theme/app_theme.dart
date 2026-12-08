import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ────────── Font Sizes ──────────

class AppSize {
  static const double xs = 11;
  static const double sm = 12;
  static const double base = 14;
  static const double xl = 18;
  static const double xxl = 22;

  // Aliases for backward compatibility
  static const double s = sm;
  static const double m = sm;
  static const double l = base;
}

class ThemeColors {
  static const Color mainColor = Color(0xFF0E4734);
  static const Color backgroundOnMainColor = Color(0xFF0E4734);
  static final Color subtitle = const Color(0xFFD9D9D9);
  static const Color cardLightTheme = Color(0xFFEBEBEB);
  static const Color cardDarkTheme = Color(0xFF202020);
}

class AppColors {
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color grey = Color(0xFFE5E5E5);
  static const Color darkGrey = Color(0xFF202020);
  static const Color charcoal = Color(0xFF151515);
  static const Color mediumGrey = Color(0xFF515151);
  static const Color background = Color.fromARGB(255, 236, 236, 236);
  static const Color card = Color(0xFF1E1E1E);
}

// ────────── Theme Provider ──────────

class ThemeProvider extends ChangeNotifier {
  static const String _themeKey = 'isDarkMode';
  bool _isDarkMode = false;

  bool get isDarkMode => _isDarkMode;

  ThemeProvider() {
    _loadThemePreference();
  }

  Future<void> _loadThemePreference() async {
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool(_themeKey) ?? false;
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_themeKey, _isDarkMode);
    notifyListeners();
  }
}

// ────────── Flutter ThemeData ──────────

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      // fontFamily: 'ADLaMDisplay',
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.white,
      colorScheme: ColorScheme.light(
        // ─── Surface / Card ───
        surface: ThemeColors.cardLightTheme, // พื้นหลังของ card && panel
        surfaceContainerHighest: AppColors.white,
        surfaceContainer: AppColors.grey,
        surfaceDim: AppColors.grey,
        surfaceBright: AppColors.white,

        // ─── Text & Icons ───
        onSurface: AppColors.black, // สีข้อความหลัก
        onSurfaceVariant: AppColors.mediumGrey,

        // ─── Primary (สีหลักของแอป) ───
        primary: ThemeColors.mainColor, // สีหลัก
        onPrimary: AppColors.white, // สีขาว ไม่เปลี่ยน
        primaryContainer: ThemeColors.backgroundOnMainColor,
        onPrimaryContainer: AppColors.white,

        // ─── Secondary (พื้นหลังปุ่ม menu / icon button) ───
        secondary: ThemeColors.cardLightTheme,
        onSecondary: AppColors.black,

        // ─── Border ───
        outlineVariant: ThemeColors.subtitle,
        outline: AppColors.black.withValues(alpha: 0.5),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      // fontFamily: 'ADLaMDisplay',
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.black,
      colorScheme: ColorScheme.dark(
        // ─── Surface / Card ───
        surface: ThemeColors.cardDarkTheme, // พื้นหลังของ card && panel
        surfaceContainerHighest: AppColors.charcoal,
        surfaceContainer: AppColors.card,
        surfaceDim: AppColors.mediumGrey, // background in card
        surfaceBright: AppColors.charcoal, // navigation bar

        // ─── Text & Icons ───
        onSurface: AppColors.white, // สีข้อความหลัก
        onSurfaceVariant: AppColors.grey,

        // ─── Primary (สีหลักของแอป) ───
        primary: ThemeColors.mainColor,
        onPrimary: AppColors.white,
        primaryContainer: ThemeColors.backgroundOnMainColor,
        onPrimaryContainer: AppColors.white,

        // ─── Secondary (พื้นหลังปุ่ม menu / icon button) ───
        secondary: ThemeColors.cardDarkTheme,
        onSecondary: AppColors.white,

        // ─── Border ───
        outlineVariant: const Color(0xFF333333), // border card
        outline: AppColors.mediumGrey, // line && description
      ),
    );
  }
}
