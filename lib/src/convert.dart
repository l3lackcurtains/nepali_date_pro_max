/// Core BS ↔ AD conversion logic.
///
/// Strategy: count days. We anchor BS 1975-01-01 to AD 1918-04-13 (Saturday).
/// To convert we count whole days from the anchor.
library;

import 'data.dart';
import 'types.dart';

const int _msPerDay = 86400000;

/// Nepal Time offset in milliseconds (UTC+05:45).
const int kNptOffsetMs = (5 * 60 + 45) * 60 * 1000;

// ─── anchor as epoch milliseconds (UTC midnight 1918-04-13) ───
final int _anchorUtcMs = DateTime.utc(
  kAnchorAdYear,
  kAnchorAdMonth,
  kAnchorAdDay,
).millisecondsSinceEpoch;

/// Days from the BS anchor (BS 1975-01-01) to the given BS date.
/// Returns 0 for the anchor date itself; positive for later dates.
int _bsToDayIndex(int year, int month, int day) {
  if (year < kFirstBsYear || year > kLastBsYear) {
    throw RangeError(
      'BS year $year is outside supported range [$kFirstBsYear, $kLastBsYear]',
    );
  }
  if (month < 1 || month > 12) {
    throw RangeError('BS month $month is invalid (must be 1..12)');
  }
  final dim = daysInBsMonth(year, month);
  if (day < 1 || day > dim) {
    throw RangeError('BS day $day is invalid for $year-$month (1..$dim)');
  }

  var total = 0;
  for (var y = kFirstBsYear; y < year; y++) {
    total += kBsYearTotals[y]!;
  }
  final row = kBsYearData[year]!;
  for (var m = 1; m < month; m++) {
    total += row[m - 1];
  }
  total += day - 1;
  return total;
}

/// Inverse of [_bsToDayIndex]: from a non-negative day count, find the BS date.
BsDate _dayIndexToBs(int days) {
  if (days < 0) {
    throw RangeError(
      'Date is before the supported range (BS $kFirstBsYear-01-01 / AD 1918-04-13)',
    );
  }
  var remaining = days;
  var year = kFirstBsYear;
  while (year <= kLastBsYear) {
    final total = kBsYearTotals[year]!;
    if (remaining < total) break;
    remaining -= total;
    year++;
  }
  if (year > kLastBsYear) {
    throw RangeError('Date is after the supported range (BS $kLastBsYear end)');
  }
  final row = kBsYearData[year]!;
  var month = 1;
  while (month <= 12) {
    final dim = row[month - 1];
    if (remaining < dim) break;
    remaining -= dim;
    month++;
  }
  return BsDate(year, month, remaining + 1);
}

/// Convert a Bikram Sambat date to a Gregorian (AD) date.
///
/// - [year]: BS year (1975–2099)
/// - [month]: BS month 1..12 (1=Baishakh)
/// - [day]: BS day 1..(month length)
///
/// Returns a plain [AdDate].
///
/// ```dart
/// bsToAd(2081, 1, 1) // AdDate(2024, 4, 13)
/// ```
///
/// Throws [RangeError] if inputs are out of range.
AdDate bsToAd(int year, int month, int day) {
  final days = _bsToDayIndex(year, month, day);
  final ts = _anchorUtcMs + days * _msPerDay;
  final d = DateTime.fromMillisecondsSinceEpoch(ts, isUtc: true);
  return AdDate(d.year, d.month, d.day);
}

/// Convert a Gregorian (AD) date to a Bikram Sambat date.
///
/// - [year]: AD year
/// - [month]: AD month 1..12
/// - [day]: AD day 1..31
///
/// Returns a plain [BsDate].
///
/// ```dart
/// adToBs(2024, 4, 13) // BsDate(2081, 1, 1)
/// ```
///
/// Throws [RangeError] if the AD date falls outside the supported BS range.
BsDate adToBs(int year, int month, int day) {
  final d = DateTime.utc(year, month, day);
  if (d.year != year || d.month != month || d.day != day) {
    throw RangeError('AD date $year-$month-$day is not valid');
  }
  final ts = d.millisecondsSinceEpoch;
  final days = ((ts - _anchorUtcMs) / _msPerDay).round();
  return _dayIndexToBs(days);
}

/// Convert a Dart [DateTime] to a BS date, applying Nepal Time (UTC+05:45).
///
/// The time-of-day is stripped; only the calendar date is converted.
///
/// ```dart
/// fromJsDate(DateTime.now()) // current BS date
/// ```
BsDate fromJsDate(DateTime date) {
  final shifted = DateTime.fromMillisecondsSinceEpoch(
    date.millisecondsSinceEpoch + kNptOffsetMs,
    isUtc: true,
  );
  return adToBs(shifted.year, shifted.month, shifted.day);
}

/// Day-of-week (0=Sunday … 6=Saturday) for a BS date.
///
/// Computed from the anchor — independent of host timezone.
int bsWeekday(int year, int month, int day) {
  final days = _bsToDayIndex(year, month, day);
  return ((kAnchorWeekday + days) % 7 + 7) % 7;
}

/// Day-of-year for a BS date (1..365 or 1..366).
///
/// Throws [RangeError] if [year] is outside [[kFirstBsYear], [kLastBsYear]],
/// [month] is not 1..12, or [day] is not a valid day of that month.
int bsDayOfYear(int year, int month, int day) {
  if (year < kFirstBsYear || year > kLastBsYear) {
    throw RangeError(
      'BS year $year is outside supported range [$kFirstBsYear, $kLastBsYear]',
    );
  }
  if (month < 1 || month > 12) {
    throw RangeError('BS month $month is invalid (must be 1..12)');
  }
  final dim = daysInBsMonth(year, month);
  if (day < 1 || day > dim) {
    throw RangeError('BS day $day is invalid for $year-$month (1..$dim)');
  }
  var n = day;
  final row = kBsYearData[year]!;
  for (var m = 1; m < month; m++) {
    n += row[m - 1];
  }
  return n;
}

/// Inverse of [bsDayOfYear]: get `{month, day}` from a BS year + dayOfYear.
///
/// Returns a [MonthDay] — the Dart equivalent of the `{ month, day }` object
/// returned by the TypeScript sibling package.
///
/// ```dart
/// bsFromDayOfYear(2081, 1) // MonthDay(1, 1)
/// ```
///
/// Throws [RangeError] if [year] is out of range or [dayOfYear] is not a valid
/// day of that BS year.
MonthDay bsFromDayOfYear(int year, int dayOfYear) {
  final total = daysInBsYear(year);
  if (dayOfYear < 1 || dayOfYear > total) {
    throw RangeError(
      'dayOfYear $dayOfYear is invalid for BS $year (1..$total)',
    );
  }
  final row = kBsYearData[year]!;
  var remaining = dayOfYear;
  for (var m = 1; m <= 12; m++) {
    final dim = row[m - 1];
    if (remaining <= dim) return MonthDay(m, remaining);
    remaining -= dim;
  }
  throw StateError('bsFromDayOfYear: internal error');
}
