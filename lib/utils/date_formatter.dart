/// Turns dates and times into the words a person reads and into the text the
/// API takes, without a formatting package.
///
/// The API speaks of two different things. A calendar day (the date of a
/// reservation, an end of an availability window) is a [DateTime] of which
/// only the year, the month and the day mean something. A moment (when a
/// payment expires) arrives in UTC and is shown in local time.
library;

const List<String> _monthNames = [
  'enero',
  'febrero',
  'marzo',
  'abril',
  'mayo',
  'junio',
  'julio',
  'agosto',
  'septiembre',
  'octubre',
  'noviembre',
  'diciembre',
];

/// A calendar day as a person reads it: "15 de enero de 2027".
///
/// It reads the year, the month and the day of [date] as they are: a moment
/// in UTC is turned into local time by whoever calls, before asking.
String formatLongDate(DateTime date) =>
    '${date.day} de ${_monthNames[date.month - 1]} de ${date.year}';

/// The local time of day of a [moment] the API gave in UTC: "5:30 p. m.".
///
/// It says the time and not the day: a deadline that falls on another day
/// needs its date next to it.
String formatLocalTime(DateTime moment) {
  final local = moment.toLocal();
  final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
  final minute = local.minute.toString().padLeft(2, '0');
  final period = local.hour < 12 ? 'a. m.' : 'p. m.';
  return '$hour:$minute $period';
}

/// How far behind UTC Colombia is, all year round.
const Duration _colombiaOffset = Duration(hours: 5);

/// The calendar day it is in Colombia, whatever the time zone of the device.
///
/// The API decides by that day until when a reservation can be cancelled, so
/// the day of the device is not the one to compare with.
DateTime todayInColombia() {
  final now = DateTime.now().toUtc().subtract(_colombiaOffset);
  return DateTime(now.year, now.month, now.day);
}

/// A calendar day as the API takes it: `AAAA-MM-DD`, with its leading zeros.
String formatApiDate(DateTime date) {
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}
