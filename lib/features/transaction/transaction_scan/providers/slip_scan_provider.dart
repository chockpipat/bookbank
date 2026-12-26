import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:tangrao/data/database.dart';
import 'package:tangrao/data/db_helper.dart';
import 'package:tangrao/features/transaction/transaction_scan/services/slip_scan_service.dart';

class SlipScanProvider extends ChangeNotifier {
  SlipScanProvider({SlipScanService? service})
    : _service = service ?? SlipScanService() {
    _init();
  }

  static const _enabledKey = 'slip_scan_enabled';
  static const _notifyKey = 'slip_scan_notify';

  final SlipScanService _service;
  StreamSubscription<dynamic>? _mediaSubscription;
  List<SlipScan> _scans = [];
  bool _isScanning = false;
  bool _permissionGranted = false;
  bool _isSupported = false;
  bool _enabled = false;
  bool _notifyOnScan = true;
  bool _disposed = false;
  String? _lastError;
  bool _hasReference = false;
  String? _referenceBank;
  int? _referenceScanId;

  List<SlipScan> get scans => List.unmodifiable(_scans);
  List<SlipScan> get actionableScans => _scans
      .where(
        (scan) =>
            scan.status != 'not_slip' &&
            scan.status != 'dismissed' &&
            scan.status != 'confirmed',
      )
      .toList();
  bool _showAllScans = false;
  bool get showAllScans => _showAllScans;
  List<SlipScan> get visibleScans => _showAllScans
      ? _scans
            .where(
              (scan) =>
                  scan.status != 'dismissed' && scan.status != 'confirmed',
            )
            .toList()
      : actionableScans;

  void toggleShowAllScans() {
    _showAllScans = !_showAllScans;
    _notify();
  }

  bool get isScanning => _isScanning;
  bool get permissionGranted => _permissionGranted;
  bool get isSupported => _isSupported;
  bool get enabled => _enabled;
  bool get notifyOnScan => _notifyOnScan;
  String? get lastError => _lastError;
  bool get hasReference => _hasReference;
  String? get referenceBank => _referenceBank;
  int? get referenceScanId => _referenceScanId;

  Future<void> _init() async {
    _isSupported = Platform.isAndroid;
    if (!_isSupported) {
      _notify();
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    _enabled = prefs.getBool(_enabledKey) ?? false;
    _notifyOnScan = prefs.getBool(_notifyKey) ?? true;
    _permissionGranted = await _service.hasPermission();
    await loadScans();
    await _refreshReference();

    if (_enabled && _permissionGranted) {
      await _service.initializeScanner();
      _subscribeToMediaChanges();
      unawaited(scanNewImages(requestPermissionIfNeeded: false));
    }
    _notify();
  }

  Future<void> loadScans() async {
    _scans = await DatabaseHelper.instance.getSlipScans();
    _notify();
  }

  Future<bool> setEnabled(bool value) async {
    if (!_isSupported) return false;
    if (!value) {
      _enabled = false;
      _unsubscribe();
      await _savePrefs();
      _notify();
      return true;
    }

    var granted = _permissionGranted || await _service.requestPermission();
    if (!granted) {
      _permissionGranted = false;
      _lastError = 'permission_denied';
      _notify();
      return false;
    }

    _permissionGranted = true;
    _enabled = true;
    await _service.initializeScanner();
    await _savePrefs();
    _subscribeToMediaChanges();
    _notify();
    unawaited(scanNewImages(requestPermissionIfNeeded: false));
    return true;
  }

  Future<void> setNotifyOnScan(bool value) async {
    _notifyOnScan = value;
    await _savePrefs();
    _notify();
  }

  Future<void> refreshPermission() async {
    if (!_isSupported) return;
    _permissionGranted = await _service.hasPermission();
    if (_enabled && _permissionGranted) {
      _subscribeToMediaChanges();
    }
    _notify();
  }

  Future<int> scanNewImages({bool requestPermissionIfNeeded = true}) async {
    if (!_isSupported || _isScanning) return 0;
    if (!_permissionGranted && requestPermissionIfNeeded) {
      _permissionGranted = await _service.requestPermission();
      if (!_permissionGranted) {
        _lastError = 'permission_denied';
        _notify();
        return 0;
      }
    }
    if (!_permissionGranted) return 0;

    _isScanning = true;
    _lastError = null;
    _notify();

    var added = 0;
    try {
      final result = await _service.scanNewImages();
      await loadScans();
      added = result.scans.where((scan) => scan.status != 'not_slip').length;
    } catch (error) {
      _lastError = error.toString();
    } finally {
      _isScanning = false;
      _notify();
    }
    return added;
  }

  Future<({int added, int scanned})> scanAllImages({
    bool requestPermissionIfNeeded = true,
  }) async {
    if (!_isSupported || _isScanning) return (added: 0, scanned: 0);
    if (!_permissionGranted && requestPermissionIfNeeded) {
      _permissionGranted = await _service.requestPermission();
      if (!_permissionGranted) {
        _lastError = 'permission_denied';
        _notify();
        return (added: 0, scanned: 0);
      }
    }
    if (!_permissionGranted) return (added: 0, scanned: 0);

    _isScanning = true;
    _lastError = null;
    _notify();

    var added = 0;
    var scanned = 0;
    try {
      final fresh = await _service.scanNewImages();
      scanned += fresh.fetchedCount;
      added += fresh.scans.where((scan) => scan.status != 'not_slip').length;

      final backfill = await _service.scanRecentImages();
      scanned += backfill.fetchedCount;
      added += backfill.scans.where((scan) => scan.status != 'not_slip').length;

      await loadScans();
    } catch (error) {
      _lastError = error.toString();
    } finally {
      _isScanning = false;
      _notify();
    }
    return (added: added, scanned: scanned);
  }

  Future<int?> confirmScan(
    SlipScan scan, {
    required num amount,
    required String direction,
    required DateTime dateTime,
    String? bank,
    String? note,
  }) async {
    if (scan.id == null || amount <= 0) return null;
    // Already confirmed or dismissed — never create a duplicate transaction.
    if (scan.status == 'confirmed') return scan.transactionId;
    if (scan.status == 'dismissed') return null;
    final occurredAt = dateTime.toIso8601String();
    final transaction = MyData(
      amount: amount,
      moneyList: 'bank',
      moneyType: direction == 'income' ? 'income' : 'expense',
      moneyGroup: '',
      date: DateFormat('yyyy-MM-dd').format(dateTime),
      occurredAt: occurredAt,
      title: note != null && note.trim().isNotEmpty
          ? note.trim()
          : (bank ?? 'Slip scan'),
      source: 'slip_scan',
      slipScanId: scan.id,
    );
    final transactionId = await DatabaseHelper.instance.insertData(transaction);
    // Staged images live in the cache dir and are purged after ~24h —
    // copy the slip into app documents so the record keeps its image.
    final persistedPath = await _persistScanImage(scan);
    final updated = scan.copyWith(
      status: 'confirmed',
      transactionId: transactionId,
      imagePath: persistedPath ?? scan.imagePath,
      amount: amount,
      direction: direction,
      dateTime: occurredAt,
      bank: bank ?? scan.bank,
      updatedAt: DateTime.now().toIso8601String(),
    );
    await DatabaseHelper.instance.updateSlipScan(updated);
    await loadScans();
    return transactionId;
  }

  /// Copy a staged cache image into the app documents directory.
  /// Returns the new path, or null when there is nothing to persist.
  Future<String?> _persistScanImage(SlipScan scan) async {
    final source = scan.imagePath;
    if (source == null || source.isEmpty) return null;
    try {
      final file = File(source);
      if (!await file.exists()) return null;
      final dir = Directory(
        p.join((await getApplicationDocumentsDirectory()).path, 'slip_scans'),
      );
      await dir.create(recursive: true);
      final ext = p.extension(source).isEmpty ? '.jpg' : p.extension(source);
      final target = File(
        p.join(dir.path, 'scan_${scan.id ?? DateTime.now().millisecondsSinceEpoch}$ext'),
      );
      await file.copy(target.path);
      return target.path;
    } catch (_) {
      return null;
    }
  }

  Future<void> dismissScan(SlipScan scan) async {
    if (scan.id == null) return;
    final updated = scan.copyWith(
      status: 'dismissed',
      updatedAt: DateTime.now().toIso8601String(),
    );
    await DatabaseHelper.instance.updateSlipScan(updated);
    await loadScans();
  }

  Future<void> restoreDismissedScan(
    SlipScan scan,
    String previousStatus,
  ) async {
    if (scan.id == null) return;
    final restored = scan.copyWith(
      status: previousStatus == 'dismissed' ? 'review' : previousStatus,
      updatedAt: DateTime.now().toIso8601String(),
    );
    await DatabaseHelper.instance.updateSlipScan(restored);
    await loadScans();
  }

  Future<void> setReference(SlipScan scan) async {
    await _service.setReference(scan);
    await _refreshReference();
    _notify();
  }

  Future<void> clearReference() async {
    await _service.clearReference();
    await _refreshReference();
    _notify();
  }

  Future<void> _refreshReference() async {
    _hasReference = await _service.hasReference();
    _referenceBank = await _service.referenceBank();
    _referenceScanId = await _service.referenceScanId();
  }

  Future<void> retryScan(SlipScan scan) async {
    if (scan.id == null || _isScanning) return;
    _isScanning = true;
    _notify();
    try {
      final updated = await _service.rescan(scan);
      if (updated != null) {
        final index = _scans.indexWhere((item) => item.id == scan.id);
        if (index >= 0) _scans[index] = updated;
      }
      await loadScans();
    } finally {
      _isScanning = false;
      _notify();
    }
  }

  Future<void> _savePrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_enabledKey, _enabled);
    await prefs.setBool(_notifyKey, _notifyOnScan);
  }

  void _subscribeToMediaChanges() {
    if (_mediaSubscription != null || !_isSupported) return;
    _mediaSubscription = _service.mediaChangeEvents.listen((_) {
      if (_enabled && _permissionGranted) {
        unawaited(scanNewImages(requestPermissionIfNeeded: false));
      }
    });
  }

  void _unsubscribe() {
    _mediaSubscription?.cancel();
    _mediaSubscription = null;
  }

  void _notify() {
    if (_disposed) return;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _unsubscribe();
    super.dispose();
  }
}
