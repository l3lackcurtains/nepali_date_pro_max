/// Standalone arithmetic helpers — date-fns-style functional wrappers around
/// the immutable methods on [NepaliDate].
library;

import 'nepali_date.dart';

/// Returns a new [NepaliDate] with [n] days added.
NepaliDate addDays(NepaliDate date, int n) => date.addDays(n);

/// Returns a new [NepaliDate] with [n] days subtracted.
NepaliDate subDays(NepaliDate date, int n) => date.addDays(-n);

/// Returns a new [NepaliDate] with [n] BS-months added.
NepaliDate addMonths(NepaliDate date, int n) => date.addMonths(n);

/// Returns a new [NepaliDate] with [n] BS-months subtracted.
NepaliDate subMonths(NepaliDate date, int n) => date.addMonths(-n);

/// Returns a new [NepaliDate] with [n] BS-years added.
NepaliDate addYears(NepaliDate date, int n) => date.addYears(n);

/// Returns a new [NepaliDate] with [n] BS-years subtracted.
NepaliDate subYears(NepaliDate date, int n) => date.addYears(-n);

/// Returns a new [NepaliDate] with [n] hours added.
NepaliDate addHours(NepaliDate date, int n) => date.addHours(n);

/// Returns a new [NepaliDate] with [n] hours subtracted.
NepaliDate subHours(NepaliDate date, int n) => date.addHours(-n);

/// Returns a new [NepaliDate] with [n] minutes added.
NepaliDate addMinutes(NepaliDate date, int n) => date.addMinutes(n);

/// Returns a new [NepaliDate] with [n] minutes subtracted.
NepaliDate subMinutes(NepaliDate date, int n) => date.addMinutes(-n);

/// Returns a new [NepaliDate] with [n] seconds added.
NepaliDate addSeconds(NepaliDate date, int n) => date.addSeconds(n);

/// Returns a new [NepaliDate] with [n] seconds subtracted.
NepaliDate subSeconds(NepaliDate date, int n) => date.addSeconds(-n);

/// Returns a new [NepaliDate] with [n] milliseconds added.
NepaliDate addMilliseconds(NepaliDate date, int n) => date.addMilliseconds(n);

/// Returns a new [NepaliDate] with [n] milliseconds subtracted.
NepaliDate subMilliseconds(NepaliDate date, int n) => date.addMilliseconds(-n);
