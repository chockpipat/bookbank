import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettingsProvider extends ChangeNotifier {
  static const _negativeAmountKey = 'negative_amount_enabled';

  bool _negativeAmountEnabled = false;

  bool get negativeAmountEnabled => _negativeAmountEnabled;

  AppSettingsProvider() {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    _negativeAmountEnabled = prefs.getBool(_negativeAmountKey) ?? false;
    notifyListeners();
  }

  Future<void> setNegativeAmountEnabled(bool value) async {
    if (_negativeAmountEnabled == value) return;
    _negativeAmountEnabled = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_negativeAmountKey, value);
  }
}
