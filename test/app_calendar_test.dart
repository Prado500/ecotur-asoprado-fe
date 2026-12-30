import 'package:ecotur_app/theme/app_theme.dart';
import 'package:ecotur_app/widgets/common/app_calendar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// The days the calendar of these tests reaches: from the middle of January
/// to the middle of March of 2027.
final firstDay = DateTime(2027, 1, 10);
final lastDay = DateTime(2027, 3, 20);

/// The only two days that can be chosen.
final offeredDay = DateTime(2027, 1, 15);
final marchOfferedDay = DateTime(2027, 3, 5);

/// The cell of [day] in the month on screen.
Finder cellOf(DateTime day) => find.byKey(ValueKey<DateTime>(day));

/// Mounts a calendar where only [offeredDay] and [marchOfferedDay] can be
/// chosen, and collects in [chosen] the days the person chooses.
///
/// It is mounted inside an application with the theme of the client: the
/// arrows of the calendar carry a tooltip, which needs one around it.
Future<void> pumpCalendar(
  WidgetTester tester,
  List<DateTime> chosen, {
  DateTime? initialMonth,
}) {
  return tester.pumpWidget(
    MaterialApp(
      theme: buildAppTheme(),
      home: Scaffold(
        body: Center(
          child: AppCalendar(
            firstDay: firstDay,
            lastDay: lastDay,
            initialMonth: initialMonth,
            isDayEnabled: (day) => day == offeredDay || day == marchOfferedDay,
            onDaySelected: chosen.add,
          ),
        ),
      ),
    ),
  );
}

void main() {
  group('monthCells', () {
    test('starts on the first cell a month that begins on a Sunday', () {
      // 1 August 2027 is a Sunday.
      final cells = monthCells(DateTime(2027, 8));

      expect(cells.first, DateTime(2027, 8, 1));
      expect(cells.whereType<DateTime>(), hasLength(31));
    });

    test('leaves six empty cells before a month that begins on a '
        'Saturday', () {
      // 1 May 2027 is a Saturday.
      final cells = monthCells(DateTime(2027, 5));

      expect(cells.take(6), everyElement(isNull));
      expect(cells[6], DateTime(2027, 5, 1));
      expect(cells.whereType<DateTime>().last, DateTime(2027, 5, 31));
    });

    test('gives February its 29 days in a leap year and 28 in another', () {
      expect(
        monthCells(DateTime(2028, 2)).whereType<DateTime>(),
        hasLength(29),
      );
      expect(
        monthCells(DateTime(2027, 2)).whereType<DateTime>(),
        hasLength(28),
      );
    });

    test('always has six weeks of cells, whatever day of the month it is '
        'asked with', () {
      expect(monthCells(DateTime(2027, 2, 17)), hasLength(42));
      expect(monthCells(DateTime(2027, 5, 31)), hasLength(42));
    });
  });

  group('AppCalendar', () {
    testWidgets('hands over the day the person taps when it can be chosen', (
      tester,
    ) async {
      final chosen = <DateTime>[];
      await pumpCalendar(tester, chosen);

      await tester.tap(cellOf(offeredDay));

      expect(chosen, [offeredDay]);
    });

    testWidgets('does nothing when the person taps a day that cannot be '
        'chosen', (tester) async {
      final chosen = <DateTime>[];
      await pumpCalendar(tester, chosen);

      await tester.tap(cellOf(DateTime(2027, 1, 16)));

      expect(chosen, isEmpty);
    });

    testWidgets('opens on the month it is asked for and shows its days', (
      tester,
    ) async {
      await pumpCalendar(tester, [], initialMonth: marchOfferedDay);

      expect(cellOf(marchOfferedDay), findsOneWidget);
      expect(cellOf(offeredDay), findsNothing);
    });

    testWidgets('moves to the next month and stops at the month of the '
        'last day', (tester) async {
      final chosen = <DateTime>[];
      await pumpCalendar(tester, chosen);
      final next = find.byKey(const Key('calendar_next_month'));

      await tester.tap(next);
      await tester.pump();
      await tester.tap(next);
      await tester.pump();

      expect(cellOf(marchOfferedDay), findsOneWidget);
      expect(tester.widget<IconButton>(next).onPressed, isNull);

      await tester.tap(cellOf(marchOfferedDay));

      expect(chosen, [marchOfferedDay]);
    });

    testWidgets('cannot go back from the month of the first day', (
      tester,
    ) async {
      await pumpCalendar(tester, []);

      final previous = find.byKey(const Key('calendar_previous_month'));

      expect(tester.widget<IconButton>(previous).onPressed, isNull);
      expect(cellOf(offeredDay), findsOneWidget);
    });
  });
}
