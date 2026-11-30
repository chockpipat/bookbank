import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

class SlipReference {
  const SlipReference({
    required this.phash,
    required this.ocrText,
    this.bank,
    this.scanId,
  });

  final String phash;
  final String ocrText;
  final String? bank;
  final int? scanId;
}

class SlipSimilarity {
  const SlipSimilarity();

  static const _thaiDigits = {
    '๐': '0',
    '๑': '1',
    '๒': '2',
    '๓': '3',
    '๔': '4',
    '๕': '5',
    '๖': '6',
    '๗': '7',
    '๘': '8',
    '๙': '9',
  };

  /// 64-bit average hash of a downscaled grayscale image, as '0'/'1' chars.
  static Future<String?> imageHash(String path) async {
    try {
      final bytes = await File(path).readAsBytes();
      final decoded = img.decodeImage(bytes);
      if (decoded == null) return null;
      final small = img.copyResize(decoded, width: 8, height: 8);
      final luminance = List<double>.generate(64, (index) {
        final x = index % 8;
        final y = index ~/ 8;
        final pixel = small.getPixel(x, y);
        return 0.299 * pixel.r + 0.587 * pixel.g + 0.114 * pixel.b;
      });
      final average = luminance.reduce((a, b) => a + b) / luminance.length;
      return luminance.map((value) => value >= average ? '1' : '0').join();
    } catch (_) {
      return null;
    }
  }

  /// Similarity in [0, 1]; 1 means identical hash.
  static double hashSimilarity(String a, String b) {
    if (a.length != b.length || a.isEmpty) return 0;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) diff++;
    }
    return 1 - diff / a.length;
  }

  static String normalizeText(String input) {
    final buffer = StringBuffer();
    for (final char in input.split('')) {
      buffer.write(_thaiDigits[char] ?? char);
    }
    return buffer
        .toString()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9ก-๙]+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  static Set<String> _tokens(String text) {
    final normalized = normalizeText(text);
    if (normalized.isEmpty) return {};
    return normalized.split(' ').where((token) => token.isNotEmpty).toSet();
  }

  /// Token overlap between two OCR texts, in [0, 1].
  static double textSimilarity(String a, String b) {
    final tokensA = _tokens(a);
    final tokensB = _tokens(b);
    if (tokensA.isEmpty || tokensB.isEmpty) return 0;
    final intersection = tokensA.intersection(tokensB).length;
    if (intersection == 0) return 0;
    final jaccard =
        intersection / (tokensA.length + tokensB.length - intersection);
    final containment = intersection / math.min(tokensA.length, tokensB.length);
    return (jaccard + containment) / 2;
  }

  /// Combined image + OCR similarity in [0, 1].
  static Future<double> score({
    required String imagePath,
    required String ocrText,
    required SlipReference reference,
  }) async {
    final hash = await imageHash(imagePath);
    final imageScore = hash == null
        ? 0.0
        : hashSimilarity(reference.phash, hash);
    final textScore = textSimilarity(reference.ocrText, ocrText);
    return imageScore * 0.55 + textScore * 0.45;
  }
}
