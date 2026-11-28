/// Human-readable distance formatters — locale-driven.
///
/// Three functions:
///
///   [formatDistance]        — plain duration, no suffix
///   [formatDistanceToNow]   — past/future vs. now, with suffix
///   [formatRelative]        — smart relative phrasing
///
/// Polymorphic inputs: [NepaliDate], [DateTime], int (ms timestamp).
library;

import 'diff.dart';
import 'format.dart';
import 'locale.dart';
import 'nepali_date.dart';

/// Anything the distance/relative functions can accept.
typedef DateInput = Object;

/// Coerce any supported input into a [NepaliDate].
///
/// Accepts [NepaliDate], [DateTime], or int (millisecond timestamp).
NepaliDate toNepaliDate(DateInput input) {
  if (input is NepaliDate) return input;
  if (input is DateTime) return NepaliDate.fromDateTime(input);
  if (input is int) {
    return NepaliDate.fromDateTime(DateTime.fromMillisecondsSinceEpoch(input));
  }
  throw ArgumentError(
    'toNepaliDate: input must be NepaliDate, DateTime, or int (ms timestamp)',
  );
}

// ─── internal core ───

NepaliLocale _resolveLocale(Object? locale) => resolveLocaleArg(locale);

String _distanceCore(NepaliDate a, NepaliDate b, LocaleRelativeTime s) {
  final absMs = differenceInMilliseconds(a, b).abs();

  // Whole units are **rounded** (half away from zero) — matching the
  // TypeScript sibling, which uses `Math.round` for every threshold.
  final minutes = (absMs / 60000).round();
  final hours = (absMs / 3600000).round();
  final days = (absMs / 86400000).round();

  if (absMs < 60000) return s.lessThanMinute;
  if (minutes < 45) return s.minute(minutes);
  if (minutes < 90) return s.aboutHour(1);
  if (hours < 24) return s.aboutHour(hours);
  if (hours < 42) return s.aboutDay(1);
  if (days < 30) return s.day(days);
  if (days < 60) return s.aboutMonth(1);
  if (days < 365) return s.month((days / 30).round());
  if (days < 365 * 2) {
    final y = days / 365;
    if (y < 1.25) return s.aboutYear(1);
    if (y < 1.75) return s.almostYear(2);
    return s.overYear(1);
  }
  return s.year((days / 365).floor());
}

String _distanceWithSuffix(NepaliDate a, NepaliDate b, LocaleRelativeTime s) {
  final core = _distanceCore(a, b, s);
  return differenceInMilliseconds(a, b) > 0 ? s.inFuture(core) : s.ago(core);
}

String _relativeCore(NepaliDate d, NepaliDate base, Object? locale) {
  final loc = resolveLocaleArg(locale);
  final s = resolveRelativeTime(loc);
  // Every phrase below is relative to `base` (which defaults to now).
  final days = differenceInCalendarDays(d, base);
  if (days == 0) return s.today;
  if (days == -1) return s.yesterday;
  if (days == 1) return s.tomorrow;
  if (days > 0 && days <= 7) return s.inNDays(days);
  if (days < 0 && days >= -7) return s.nDaysAgo(-days);
  // Fall back to an absolute date. An explicitly requested locale wins;
  // otherwise the date's own (possibly pinned) locale is used.
  return formatBs(d.toBs(), 'YYYY-MM-DD', locale: locale ?? d.getLocaleName());
}

// ─── Public API ───

/// Plain-duration distance between two moments. **No suffix.**
///
/// ```dart
/// formatDistance(a, b)                    // "7 days"
/// formatDistance(a, b, locale: 'ne')      // "७ दिन"
/// ```
String formatDistance(DateInput a, DateInput b, {Object? locale}) {
  final loc = _resolveLocale(locale);
  return _distanceCore(
    toNepaliDate(a),
    toNepaliDate(b),
    resolveRelativeTime(loc),
  );
}

/// Time-ago / time-until vs. now. **Always includes a past/future suffix.**
///
/// ```dart
/// formatDistanceToNow(post.createdAt)   // "5 minutes ago"
/// ```
String formatDistanceToNow(DateInput input, {Object? locale}) {
  final loc = _resolveLocale(locale);
  return _distanceWithSuffix(
    toNepaliDate(input),
    NepaliDate.now(),
    resolveRelativeTime(loc),
  );
}

/// Smart relative phrasing: `"yesterday"`, `"today"`, `"tomorrow"`,
/// `"in N days"`, `"N days ago"`, falling back to `"YYYY-MM-DD"`.
///
/// Every phrase is relative to [base] (which defaults to *now*), never to the
/// wall clock — so the result is stable and reproducible.
///
/// ```dart
/// final base = NepaliDate.fromBs(2081, 6, 15);
/// formatRelative(base.addDays(-1), base: base); // "yesterday"
/// ```
String formatRelative(DateInput date, {DateInput? base, Object? locale}) {
  final b = base != null ? toNepaliDate(base) : NepaliDate.now();
  return _relativeCore(toNepaliDate(date), b, locale);
}
