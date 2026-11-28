/// Difference helpers — date-fns-style.
///
/// Each function returns a signed integer representing `a − b` in the named
/// unit. "Calendar" variants count boundary crossings; non-calendar variants
/// count whole units of duration.
library;

import 'internal.dart';
import 'nepali_date.dart';

/// Signed whole days, `a − b`, by elapsed time.
int differenceInDays(NepaliDate a, NepaliDate b) => a.diffDays(b);

/// Signed whole weeks, `a − b`, truncated towards zero.
int differenceInWeeks(NepaliDate a, NepaliDate b) =>
    wholeUnits(differenceInDays(a, b) / 7);

/// Signed whole hours, truncated towards zero.
int differenceInHours(NepaliDate a, NepaliDate b) =>
    wholeUnits(differenceInMilliseconds(a, b) / 3600000);

/// Signed whole minutes, truncated towards zero.
int differenceInMinutes(NepaliDate a, NepaliDate b) =>
    wholeUnits(differenceInMilliseconds(a, b) / 60000);

/// Signed whole seconds, truncated towards zero.
int differenceInSeconds(NepaliDate a, NepaliDate b) =>
    wholeUnits(differenceInMilliseconds(a, b) / 1000);

/// Signed milliseconds, `a − b`.
int differenceInMilliseconds(NepaliDate a, NepaliDate b) =>
    a.toDateTimeUtc().millisecondsSinceEpoch -
    b.toDateTimeUtc().millisecondsSinceEpoch;

/// Calendar-day difference, ignoring time-of-day.
int differenceInCalendarDays(NepaliDate a, NepaliDate b) {
  final aStart = NepaliDate.fromBs(a.getYear(), a.getMonth(), a.getDate());
  final bStart = NepaliDate.fromBs(b.getYear(), b.getMonth(), b.getDate());
  return aStart.diffDays(bStart);
}

/// Number of BS month-boundaries crossed (signed).
int differenceInCalendarMonths(NepaliDate a, NepaliDate b) =>
    (a.getYear() - b.getYear()) * 12 + (a.getMonth() - b.getMonth());

/// Whole BS months between, signed.
///
/// If `a` is after `b` but the day-of-month is earlier, the count is reduced
/// by 1 (matches date-fns behavior).
int differenceInMonths(NepaliDate a, NepaliDate b) {
  final sign = a.isBefore(b) ? -1 : 1;
  final later = sign == 1 ? a : b;
  final earlier = sign == 1 ? b : a;
  var months = differenceInCalendarMonths(later, earlier);
  if (later.getDate() < earlier.getDate()) months -= 1;
  if (months <= 0) return 0;
  return sign * months;
}

/// Number of BS year-boundaries crossed (signed).
int differenceInCalendarYears(NepaliDate a, NepaliDate b) =>
    a.getYear() - b.getYear();

/// Whole BS years between, signed.
int differenceInYears(NepaliDate a, NepaliDate b) =>
    wholeUnits(differenceInMonths(a, b) / 12);
