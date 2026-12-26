class SlipParseResult {
  const SlipParseResult({
    required this.status,
    this.amount,
    this.direction,
    this.dateTime,
    this.bank,
    this.confidence = 0,
    this.reasons = const [],
  });

  /// read = enough confident fields, review = needs user check,
  /// not_slip = likely not a bank slip.
  final String status;
  final num? amount;
  final String? direction;
  final DateTime? dateTime;
  final String? bank;
  final double confidence;
  final List<String> reasons;
}

class SlipParser {
  const SlipParser();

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

  static const _incomeKeywords = [
    'เงินเข้า',
    'รับเงิน',
    'โอนเข้า',
    'รับโอน',
    'เงินรับ',
    'เข้าบัญชี',
    'income',
    'credit',
    'deposit',
  ];

  static const _expenseKeywords = [
    'เงินออก',
    'โอนออก',
    'จ่าย',
    'ถอน',
    'payment',
    'debit',
    'expense',
    'transfer out',
  ];

  static const _amountKeywords = [
    'จำนวนเงิน',
    'ยอดเงิน',
    'ยอด',
    'amount',
    'total',
    'sum',
    '฿',
    'thai baht',
    'บาท',
    'thb',
  ];

  static const _slipKeywords = [
    'โอน',
    'รับ',
    'จ่าย',
    'ธนาคาร',
    'bank',
    'สลิป',
    'slip',
    'พร้อมเพย์',
    'promptpay',
    'บัญชี',
    'account',
    'อ้างอิง',
    'reference',
    'ref',
    'qr',
  ];

  static const _banks = <String, List<String>>{
    'SCB': ['scb', 'siam commercial', 'ไทยพาณิชย์'],
    'KBank': ['kbank', 'k bank', 'k-plus', 'k plus', 'กสิกร'],
    'Krungthai': ['krungthai', 'กรุงไทย'],
    'Bangkok Bank': ['bangkok bank', 'bbl', 'กรุงเทพ'],
    'TTB': ['ttb', 'ทหารไทย', 'ธนชาต'],
    'Krungsri': ['krungsri', 'กรุงศรี'],
    'CIMB': ['cimb'],
    'UOB': ['uob'],
    'TrueMoney': ['truemoney', 'true money', 'ทรูมันนี่'],
    'PromptPay': ['promptpay', 'พร้อมเพย์'],
  };

  static const _monthNames = {
    'jan': 1,
    'january': 1,
    'ก.พ.': 2,
    'กพ': 2,
    'feb': 2,
    'february': 2,
    'มี.ค.': 3,
    'มีค': 3,
    'mar': 3,
    'march': 3,
    'เม.ย.': 4,
    'เมย': 4,
    'apr': 4,
    'april': 4,
    'พ.ค.': 5,
    'พค': 5,
    'may': 5,
    'มิ.ย.': 6,
    'มิย': 6,
    'jun': 6,
    'june': 6,
    'ก.ค.': 7,
    'กค': 7,
    'jul': 7,
    'july': 7,
    'ส.ค.': 8,
    'สค': 8,
    'aug': 8,
    'august': 8,
    'ก.ย.': 9,
    'กย': 9,
    'sep': 9,
    'september': 9,
    'ต.ค.': 10,
    'ตค': 10,
    'oct': 10,
    'october': 10,
    'พ.ย.': 11,
    'พย': 11,
    'nov': 11,
    'november': 11,
    'ธ.ค.': 12,
    'ธค': 12,
    'dec': 12,
    'december': 12,
    'ม.ค.': 1,
    'มค': 1,
  };

  SlipParseResult parse(String rawText) {
    final text = _normalize(rawText);
    if (text.trim().isEmpty) {
      return const SlipParseResult(status: 'not_slip', reasons: ['empty_ocr']);
    }

    final lines = text
        .split(RegExp(r'[\r\n]+'))
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
    final lowerText = text.toLowerCase();

    final slipScore = _slipKeywords.fold<int>(0, (score, keyword) {
      return lowerText.contains(keyword.toLowerCase()) ? score + 1 : score;
    });
    final bank = _detectBank(lowerText);
    final direction = _detectDirection(lowerText);
    final amount = _detectAmount(lines);
    final dateTime = _detectDateTime(text);

    var confidence = 0.0;
    if (slipScore > 0) confidence += 0.15;
    if (bank != null) confidence += 0.15;
    if (direction != null) confidence += 0.25;
    if (amount != null) confidence += 0.25;
    if (dateTime != null) confidence += 0.15;
    if (confidence > 1) confidence = 1;

    final reasons = <String>[];
    if (slipScore == 0 && bank == null) reasons.add('no_slip_keywords');
    if (amount == null) reasons.add('missing_amount');
    if (direction == null) reasons.add('missing_or_ambiguous_direction');
    if (dateTime == null) reasons.add('missing_datetime');

    final isSlipCandidate = bank != null || slipScore >= 2;
    if (!isSlipCandidate) {
      return SlipParseResult(
        status: 'not_slip',
        amount: amount,
        direction: direction,
        dateTime: dateTime,
        bank: bank,
        confidence: confidence,
        reasons: reasons,
      );
    }

    final status = amount != null && direction != null && dateTime != null
        ? 'read'
        : 'review';

    return SlipParseResult(
      status: status,
      amount: amount,
      direction: direction,
      dateTime: dateTime,
      bank: bank,
      confidence: confidence,
      reasons: reasons,
    );
  }

  String _normalize(String input) {
    final buffer = StringBuffer();
    for (final char in input.split('')) {
      buffer.write(_thaiDigits[char] ?? char);
    }
    return buffer.toString().replaceAll(' ', ' ');
  }

  String? _detectBank(String lowerText) {
    String? best;
    var bestIndex = lowerText.length;
    _banks.forEach((name, patterns) {
      for (final pattern in patterns) {
        final index = lowerText.indexOf(pattern.toLowerCase());
        if (index >= 0 && index < bestIndex) {
          best = name;
          bestIndex = index;
        }
      }
    });
    return best;
  }

  String? _detectDirection(String lowerText) {
    final incomeScore = _incomeKeywords.fold<int>(0, (score, keyword) {
      return lowerText.contains(keyword.toLowerCase()) ? score + 1 : score;
    });
    final expenseScore = _expenseKeywords.fold<int>(0, (score, keyword) {
      return lowerText.contains(keyword.toLowerCase()) ? score + 1 : score;
    });

    if (incomeScore > 0 && expenseScore == 0) return 'income';
    if (expenseScore > 0 && incomeScore == 0) return 'expense';
    if (incomeScore == expenseScore) return null;
    return incomeScore > expenseScore ? 'income' : 'expense';
  }

  num? _detectAmount(List<String> lines) {
    final amountPattern = RegExp(
      r'(?:฿|THB|บาท)?\s*([0-9][0-9,]*(?:\.[0-9]{1,2})?)',
      caseSensitive: false,
    );
    var bestAmount = 0.0;
    var bestScore = -1;

    for (final line in lines) {
      final lowerLine = line.toLowerCase();
      var lineScore = 0;
      for (final keyword in _amountKeywords) {
        if (lowerLine.contains(keyword.toLowerCase())) lineScore += 2;
      }
      if (lowerLine.contains('จำนวน') || lowerLine.contains('amount')) {
        lineScore += 1;
      }

      for (final match in amountPattern.allMatches(line)) {
        final raw = match.group(1);
        if (raw == null) continue;
        final normalized = raw.replaceAll(',', '');
        final value = double.tryParse(normalized);
        if (value == null || value <= 0 || value > 999999999) continue;

        var score = lineScore;
        if (lowerLine.contains('บาท') ||
            lowerLine.contains('thb') ||
            lowerLine.contains('฿')) {
          score += 1;
        }
        if (RegExp(r'[0-9],[0-9]{3}').hasMatch(raw)) score += 1;
        if (raw.contains('.')) score += 1;
        if (_looksLikeDateOrTime(line)) score -= 3;
        if (_looksLikePhoneOrReference(line)) score -= 2;

        if (score > bestScore || (score == bestScore && value > bestAmount)) {
          bestScore = score;
          bestAmount = value;
        }
      }
    }

    if (bestScore < 2 || bestAmount <= 0) return null;
    return bestAmount == bestAmount.truncateToDouble()
        ? bestAmount.toInt()
        : bestAmount;
  }

  bool _looksLikeDateOrTime(String line) {
    return RegExp(
      r'(\d{1,2}[/-]\d{1,2}[/-]\d{2,4}|\d{4}[/-]\d{1,2}[/-]\d{1,2}|\d{1,2}:\d{2})',
    ).hasMatch(line);
  }

  bool _looksLikePhoneOrReference(String line) {
    final lower = line.toLowerCase();
    return lower.contains('ref') ||
        lower.contains('อ้างอิง') ||
        lower.contains('tel') ||
        lower.contains('phone') ||
        RegExp(r'0[0-9]{8,9}').hasMatch(line);
  }

  DateTime? _detectDateTime(String text) {
    final numericDate = RegExp(
      r'(\d{1,2})[/-](\d{1,2})[/-](\d{2,4})|(\d{4})[/-](\d{1,2})[/-](\d{1,2})',
    ).firstMatch(text);
    DateTime? date;
    if (numericDate != null) {
      if (numericDate.group(1) != null) {
        final day = int.tryParse(numericDate.group(1)!);
        final month = int.tryParse(numericDate.group(2)!);
        final year = _normalizeYear(int.tryParse(numericDate.group(3)!) ?? 0);
        if (day != null && month != null && year != null) {
          date = DateTime(year, month, day);
        }
      } else {
        final year = _normalizeYear(int.tryParse(numericDate.group(4)!) ?? 0);
        final month = int.tryParse(numericDate.group(5)!);
        final day = int.tryParse(numericDate.group(6)!);
        if (day != null && month != null && year != null) {
          date = DateTime(year, month, day);
        }
      }
    }

    date ??= _detectMonthNameDate(text);
    if (date == null) return null;

    // Scan all candidates: the first regex hit may be a date fragment
    // (e.g. "05.06" inside "2024.05.06"), so skip matches embedded in a
    // longer digit/separator sequence and validate the ranges.
    for (final timeMatch in RegExp(
      r'(\d{1,2})[:.](\d{2})(?::(\d{2}))?',
    ).allMatches(text)) {
      final before = timeMatch.start > 0 ? text[timeMatch.start - 1] : '';
      final after = timeMatch.end < text.length
          ? text[timeMatch.end]
          : '';
      if (RegExp(r'[\d:.]').hasMatch(before) ||
          RegExp(r'[\d:.]').hasMatch(after)) {
        continue;
      }
      final hour = int.tryParse(timeMatch.group(1)!) ?? 0;
      final minute = int.tryParse(timeMatch.group(2)!) ?? 0;
      final second = int.tryParse(timeMatch.group(3) ?? '0') ?? 0;
      if (hour <= 23 && minute <= 59 && second <= 59) {
        return DateTime(
          date.year,
          date.month,
          date.day,
          hour,
          minute,
          second,
        );
      }
    }
    return DateTime(date.year, date.month, date.day);
  }

  DateTime? _detectMonthNameDate(String text) {
    final match = RegExp(
      r'(\d{1,2})\s*([A-Za-zก-๙.]+)\s*(\d{4})',
    ).firstMatch(text);
    if (match == null) return null;
    final day = int.tryParse(match.group(1)!);
    final monthToken = match.group(2)!.toLowerCase().replaceAll('.', '');
    final year = _normalizeYear(int.tryParse(match.group(3)!) ?? 0);
    final month =
        _monthNames[monthToken] ?? _monthNames[match.group(2)!.toLowerCase()];
    if (day == null || month == null || year == null) return null;
    return DateTime(year, month, day);
  }

  int? _normalizeYear(int year) {
    if (year <= 0) return null;
    if (year >= 2400 && year <= 2700) return year - 543;
    if (year < 100) return 2000 + year;
    return year;
  }
}
