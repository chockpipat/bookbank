import 'package:flutter_test/flutter_test.dart';

import 'package:bookbank/features/transaction/transaction_scan/utils/slip_parser.dart';

void main() {
  const parser = SlipParser();

  test('parses Thai bank slip amount direction and date', () {
    final result = parser.parse('''
SCB Easy
โอนเงินสำเร็จ
จำนวนเงิน 1,250.50 บาท
จาก กสิกรไทย ไป ไทยพาณิชย์
12 ก.พ. 2568 14:30 น.
''');

    expect(result.status, 'review');
    expect(result.amount, 1250.5);
    expect(result.direction, isNull);
    expect(result.bank, isNotNull);
    expect(result.dateTime, isNotNull);
  });

  test('detects income direction and Buddhist year', () {
    final result = parser.parse('''
K PLUS
เงินเข้า บัญชี 3000.00 บาท
03/03/2569
''');

    expect(result.direction, 'income');
    expect(result.amount, 3000);
    expect(result.dateTime?.year, 2026);
  });

  test('rejects text without slip keywords', () {
    final result = parser.parse('Hello world\n12345');
    expect(result.status, 'not_slip');
  });
}
