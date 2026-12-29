import 'package:flutter_test/flutter_test.dart';
import 'package:moviq/core/utils/formatters.dart';

void main() {
  group('Formatters', () {
    test('currency adds dollar sign and thousands separators', () {
      expect(Formatters.currency(12500), '\$12,500');
      expect(Formatters.currency(85000), '\$85,000');
      expect(Formatters.currency(999), '\$999');
      expect(Formatters.currency(1250000), '\$1,250,000');
    });

    test('date formats day, short month and year', () {
      expect(Formatters.date(DateTime(2026, 12, 29)), '29 Dec 2026');
      expect(Formatters.date(DateTime(2026, 1, 5)), '5 Jan 2026');
    });

    test('time formats 12-hour clock', () {
      expect(Formatters.time(DateTime(2026, 1, 1, 0, 5)), '12:05 AM');
      expect(Formatters.time(DateTime(2026, 1, 1, 9, 30)), '9:30 AM');
      expect(Formatters.time(DateTime(2026, 1, 1, 14, 7)), '2:07 PM');
    });
  });
}
