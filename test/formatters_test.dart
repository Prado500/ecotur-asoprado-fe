import 'package:ecotur_app/models/tourist_service_model.dart';
import 'package:ecotur_app/utils/currency_formatter.dart';
import 'package:ecotur_app/utils/date_formatter.dart';
import 'package:flutter_test/flutter_test.dart';

// Nothing is doubled here: the formatters are pure functions. The texts are
// asserted letter by letter because producing them is all the functions do.

void main() {
  group('formatCop', () {
    test('writes zero without a separator', () {
      expect(formatCop(0), r'$0');
    });

    test('leaves an amount below a thousand without a separator', () {
      expect(formatCop(999), r'$999');
    });

    test('puts the first separator at a thousand', () {
      expect(formatCop(1000), r'$1.000');
    });

    test('groups a price of tens of thousands', () {
      expect(formatCop(85000), r'$85.000');
    });

    test('puts one separator for every three digits of a million', () {
      expect(formatCop(1234567), r'$1.234.567');
    });

    test('writes whole pesos for a price the API sends as "85000.00"', () {
      final package = TouristService.fromJson({
        'id': 83,
        'name': 'Ruta del arroz',
        'base_price': '85000.00',
      });

      expect(formatCop(package.basePrice), r'$85.000');
    });

    test('rounds cents to the nearest peso', () {
      expect(formatCop(85000.5), r'$85.001');
      expect(formatCop(84999.4), r'$84.999');
    });
  });

  group('formatLongDate', () {
    test('writes the day, the month in Spanish and the year', () {
      expect(formatLongDate(DateTime(2027, 1, 15)), '15 de enero de 2027');
    });

    test('names the last month and writes a one-digit day without a zero', () {
      expect(formatLongDate(DateTime(2026, 12, 5)), '5 de diciembre de 2026');
    });
  });

  group('formatApiDate', () {
    test('pads the month and the day with zeros', () {
      expect(formatApiDate(DateTime(2027, 1, 5)), '2027-01-05');
    });

    test('leaves a two-digit month and day as they are', () {
      expect(formatApiDate(DateTime(2026, 12, 31)), '2026-12-31');
    });

    test('gives back the day the API sent', () {
      expect(formatApiDate(DateTime.parse('2027-03-09')), '2027-03-09');
    });
  });

  group('formatLocalTime', () {
    // Each case starts from a time on the local clock and hands the function
    // the same moment in UTC, so it holds in whatever time zone the tests
    // run.
    test('shows a UTC moment at the time of its toLocal()', () {
      final onTheLocalClock = DateTime(2027, 1, 15, 17, 30);
      final fromTheApi = onTheLocalClock.toUtc();

      expect(fromTheApi.isUtc, isTrue);
      expect(formatLocalTime(fromTheApi), '5:30 p. m.');
      expect(
        formatLocalTime(fromTheApi),
        formatLocalTime(fromTheApi.toLocal()),
      );
    });

    test('pads the minutes and marks the morning', () {
      expect(
        formatLocalTime(DateTime(2027, 1, 15, 9, 5).toUtc()),
        '9:05 a. m.',
      );
    });

    test('writes midnight and noon as twelve', () {
      expect(
        formatLocalTime(DateTime(2027, 1, 15, 0, 7).toUtc()),
        '12:07 a. m.',
      );
      expect(formatLocalTime(DateTime(2027, 1, 15, 12).toUtc()), '12:00 p. m.');
    });
  });
}
