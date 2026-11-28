/// Standalone bounds helpers (start/end of month/year/week/day).
library;

import 'nepali_date.dart';

/// Returns a new instance at the first day of [date]'s BS month.
NepaliDate startOfMonth(NepaliDate date) => date.startOfMonth();

/// Returns a new instance at the last day of [date]'s BS month.
NepaliDate endOfMonth(NepaliDate date) => date.endOfMonth();

/// Returns a new instance at Baishakh 1 of [date]'s BS year.
NepaliDate startOfYear(NepaliDate date) => date.startOfYear();

/// Returns a new instance at the last day of Chaitra of [date]'s BS year.
NepaliDate endOfYear(NepaliDate date) => date.endOfYear();

/// Returns a new instance at 00:00:00.000 on the same calendar day.
NepaliDate startOfDay(NepaliDate date) => date.startOfDay();

/// Returns a new instance at 23:59:59.999 on the same calendar day.
NepaliDate endOfDay(NepaliDate date) => date.endOfDay();

/// Returns a new instance at the start of the week.
///
/// [weekStartsOn] defaults to 0 (Sunday — Nepal standard).
NepaliDate startOfWeek(NepaliDate date, {int weekStartsOn = 0}) =>
    date.startOfWeek(weekStartsOn: weekStartsOn);

/// Returns a new instance at the end of the week.
NepaliDate endOfWeek(NepaliDate date, {int weekStartsOn = 0}) =>
    date.endOfWeek(weekStartsOn: weekStartsOn);
