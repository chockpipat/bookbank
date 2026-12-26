import 'dart:io';

import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tesseract_ocr/ocr_engine_config.dart';
import 'package:tesseract_ocr/tesseract_ocr.dart';

import 'package:tangrao/data/database.dart';
import 'package:tangrao/data/db_helper.dart';
import 'package:tangrao/features/transaction/transaction_scan/utils/slip_parser.dart';
import 'package:tangrao/features/transaction/transaction_scan/utils/slip_similarity.dart';

class SlipScanBatchResult {
  const SlipScanBatchResult({
    required this.scans,
    required this.reset,
    required this.fetchedCount,
  });

  final List<SlipScan> scans;
  final bool reset;
  final int fetchedCount;
}

class SlipScanService {
  SlipScanService({SlipParser? parser})
    : _parser = parser ?? const SlipParser();

  static const MethodChannel _methodChannel = MethodChannel(
    'Tangrao/slip_scan',
  );
  static const EventChannel eventChannel = EventChannel(
    'Tangrao/slip_scan/events',
  );

  final SlipParser _parser;
  static const _ocrConfig = OCRConfig(
    language: 'tha+eng',
    engine: OCREngine.tesseract,
    options: {
      TesseractConfig.preserveInterwordSpaces: '1',
      TesseractConfig.pageSegMode: PageSegmentationMode.sparseText,
    },
  );

  static const _refPhashKey = 'slip_ref_phash';
  static const _refOcrKey = 'slip_ref_ocr';
  static const _refBankKey = 'slip_ref_bank';
  static const _refScanIdKey = 'slip_ref_scan_id';

  bool get isSupported => Platform.isAndroid;

  Future<bool> hasPermission() async {
    if (!isSupported) return false;
    final result = await _methodChannel.invokeMapMethod<String, dynamic>(
      'getPermissionStatus',
    );
    return result?['granted'] == true;
  }

  Future<bool> requestPermission() async {
    if (!isSupported) return false;
    final result = await _methodChannel.invokeMapMethod<String, dynamic>(
      'requestPermission',
    );
    return result?['granted'] == true;
  }

  Stream<dynamic> get mediaChangeEvents =>
      eventChannel.receiveBroadcastStream();

  Future<void> initializeScanner() async {
    if (!isSupported) return;
    await _methodChannel.invokeMethod<Map<String, dynamic>>(
      'initializeScanner',
    );
  }

  Future<SlipScanBatchResult> scanNewImages({int limit = 20}) async {
    if (!isSupported) {
      return const SlipScanBatchResult(
        scans: [],
        reset: false,
        fetchedCount: 0,
      );
    }

    final fetched = await _methodChannel.invokeMapMethod<String, dynamic>(
      'fetchNewImages',
      {'limit': limit},
    );
    if (fetched == null) {
      return const SlipScanBatchResult(
        scans: [],
        reset: false,
        fetchedCount: 0,
      );
    }

    final reset = fetched['reset'] == true;
    if (reset) {
      await _commitCheckpoint(fetched);
      return const SlipScanBatchResult(scans: [], reset: true, fetchedCount: 0);
    }

    final images = (fetched['images'] as List?) ?? const [];
    final scans = <SlipScan>[];

    for (final item in images) {
      if (item is! Map) continue;
      final image = Map<String, dynamic>.from(item);
      final scan = await _processImage(image);
      if (scan != null) scans.add(scan);
    }

    if (images.isNotEmpty) {
      await _commitCheckpoint(fetched);
    }

    return SlipScanBatchResult(
      scans: scans,
      reset: false,
      fetchedCount: images.length,
    );
  }

  Future<SlipScanBatchResult> scanRecentImages({
    int pageSize = 50,
    int maxImages = 300,
  }) async {
    if (!isSupported) {
      return const SlipScanBatchResult(
        scans: [],
        reset: false,
        fetchedCount: 0,
      );
    }

    final scans = <SlipScan>[];
    var fetchedCount = 0;
    var beforeId = -1;

    while (fetchedCount < maxImages) {
      final page = await _methodChannel.invokeMapMethod<String, dynamic>(
        'fetchImages',
        {'limit': pageSize, 'beforeId': beforeId},
      );
      if (page == null) break;

      final images = (page['images'] as List?) ?? const [];
      if (images.isEmpty) break;

      for (final item in images) {
        if (item is! Map) continue;
        fetchedCount++;
        final scan = await _processImage(
          Map<String, dynamic>.from(item),
          skipScanned: true,
        );
        if (scan != null) scans.add(scan);
        if (fetchedCount >= maxImages) break;
      }

      final lastId = (page['lastId'] as num?)?.toInt() ?? -1;
      if (images.length < pageSize ||
          lastId < 0 ||
          lastId >= beforeId && beforeId >= 0) {
        break;
      }
      beforeId = lastId;
    }

    return SlipScanBatchResult(
      scans: scans,
      reset: false,
      fetchedCount: fetchedCount,
    );
  }

  Future<SlipScan?> rescan(SlipScan scan) async {
    if (!isSupported) return scan;
    final image = <String, dynamic>{
      'id': int.tryParse(scan.mediaStoreId) ?? scan.mediaStoreId,
      'uri': scan.contentUri,
      'generationAdded': scan.generationAdded,
    };
    return await _processImage(image, existing: scan);
  }

  // ────────── Reference slip (template) ──────────

  Future<SlipReference?> _loadReference() async {
    final prefs = await SharedPreferences.getInstance();
    final phash = prefs.getString(_refPhashKey);
    final ocrText = prefs.getString(_refOcrKey);
    if (phash == null || phash.isEmpty || ocrText == null || ocrText.isEmpty) {
      return null;
    }
    return SlipReference(
      phash: phash,
      ocrText: ocrText,
      bank: prefs.getString(_refBankKey),
      scanId: prefs.getInt(_refScanIdKey),
    );
  }

  /// Use a scanned slip as the reference template for similarity matching.
  Future<void> setReference(SlipScan scan) async {
    final path = scan.imagePath;
    if (path == null || path.isEmpty) {
      throw StateError('Reference image is missing');
    }
    final phash = await SlipSimilarity.imageHash(path);
    if (phash == null) {
      throw StateError('Could not read reference image');
    }
    final ocrText = scan.ocrText ?? '';
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_refPhashKey, phash);
    await prefs.setString(
      _refOcrKey,
      ocrText.length > 4000 ? ocrText.substring(0, 4000) : ocrText,
    );
    if (scan.bank != null && scan.bank!.isNotEmpty) {
      await prefs.setString(_refBankKey, scan.bank!);
    } else {
      await prefs.remove(_refBankKey);
    }
    if (scan.id != null) {
      await prefs.setInt(_refScanIdKey, scan.id!);
    } else {
      await prefs.remove(_refScanIdKey);
    }
  }

  Future<void> clearReference() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_refPhashKey);
    await prefs.remove(_refOcrKey);
    await prefs.remove(_refBankKey);
    await prefs.remove(_refScanIdKey);
  }

  Future<bool> hasReference() async => await _loadReference() != null;

  Future<String?> referenceBank() async => (await _loadReference())?.bank;

  Future<int?> referenceScanId() async => (await _loadReference())?.scanId;

  Future<void> _commitCheckpoint(Map<String, dynamic> fetched) async {
    await _methodChannel.invokeMethod<Map<String, dynamic>>('commitScan', {
      'generation': fetched['maxGeneration'] ?? fetched['latestGeneration'],
      'dateAdded': fetched['maxDateAdded'] ?? fetched['latestDateAdded'],
      'lastImageId': fetched['lastImageId'],
    });
  }

  Future<SlipScan?> _processImage(
    Map<String, dynamic> image, {
    SlipScan? existing,
    bool skipScanned = false,
  }) async {
    final mediaStoreId = (image['id'] ?? '').toString();
    final contentUri = (image['uri'] ?? '').toString();
    final generation = (image['generationAdded'] as num?)?.toInt();
    final dateAdded = (image['dateAdded'] as num?)?.toInt();
    final fingerprint =
        '$mediaStoreId:${generation ?? dateAdded ?? contentUri}';

    final found =
        existing ??
        await DatabaseHelper.instance.getSlipScanByFingerprint(fingerprint);
    if (skipScanned &&
        found != null &&
        found.status != 'failed' &&
        found.status != 'pending') {
      return null;
    }
    final now = DateTime.now().toIso8601String();
    SlipScan scan =
        found ??
        SlipScan(
          mediaStoreId: mediaStoreId,
          contentUri: contentUri,
          fingerprint: fingerprint,
          generationAdded: generation,
          status: 'pending',
          createdAt: now,
          updatedAt: now,
        );

    try {
      final staged = await _methodChannel.invokeMapMethod<String, dynamic>(
        'stageImage',
        {'uri': contentUri},
      );
      final imagePath = staged?['path'] as String?;
      if (imagePath == null || imagePath.isEmpty) {
        throw StateError('Staged image path is empty');
      }

      final ocrText = await TesseractOcr.extractText(
        imagePath,
        config: _ocrConfig,
      );
      final parsed = _parser.parse(ocrText);
      final reference = await _loadReference();
      double? similarity;
      if (reference != null && ocrText.trim().isNotEmpty) {
        similarity = await SlipSimilarity.score(
          imagePath: imagePath,
          ocrText: ocrText,
          reference: reference,
        );
      }

      var status = parsed.status == 'not_slip'
          ? 'not_slip'
          : (parsed.status == 'read' ? 'read' : 'review');
      if (status == 'not_slip' &&
          similarity != null &&
          similarity >= 0.45 &&
          ocrText.trim().length >= 20) {
        status = 'review';
      }
      var confidence = parsed.confidence + (similarity ?? 0) * 0.15;
      if (confidence > 1) confidence = 1;

      final updated = scan.copyWith(
        status: status,
        confidence: confidence,
        ocrText: ocrText.length > 8000 ? ocrText.substring(0, 8000) : ocrText,
        imagePath: imagePath,
        updatedAt: DateTime.now().toIso8601String(),
      );
      updated.amount = parsed.amount;
      updated.direction = parsed.direction;
      updated.dateTime = parsed.dateTime?.toIso8601String();
      updated.bank = parsed.bank;
      updated.error = null;
      scan = updated;
    } catch (error) {
      scan = scan.copyWith(
        status: 'failed',
        error: error.toString(),
        updatedAt: DateTime.now().toIso8601String(),
      );
    }

    if (scan.id == null) {
      final id = await DatabaseHelper.instance.insertSlipScan(scan);
      scan = scan.copyWith(id: id);
    } else {
      await DatabaseHelper.instance.updateSlipScan(scan);
    }
    return scan;
  }
}
