import 'package:flutter/material.dart';
import 'package:tangrao/data/database.dart';
import 'package:tangrao/data/db_helper.dart';
import 'package:tangrao/core/localization/localization_provider.dart';

class NoteProvider extends ChangeNotifier {
  List<NoteModel> _notes = [];
  bool _isLoading = false;
  String _searchQuery = '';
  String _selectedCategory = 'All'; // Internal key for "All" category

  List<NoteModel> get notes => _notes;
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;

  // Get localized category names for display
  List<String> getCategories(LocalizationProvider loc) {
    return [
      loc.loc.categoryAll,
      loc.loc.categoryGeneral,
      loc.loc.categoryFinance,
      loc.loc.categoryGoals,
    ];
  }

  // Get internal category key from localized name
  String getCategoryKey(String localizedCategory, LocalizationProvider loc) {
    final categories = getCategories(loc);
    if (localizedCategory == categories[0]) return 'All';
    if (localizedCategory == categories[1]) return 'General';
    if (localizedCategory == categories[2]) return 'Finance';
    if (localizedCategory == categories[3]) return 'Goals';
    return localizedCategory; // fallback
  }

  /// Categories offered when creating/editing a note (no "All" entry).
  List<String> getNoteCategories(LocalizationProvider loc) {
    final l = loc.loc;
    return [l.categoryGeneral, l.categoryFinance, l.categoryGoals];
  }

  /// Maps a localized category name (or an already-internal key) to its
  /// internal key. Unknown values are returned unchanged.
  String noteCategoryKey(String value, LocalizationProvider loc) {
    final l = loc.loc;
    return switch (value) {
      _ when value == l.categoryGeneral || value == 'General' => 'General',
      _ when value == l.categoryFinance || value == 'Finance' => 'Finance',
      _ when value == l.categoryGoals || value == 'Goals' => 'Goals',
      _ when value == l.categoryFood || value == 'Food' => 'Food',
      _ when value == l.categoryTransport || value == 'Transport' =>
        'Transport',
      _ when value == l.categoryShopping || value == 'Shopping' => 'Shopping',
      _ when value == l.categoryEntertainment || value == 'Entertainment' =>
        'Entertainment',
      _ when value == l.categoryBills || value == 'Bills' => 'Bills',
      _ => value,
    };
  }

  /// Localized display label for an internal category key.
  /// Unknown keys fall back to the raw key.
  String noteCategoryLabel(String key, LocalizationProvider loc) {
    final l = loc.loc;
    return switch (key) {
      'General' => l.categoryGeneral,
      'Finance' => l.categoryFinance,
      'Goals' => l.categoryGoals,
      'Food' => l.categoryFood,
      'Transport' => l.categoryTransport,
      'Shopping' => l.categoryShopping,
      'Entertainment' => l.categoryEntertainment,
      'Bills' => l.categoryBills,
      _ => key,
    };
  }

  NoteProvider() {
    loadNotes();
  }

  /// โหลดข้อมูลบันทึกทั้งหมดจาก SQLite
  Future<void> loadNotes() async {
    _isLoading = true;
    notifyListeners();

    try {
      _notes = await DatabaseHelper.instance.getAllNotes();
    } catch (e) {
      debugPrint('Error loading notes: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// ค้นหาตามคำค้นและหมวดหมู่ (with localized categories)
  List<NoteModel> getFilteredNotesWithLocalization(LocalizationProvider loc) {
    // Convert selected localized category to internal key
    final selectedCategoryKey = getCategoryKey(_selectedCategory, loc);
    
    return _notes.where((note) {
      final matchesSearch =
          _searchQuery.isEmpty ||
          note.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          note.content.toLowerCase().contains(_searchQuery.toLowerCase());

      // Handle both internal keys and localized names in database
      final noteCategoryKey = getCategoryKey(note.category, loc);
      final matchesCategory =
          selectedCategoryKey == 'All' || noteCategoryKey == selectedCategoryKey;

      return matchesSearch && matchesCategory;
    }).toList();
  }

  /// เปลี่ยนคำค้นหา
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  /// เปลี่ยนหมวดหมู่ที่เลือก
  void setCategory(String category, [LocalizationProvider? loc]) {
    if (loc != null) {
      // Store the localized category name
      // _selectedCategory = category;
      _selectedCategory = getCategoryKey(category, loc);
    } else {
      // Store the internal key directly
      _selectedCategory = category;
    }
    notifyListeners();
  }

  /// เพิ่มบันทึกใหม่
  Future<bool> addNote({
    required String title,
    required String content,
    required int colorValue,
    required String date,
    String category = 'General',
  }) async {
    try {
      final note = NoteModel(
        title: title,
        content: content,
        colorValue: colorValue,
        date: date,
        category: category,
      );

      final id = await DatabaseHelper.instance.insertNote(note);
      if (id > 0) {
        await loadNotes();
        return true;
      }
    } catch (e) {
      debugPrint('Error adding note: $e');
    }
    return false;
  }

  /// แก้ไขบันทึก
  Future<bool> updateNote(NoteModel note) async {
    try {
      final result = await DatabaseHelper.instance.updateNote(note);
      if (result > 0) {
        await loadNotes();
        return true;
      }
    } catch (e) {
      debugPrint('Error updating note: $e');
    }
    return false;
  }

  /// ลบบันทึก
  Future<bool> deleteNote(int id) async {
    try {
      final result = await DatabaseHelper.instance.deleteNote(id);
      if (result > 0) {
        await loadNotes();
        return true;
      }
    } catch (e) {
      debugPrint('Error deleting note: $e');
    }
    return false;
  }

  /// สลับสถานะปักหมุด
  Future<void> togglePin(NoteModel note) async {
    if (note.id == null) return;
    try {
      final newPinStatus = !note.isPinned;
      await DatabaseHelper.instance.toggleNotePin(note.id!, newPinStatus);
      await loadNotes();
    } catch (e) {
      debugPrint('Error toggling pin: $e');
    }
  }
}