import 'package:expense_tracker/shared/utils/formatters.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('formatAmount', () {
    test('formats USD with dollar symbol', () {
      expect(formatAmount(12.5), '\$12.50');
    });

    test('formats non-USD with currency prefix', () {
      expect(formatAmount(10, currency: 'EUR'), 'EUR 10.00');
    });
  });

  group('formatPercentage', () {
    test('formats percentage from 0-100 scale', () {
      expect(formatPercentage(25), '25.0%');
    });
  });
}
