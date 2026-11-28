/// Immutable field setters — date-fns-style. Each function returns a NEW
/// [NepaliDate]; the input is never modified.
///
/// When the new field would make the date invalid (e.g. setting the month to
/// one that only has 30 days while the day-of-month is 31), the day-of-month
/// is **clamped down** to the last valid day of that month.
///
/// The exception is [setDate], which **throws** a [RangeError] for a
/// day-of-month that does not exist in the (unchanged) month.
library;

import 'nepali_date.dart';

/// Returns a new instance with the BS year set to [year]. Clamps day-of-month.
NepaliDate setYear(NepaliDate date, int year) => date.setYear(year);

/// Returns a new instance with the BS month set (1..12). Clamps day-of-month.
NepaliDate setMonth(NepaliDate date, int month) => date.setMonth(month);

/// Returns a new instance with the day-of-month set.
/// Throws [RangeError] if [day] is out of valid range.
NepaliDate setDate(NepaliDate date, int day) => date.setDate(day);

/// Returns a new instance moved to a specific day of week within the same week.
///
/// [weekday]: 0=Sunday … 6=Saturday. Default [weekStartsOn] is 0 (Sunday).
NepaliDate setDay(NepaliDate date, int weekday, {int weekStartsOn = 0}) =>
    date.setDay(weekday, weekStartsOn: weekStartsOn);

/// Returns a new instance with the day-of-year set (1..(365|366)).
NepaliDate setDayOfYear(NepaliDate date, int dayOfYear) =>
    date.setDayOfYear(dayOfYear);

/// Returns a new instance with the hour-of-day set (0..23).
NepaliDate setHours(NepaliDate date, int hours) => date.setHours(hours);

/// Returns a new instance with the minute-of-hour set (0..59).
NepaliDate setMinutes(NepaliDate date, int minutes) => date.setMinutes(minutes);

/// Returns a new instance with the second-of-minute set (0..59).
NepaliDate setSeconds(NepaliDate date, int seconds) => date.setSeconds(seconds);

/// Returns a new instance with the millisecond-of-second set (0..999).
NepaliDate setMilliseconds(NepaliDate date, int ms) => date.setMilliseconds(ms);
