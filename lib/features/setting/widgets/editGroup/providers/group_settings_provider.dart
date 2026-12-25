import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:tangrao/data/database.dart';
import 'package:tangrao/data/db_helper.dart';

class GroupSettingsProvider extends ChangeNotifier {
  List<GroupSettings> _groupSettings = [];
  bool _isLoading = false;

  List<GroupSettings> get groupSettings => _groupSettings;
  bool get isLoading => _isLoading;

  GroupSettingsProvider() {
    loadGroupSettings();
  }

  Future<void> loadGroupSettings() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      final settings = await DatabaseHelper.instance.getAllGroupSettings();
      _groupSettings = settings;
    } catch (e) {
      debugPrint('Error loading group settings: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  GroupSettings? getGroupSettings(String groupId) {
    try {
      return _groupSettings.firstWhere(
        (s) => s.groupId == groupId,
        orElse: () => GroupSettings(
          groupId: groupId,
          groupName: groupId,
          iconKey: 'lucide:tag',
          savingsGoalEnabled: false,
          savingsGoalAmount: 0,
        ),
      );
    } catch (e) {
      return null;
    }
  }

  /// Generate the next available group ID (Group1, Group2, ...)
  String _nextGroupId() {
    var max = 0;
    final pattern = RegExp(r'^Group(\d+)$');
    for (final s in _groupSettings) {
      final match = pattern.firstMatch(s.groupId);
      if (match != null) {
        final n = int.tryParse(match.group(1)!) ?? 0;
        if (n > max) max = n;
      }
    }
    return 'Group${max + 1}';
  }

  /// Add a new category group and refresh the list
  Future<GroupSettings?> addGroup({
    required String groupName,
    String? iconKey,
    String? imagePath,
    bool savingsGoalEnabled = false,
    double savingsGoalAmount = 0,
  }) async {
    try {
      final maxOrder = _groupSettings.fold<int>(
        0,
        (max, s) => s.sortOrder > max ? s.sortOrder : max,
      );
      final settings = GroupSettings(
        groupId: _nextGroupId(),
        groupName: groupName,
        iconKey: iconKey,
        imagePath: imagePath,
        savingsGoalEnabled: savingsGoalEnabled,
        savingsGoalAmount: savingsGoalAmount,
        sortOrder: maxOrder + 1,
      );
      await DatabaseHelper.instance.insertGroupSettings(settings);
      await loadGroupSettings();
      return getGroupSettings(settings.groupId);
    } catch (e) {
      debugPrint('Error adding group settings: $e');
      return null;
    }
  }

  Future<void> updateGroupSettings(GroupSettings settings) async {
    try {
      await DatabaseHelper.instance.updateGroupSettings(settings);
      await loadGroupSettings();
    } catch (e) {
      debugPrint('Error updating group settings: $e');
    }
  }

  /// Persist a manually reordered group list
  Future<void> reorderGroupSettings(List<GroupSettings> groups) async {
    try {
      _groupSettings = List.of(groups);
      notifyListeners();
      await DatabaseHelper.instance.updateGroupSettingsOrder(groups);
    } catch (e) {
      debugPrint('Error reordering group settings: $e');
      await loadGroupSettings();
    }
  }

  Future<void> deleteGroupSettings(GroupSettings settings) async {
    try {
      if (settings.id == null) return;
      await DatabaseHelper.instance.deleteGroupSettings(settings.id!);
      await _deleteUploadedImage(settings.imagePath);
      await loadGroupSettings();
    } catch (e) {
      debugPrint('Error deleting group settings: $e');
    }
  }

  /// Remove an uploaded group image file (bundled assets are left untouched).
  Future<void> _deleteUploadedImage(String? imagePath) async {
    if (imagePath == null || imagePath.isEmpty || imagePath.startsWith('assets/')) {
      return;
    }
    try {
      final file = File(imagePath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      debugPrint('Error deleting uploaded group image: $e');
    }
  }

  Future<void> refresh() async {
    await loadGroupSettings();
  }
}
