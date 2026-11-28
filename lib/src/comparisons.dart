/// Comparison and "is*" helpers — date-fns-style.
///
/// Nepal-aware defaults:
/// - **Week starts on Sunday** (standard in Nepal).
/// - **Weekend = Saturday only** by default.
library;

import 'data.dart';
import 'nepali_date.dart';

// ─── Interval type ───

/// A start–end pair of [NepaliDate]s.
class NepaliInterval {
  /// Start of the interval (inclusive).
  final NepaliDate start;

  /// End of the interval (inclusive).
  final NepaliDate end;

  /// Creates a [NepaliInterval].
  const NepaliInterval(this.start, this.end);
}

// ─── equality / sameness ───

/// True when both dates fall on the same calendar day.
bool isSameDay(NepaliDate a, NepaliDate b) => a.isSameDay(b);

/// True when both dates fall in the same BS month.
bool isSameMonth(NepaliDate a, NepaliDate b) =>
    a.getYear() == b.getYear() && a.getMonth() == b.getMonth();

/// True when both dates fall in the same BS year.
bool isSameYear(NepaliDate a, NepaliDate b) => a.getYear() == b.getYear();

/// True when both dates fall in the same week.
bool isSameWeek(NepaliDate a, NepaliDate b, {int weekStartsOn = 0}) =>
    startOfWeek(
      a,
      weekStartsOn: weekStartsOn,
    ).isSameDay(startOfWeek(b, weekStartsOn: weekStartsOn));

// ─── today / yesterday / this … ───

/// True if [date] is the current Nepal-time calendar day.
bool isToday(NepaliDate date) => isSameDay(date, NepaliDate.now());

/// True if [date] is the day before today.
bool isYesterday(NepaliDate date) =>
    isSameDay(date, NepaliDate.now().addDays(-1));

/// True if [date] is the day after today.
bool isTomorrow(NepaliDate date) =>
    isSameDay(date, NepaliDate.now().addDays(1));

/// True if [date] falls in the current BS month.
bool isThisMonth(NepaliDate date) => isSameMonth(date, NepaliDate.now());

/// True if [date] falls in the current BS year.
bool isThisYear(NepaliDate date) => isSameYear(date, NepaliDate.now());

/// True if [date] falls in the current BS week.
bool isThisWeek(NepaliDate date, {int weekStartsOn = 0}) =>
    isSameWeek(date, NepaliDate.now(), weekStartsOn: weekStartsOn);

// ─── weekday / weekend / month-edge ───

/// True if the date falls on a weekend day.
///
/// Default weekend is `[6]` (Saturday only). Pass `[0, 6]` for Sun+Sat.
bool isWeekend(NepaliDate date, {List<int> weekendDays = const [6]}) =>
    weekendDays.contains(date.getDay());

/// True if Saturday (Nepal's weekly holiday).
bool isSaturday(NepaliDate date) => date.getDay() == 6;

/// True if Sunday.
bool isSunday(NepaliDate date) => date.getDay() == 0;

/// True if Monday.
bool isMonday(NepaliDate date) => date.getDay() == 1;

/// True if Tuesday.
bool isTuesday(NepaliDate date) => date.getDay() == 2;

/// True if Wednesday.
bool isWednesday(NepaliDate date) => date.getDay() == 3;

/// True if Thursday.
bool isThursday(NepaliDate date) => date.getDay() == 4;

/// True if Friday.
bool isFriday(NepaliDate date) => date.getDay() == 5;

/// True if [date].getDate() == 1 (first day of BS month).
bool isFirstDayOfMonth(NepaliDate date) => date.getDate() == 1;

/// True if [date].getDate() equals the last day of its BS month.
bool isLastDayOfMonth(NepaliDate date) =>
    date.getDate() == daysInBsMonth(date.getYear(), date.getMonth());

/// True if the BS year is a 366-day year.
bool isLeapYear(NepaliDate date) => date.daysInYear() == 366;

// ─── ordering ───

/// True if [a] precedes [b].
bool isBefore(NepaliDate a, NepaliDate b) => a.isBefore(b);

/// True if [a] follows [b].
bool isAfter(NepaliDate a, NepaliDate b) => a.isAfter(b);

/// True if both refer to the same instant.
bool isEqual(NepaliDate a, NepaliDate b) =>
    a.toDateTimeUtc().millisecondsSinceEpoch ==
    b.toDateTimeUtc().millisecondsSinceEpoch;

// ─── intervals ───

/// True if [date] is between [interval].start and [interval].end (inclusive).
///
/// Throws [RangeError] if the interval is reversed.
bool isWithinInterval(NepaliDate date, NepaliInterval interval) {
  if (interval.start.isAfter(interval.end)) {
    throw RangeError('isWithinInterval: interval start is after end');
  }
  return !date.isBefore(interval.start) && !date.isAfter(interval.end);
}

/// True if two intervals share at least one day.
bool areIntervalsOverlapping(NepaliInterval a, NepaliInterval b) {
  if (a.start.isAfter(a.end) || b.start.isAfter(b.end)) {
    throw RangeError('areIntervalsOverlapping: interval start after end');
  }
  return !a.end.isBefore(b.start) && !b.end.isBefore(a.start);
}

// ─── start/end of week ───

/// Returns a new instance at the start of the week.
///
/// [weekStartsOn] defaults to 0 (Sunday — Nepal standard).
NepaliDate startOfWeek(NepaliDate date, {int weekStartsOn = 0}) =>
    date.startOfWeek(weekStartsOn: weekStartsOn);

/// Returns a new instance at the end of the week.
NepaliDate endOfWeek(NepaliDate date, {int weekStartsOn = 0}) =>
    date.endOfWeek(weekStartsOn: weekStartsOn);
