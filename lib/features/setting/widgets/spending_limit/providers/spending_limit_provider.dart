import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SpendingLimitProvider extends ChangeNotifier {
  static const String cashBoxCategoryId = 'CashBox';

  static const _enabledKey = 'spending_limit_enabled';
  static const _categoryKey = 'spending_limit_category';

  bool _enabled = false;
  String _categoryId = cashBoxCategoryId;

  bool get enabled => _enabled;
  String get categoryId => _categoryId;

  SpendingLimitProvider() {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    _enabled = prefs.getBool(_enabledKey) ?? false;
    _categoryId = prefs.getString(_categoryKey) ?? cashBoxCategoryId;
    notifyListeners();
  }

  Future<void> setEnabled(bool value) async {
    if (_enabled == value) return;
    _enabled = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_enabledKey, value);
  }

  Future<void> setCategory(String categoryId) async {
    if (_categoryId == categoryId) return;
    _categoryId = categoryId;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_categoryKey, categoryId);
  }
}
