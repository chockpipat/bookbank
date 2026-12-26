import 'dart:async';

import 'package:flutter/material.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'package:tangrao/data/database.dart';

/// SQLite database helper for CRUD operations
class DatabaseHelper {
  DatabaseHelper._privateConstructor();

  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  static Database? _database;

  /// Open database and cache instance for reuse
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  // ────────── Database Initialization ──────────

  /// Create database file and initialize tables
  Future<Database> _initDatabase() async {
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, 'Mydatabase.db');

    return await openDatabase(
      path,
      version: 15,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  // ────────── Database Creation ──────────

  /// Create tables in database
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE transactions(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        amount REAL NOT NULL,
        moneyList TEXT NOT NULL,
        moneyType TEXT NOT NULL,
        moneyGroup TEXT NOT NULL,
        date TEXT,
        title TEXT,
        source TEXT,
        slipScanId INTEGER,
        occurredAt TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE group_settings(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        groupId TEXT NOT NULL UNIQUE,
        groupName TEXT NOT NULL,
        iconKey TEXT,
        imagePath TEXT,
        savingsGoalEnabled INTEGER NOT NULL DEFAULT 0,
        savingsGoalAmount REAL NOT NULL DEFAULT 0,
        sortOrder INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE notes(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        content TEXT NOT NULL,
        colorValue INTEGER NOT NULL,
        date TEXT NOT NULL,
        category TEXT NOT NULL DEFAULT 'General',
        isPinned INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE quick_notes(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        note TEXT NOT NULL,
        sortOrder INTEGER NOT NULL DEFAULT 0,
        icon TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE urgent_items(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        note TEXT NOT NULL DEFAULT '',
        amount REAL NOT NULL,
        account TEXT NOT NULL,
        moneyType TEXT NOT NULL,
        category TEXT NOT NULL,
        icon TEXT,
        colorValue INTEGER,
        createdAt TEXT,
        sortOrder INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE slip_scans(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        mediaStoreId TEXT NOT NULL,
        contentUri TEXT NOT NULL,
        fingerprint TEXT NOT NULL UNIQUE,
        generationAdded INTEGER,
        status TEXT NOT NULL DEFAULT 'pending',
        amount REAL,
        direction TEXT,
        dateTime TEXT,
        bank TEXT,
        confidence REAL NOT NULL DEFAULT 0,
        ocrText TEXT,
        imagePath TEXT,
        transactionId INTEGER,
        error TEXT,
        createdAt TEXT,
        updatedAt TEXT
      )
    ''');
  }

  // ────────── Database Upgrade ──────────

  /// Upgrade database when version changes
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE transactions ADD COLUMN date TEXT');
    }
    if (oldVersion < 3) {
      await db.execute('ALTER TABLE transactions ADD COLUMN title TEXT');
    }
    if (oldVersion < 4) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS group_settings(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          groupId TEXT NOT NULL UNIQUE,
          groupName TEXT NOT NULL,
          iconCodePoint INTEGER NOT NULL,
          colorValue INTEGER NOT NULL,
          savingsGoalEnabled INTEGER NOT NULL DEFAULT 0,
          savingsGoalAmount REAL NOT NULL DEFAULT 0
        )
      ''');
    }
    if (oldVersion < 5) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS notes(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          title TEXT NOT NULL,
          content TEXT NOT NULL,
          colorValue INTEGER NOT NULL,
          date TEXT NOT NULL,
          category TEXT NOT NULL DEFAULT 'General',
          isPinned INTEGER NOT NULL DEFAULT 0
        )
      ''');
    }
    if (oldVersion < 6) {
      // Remove untouched default groups so users start with 0 categories.
      // Groups the user has renamed (groupName != groupId) are kept.
      await db.delete('group_settings', where: 'groupName = groupId');
    }
    if (oldVersion < 7) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS quick_notes(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          note TEXT NOT NULL,
          sortOrder INTEGER NOT NULL DEFAULT 0,
          icon TEXT
        )
      ''');
    }
    if (oldVersion < 8) {
      await db.execute('ALTER TABLE transactions ADD COLUMN source TEXT');
      await db.execute(
        'ALTER TABLE transactions ADD COLUMN slipScanId INTEGER',
      );
      await db.execute('ALTER TABLE transactions ADD COLUMN occurredAt TEXT');
      await db.execute('''
        CREATE TABLE IF NOT EXISTS slip_scans(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          mediaStoreId TEXT NOT NULL,
          contentUri TEXT NOT NULL,
          fingerprint TEXT NOT NULL UNIQUE,
          generationAdded INTEGER,
          status TEXT NOT NULL DEFAULT 'pending',
          amount REAL,
          direction TEXT,
          dateTime TEXT,
          bank TEXT,
          confidence REAL NOT NULL DEFAULT 0,
          ocrText TEXT,
          imagePath TEXT,
          transactionId INTEGER,
          error TEXT,
          createdAt TEXT,
          updatedAt TEXT
        )
      ''');
    }
    if (oldVersion < 9) {
      await db.execute('ALTER TABLE quick_notes ADD COLUMN icon TEXT');
    }
    if (oldVersion < 10) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS urgent_items(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          note TEXT NOT NULL DEFAULT '',
          amount REAL NOT NULL,
          account TEXT NOT NULL,
          moneyType TEXT NOT NULL,
          category TEXT NOT NULL,
          createdAt TEXT
        )
      ''');
    }
    if (oldVersion < 11) {
      await db.execute('ALTER TABLE urgent_items ADD COLUMN icon TEXT');
    }
    if (oldVersion < 12) {
      await db.execute(
        'ALTER TABLE urgent_items ADD COLUMN colorValue INTEGER',
      );
    }
    if (oldVersion < 14) {
      await db.execute(
        'ALTER TABLE urgent_items ADD COLUMN sortOrder INTEGER NOT NULL DEFAULT 0',
      );
      // Keep newest-first display order for existing rows.
      await db.execute('UPDATE urgent_items SET sortOrder = -id');
    }
    if (oldVersion < 13) {
      // Recreate group_settings: drop colorValue/iconCodePoint, add
      // iconKey/imagePath for the new avatar system.
      await db.execute('''
        CREATE TABLE group_settings_new(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          groupId TEXT NOT NULL UNIQUE,
          groupName TEXT NOT NULL,
          iconKey TEXT,
          imagePath TEXT,
          savingsGoalEnabled INTEGER NOT NULL DEFAULT 0,
          savingsGoalAmount REAL NOT NULL DEFAULT 0
        )
      ''');

      final rows = await db.query('group_settings');
      for (final row in rows) {
        await db.insert('group_settings_new', {
          'id': row['id'],
          'groupId': row['groupId'],
          'groupName': row['groupName'],
          'iconKey': _migrateIconCodePoint(row['iconCodePoint'] as int?),
          'imagePath': null,
          'savingsGoalEnabled': row['savingsGoalEnabled'],
          'savingsGoalAmount': row['savingsGoalAmount'],
        });
      }

      await db.execute('DROP TABLE group_settings');
      await db.execute(
        'ALTER TABLE group_settings_new RENAME TO group_settings',
      );
    }
    if (oldVersion < 15) {
      await db.execute(
        'ALTER TABLE group_settings ADD COLUMN sortOrder INTEGER NOT NULL DEFAULT 0',
      );
      // Keep current display order for existing rows.
      await db.execute('UPDATE group_settings SET sortOrder = id');
    }
  }

  // ────────── Group icon migration (v12 → v13) ──────────

  /// Map legacy Material [IconData.codePoint] values to quick-note icon keys.
  static final Map<int, String> _iconCodePointToKey = {
    Icons.shopping_cart_rounded.codePoint: 'lucide:shoppingCart',
    Icons.home_rounded.codePoint: 'lucide:home',
    Icons.directions_car_rounded.codePoint: 'lucide:car',
    Icons.flight_rounded.codePoint: 'lucide:plane',
    Icons.movie_rounded.codePoint: 'lucide:film',
    Icons.music_note_rounded.codePoint: 'lucide:music',
    Icons.sports_soccer_rounded.codePoint: 'lucide:trophy',
    Icons.health_and_safety_rounded.codePoint: 'lucide:stethoscope',
    Icons.work_rounded.codePoint: 'lucide:briefcase',
    Icons.school_rounded.codePoint: 'lucide:graduationCap',
    Icons.pets_rounded.codePoint: 'lucide:dog',
    Icons.bar_chart_rounded.codePoint: 'lucide:percent',
    Icons.fastfood_rounded.codePoint: 'lucide:hamburger',
    Icons.coffee_rounded.codePoint: 'lucide:coffee',
    Icons.card_giftcard_rounded.codePoint: 'lucide:gift',
    Icons.celebration_rounded.codePoint: 'lucide:star',
    Icons.favorite_rounded.codePoint: 'lucide:heart',
    Icons.fitness_center_rounded.codePoint: 'lucide:dumbbell',
    Icons.filter_hdr_rounded.codePoint: 'lucide:target',
    Icons.handyman_outlined.codePoint: 'lucide:tag',
  };

  static String? _migrateIconCodePoint(int? codePoint) {
    if (codePoint == null) return null;
    return _iconCodePointToKey[codePoint] ?? 'lucide:tag';
  }

  // ────────── Transaction Operations ──────────

  /// Insert new transaction record
  Future<int> insertData(MyData item) async {
    final db = await database;
    return await db.insert(
      'transactions',
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Read all transactions
  Future<List<MyData>> getAllData() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'transactions',
      orderBy: 'id DESC',
    );
    return maps.map((map) => MyData.fromMap(map)).toList();
  }

  /// Update transaction by id
  Future<int> updateData(MyData item) async {
    final db = await database;
    if (item.id == null) return 0;
    return await db.update(
      'transactions',
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  /// Delete transaction by id
  Future<int> deleteData(int id) async {
    final db = await database;
    return await db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }

  /// Delete every row in all tables (used by the "Delete Data" setting).
  Future<void> clearAllData() async {
    final db = await database;
    await db.transaction((txn) async {
      for (final table in const [
        'transactions',
        'group_settings',
        'notes',
        'quick_notes',
        'urgent_items',
        'slip_scans',
      ]) {
        await txn.delete(table);
      }
    });
  }

  // ────────── Group Settings Operations ──────────

  /// Read all group settings
  Future<List<GroupSettings>> getAllGroupSettings() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'group_settings',
      orderBy: 'sortOrder ASC, id ASC',
    );
    return maps.map((map) => GroupSettings.fromMap(map)).toList();
  }

  /// Read group settings by groupId
  Future<GroupSettings?> getGroupSettings(String groupId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'group_settings',
      where: 'groupId = ?',
      whereArgs: [groupId],
    );
    if (maps.isEmpty) return null;
    return GroupSettings.fromMap(maps.first);
  }

  /// Insert new group settings
  Future<int> insertGroupSettings(GroupSettings settings) async {
    final db = await database;
    return await db.insert(
      'group_settings',
      settings.toMap(),
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  /// Update group settings by id
  Future<int> updateGroupSettings(GroupSettings settings) async {
    final db = await database;
    if (settings.id == null) return 0;
    return await db.update(
      'group_settings',
      settings.toMap(),
      where: 'id = ?',
      whereArgs: [settings.id],
    );
  }

  /// Delete group settings by id and reassign its references so no
  /// transaction or urgent item is left pointing at a deleted group.
  Future<int> deleteGroupSettings(int id) async {
    final db = await database;
    return await db.transaction((txn) async {
      final rows = await txn.query(
        'group_settings',
        columns: ['groupId'],
        where: 'id = ?',
        whereArgs: [id],
      );
      final deleted = await txn.delete(
        'group_settings',
        where: 'id = ?',
        whereArgs: [id],
      );
      if (deleted == 0 || rows.isEmpty) return deleted;

      final groupId = rows.first['groupId'] as String;
      await txn.update(
        'transactions',
        {'moneyGroup': 'CashBox'},
        where: 'moneyGroup = ?',
        whereArgs: [groupId],
      );
      // Group-to-group transfers keep the source group in moneyList.
      await txn.update(
        'transactions',
        {'moneyList': 'CashBox'},
        where: 'moneyList = ? AND moneyType = ?',
        whereArgs: [groupId, 'transfer'],
      );
      await txn.update(
        'urgent_items',
        {'category': 'CashBox'},
        where: 'category = ?',
        whereArgs: [groupId],
      );
      return deleted;
    });
  }

  /// Persist a new ordering for all group settings
  Future<void> updateGroupSettingsOrder(List<GroupSettings> groups) async {
    final db = await database;
    final batch = db.batch();
    for (var i = 0; i < groups.length; i++) {
      batch.update(
        'group_settings',
        {'sortOrder': i},
        where: 'id = ?',
        whereArgs: [groups[i].id],
      );
    }
    await batch.commit(noResult: true);
  }

  // ────────── Note Operations ──────────

  /// Insert new note
  Future<int> insertNote(NoteModel note) async {
    final db = await database;
    return await db.insert(
      'notes',
      note.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Read all notes sorted by pinned status and latest id
  Future<List<NoteModel>> getAllNotes() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'notes',
      orderBy: 'isPinned DESC, id DESC',
    );
    return maps.map((map) => NoteModel.fromMap(map)).toList();
  }

  /// Update note
  Future<int> updateNote(NoteModel note) async {
    final db = await database;
    if (note.id == null) return 0;
    return await db.update(
      'notes',
      note.toMap(),
      where: 'id = ?',
      whereArgs: [note.id],
    );
  }

  /// Delete note by id
  Future<int> deleteNote(int id) async {
    final db = await database;
    return await db.delete('notes', where: 'id = ?', whereArgs: [id]);
  }

  // ────────── Quick Note Operations ──────────

  /// Read all quick notes in saved order
  Future<List<QuickNote>> getQuickNotes() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'quick_notes',
      orderBy: 'sortOrder ASC, id ASC',
    );
    return maps.map((map) => QuickNote.fromMap(map)).toList();
  }

  /// Insert new quick note at the end of the list
  Future<int> insertQuickNote(String note, {String? icon}) async {
    final db = await database;
    final existing = await getQuickNotes();
    final maxOrder = existing.fold<int>(
      0,
      (max, e) => e.sortOrder > max ? e.sortOrder : max,
    );
    return await db.insert('quick_notes', {
      'note': note,
      'sortOrder': maxOrder + 1,
      'icon': icon,
    });
  }

  /// Update the icon of an existing quick note
  Future<int> updateQuickNoteIcon(int id, String? icon) async {
    final db = await database;
    return await db.update(
      'quick_notes',
      {'icon': icon},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Find the icon key of the quick note matching [note], or null.
  Future<String?> getQuickNoteIcon(String note) async {
    final notes = await getQuickNotes();
    final trimmed = note.trim();
    for (final n in notes) {
      if (n.note.trim() == trimmed) return n.icon;
    }
    return null;
  }

  /// Delete quick note by id
  Future<int> deleteQuickNote(int id) async {
    final db = await database;
    return await db.delete('quick_notes', where: 'id = ?', whereArgs: [id]);
  }

  /// Persist a new ordering for all quick notes
  Future<void> updateQuickNotesOrder(List<QuickNote> notes) async {
    final db = await database;
    final batch = db.batch();
    for (var i = 0; i < notes.length; i++) {
      batch.update(
        'quick_notes',
        {'sortOrder': i},
        where: 'id = ?',
        whereArgs: [notes[i].id],
      );
    }
    await batch.commit(noResult: true);
  }

  // ────────── Urgent Item Operations ──────────

  /// Read all urgent items in display order (manually sorted, newest first)
  Future<List<UrgentItem>> getUrgentItems() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'urgent_items',
      orderBy: 'sortOrder ASC, id DESC',
    );
    return maps.map((map) => UrgentItem.fromMap(map)).toList();
  }

  /// Insert new urgent item at the top of the display order
  Future<int> insertUrgentItem(UrgentItem item) async {
    final db = await database;
    final minResult = await db.rawQuery(
      'SELECT MIN(sortOrder) AS minOrder FROM urgent_items',
    );
    item.sortOrder = ((minResult.first['minOrder'] as int?) ?? 0) - 1;
    return await db.insert(
      'urgent_items',
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Persist the manually reordered urgent items
  Future<void> updateUrgentItemsOrder(List<UrgentItem> items) async {
    final db = await database;
    final batch = db.batch();
    for (var i = 0; i < items.length; i++) {
      batch.update(
        'urgent_items',
        {'sortOrder': i},
        where: 'id = ?',
        whereArgs: [items[i].id],
      );
    }
    await batch.commit(noResult: true);
  }

  /// Update urgent item by id
  Future<int> updateUrgentItem(UrgentItem item) async {
    final db = await database;
    if (item.id == null) return 0;
    return await db.update(
      'urgent_items',
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  /// Delete urgent item by id
  Future<int> deleteUrgentItem(int id) async {
    final db = await database;
    return await db.delete('urgent_items', where: 'id = ?', whereArgs: [id]);
  }

  /// สลับสถานะปักหมุดบันทึก
  Future<int> toggleNotePin(int id, bool isPinned) async {
    final db = await database;
    return await db.update(
      'notes',
      {'isPinned': isPinned ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ────────── Slip Scan Operations ──────────

  Future<SlipScan?> getSlipScanByFingerprint(String fingerprint) async {
    final db = await database;
    final maps = await db.query(
      'slip_scans',
      where: 'fingerprint = ?',
      whereArgs: [fingerprint],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return SlipScan.fromMap(maps.first);
  }

  Future<List<SlipScan>> getSlipScans() async {
    final db = await database;
    final maps = await db.query('slip_scans', orderBy: 'id DESC');
    return maps.map((map) => SlipScan.fromMap(map)).toList();
  }

  Future<int> insertSlipScan(SlipScan scan) async {
    final db = await database;
    return await db.insert(
      'slip_scans',
      scan.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> updateSlipScan(SlipScan scan) async {
    final db = await database;
    if (scan.id == null) return 0;
    return await db.update(
      'slip_scans',
      scan.toMap(),
      where: 'id = ?',
      whereArgs: [scan.id],
    );
  }
}
