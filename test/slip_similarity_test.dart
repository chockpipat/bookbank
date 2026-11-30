import 'package:flutter_test/flutter_test.dart';

import 'package:bookbank/features/transaction/transaction_scan/utils/slip_similarity.dart';

void main() {
  test('textSimilarity is high for same slip layout text', () {
    const a = 'SCB โอนเงิน จำนวนเงิน 1,000 บาท วันที่ 12 ก.พ. 2568';
    const b = 'SCB โอนเงิน จำนวนเงิน 2,500 บาท วันที่ 13 มี.ค. 2568';
    final score = SlipSimilarity.textSimilarity(a, b);
    expect(score, greaterThan(0.3));
  });

  test('textSimilarity is low for unrelated text', () {
    final score = SlipSimilarity.textSimilarity(
      'SCB โอนเงิน จำนวนเงิน บาท',
      'cat dog park sunny weather',
    );
    expect(score, 0);
  });

  test('normalizeText converts Thai digits and strips punctuation', () {
    expect(SlipSimilarity.normalizeText('๑๒๓ บาท!'), '123 บาท');
  });

  test('hashSimilarity is 1 for identical and lower for different', () {
    const hash =
        '1010101010101010101010101010101010101010101010101010101010101010';
    expect(SlipSimilarity.hashSimilarity(hash, hash), 1);
    final flipped = StringBuffer();
    for (var i = 0; i < hash.length; i++) {
      flipped.write(hash[i] == '1' ? '0' : '1');
    }
    expect(SlipSimilarity.hashSimilarity(hash, flipped.toString()), 0);
  });
}
