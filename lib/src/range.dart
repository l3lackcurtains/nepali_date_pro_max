/// Cross-calendar range conversion.
///
/// Convert a date range expressed in one calendar (AD or BS) and project it
/// into the other. Two granularities:
///
///   - **Endpoint conversion** — convert just `start` and `end`.
///   - **Full enumeration** — every day in the range, projected and optionally
///     formatted.
library;

import 'constants.dart';
import 'convert.dart';
import 'format.dart';
import 'internal.dart';
import 'nepali_date.dart';
import 'types.dart';

/// Throws [RangeError] if [date] is not a real Gregorian calendar date
/// (e.g. `2024-02-30`).
void _validateAdDate(AdDate date) {
  final d = DateTime.utc(date.year, date.month, date.day);
  if (d.year != date.year || d.month != date.month || d.day != date.day) {
    throw RangeError(
      'AD date ${date.year}-${date.month}-${date.day} is not valid',
    );
  }
}

/// Convert just the bounds of an AD range into BS.
///
/// ```dart
/// convertAdRangeToBs(AdDate(2024, 1, 1), AdDate(2024, 12, 31))
/// // { start: BsDate(2080, 9, 16), end: BsDate(2081, 9, 16) }
/// ```
({BsDate start, BsDate end}) convertAdRangeToBs(AdDate start, AdDate end) {
  return (
    start: adToBs(start.year, start.month, start.day),
    end: adToBs(end.year, end.month, end.day),
  );
}

/// Convert just the bounds of an AD range into BS, formatted as strings.
///
/// ```dart
/// convertAdRangeToBsFormatted(
///   AdDate(2024, 1, 1), AdDate(2024, 12, 31),
///   pattern: 'DD MMMM YYYY',
/// ) // { start: "16 Poush 2080", end: "16 Poush 2081" }
/// ```
({String start, String end}) convertAdRangeToBsFormatted(
  AdDate start,
  AdDate end, {
  required String pattern,
  Object? locale,
}) {
  final bsA = adToBs(start.year, start.month, start.day);
  final bsB = adToBs(end.year, end.month, end.day);
  return (
    start: formatBs(bsA, pattern, locale: locale),
    end: formatBs(bsB, pattern, locale: locale),
  );
}

/// Enumerate every BS day for an AD range, inclusive. Returns raw [BsDate]s.
///
/// Throws [RangeError] if either endpoint is not a valid Gregorian date.
List<BsDate> eachBsDayInAdRange(AdDate start, AdDate end) {
  _validateAdDate(start);
  _validateAdDate(end);
  final aTs = DateTime.utc(
    start.year,
    start.month,
    start.day,
  ).millisecondsSinceEpoch;
  final bTs = DateTime.utc(end.year, end.month, end.day).millisecondsSinceEpoch;
  final sign = aTs <= bTs ? 1 : -1;
  final totalDays = ((bTs - aTs).abs() / 86400000).round();
  final out = <BsDate>[];
  for (var i = 0; i <= totalDays; i++) {
    final ts = aTs + sign * i * 86400000;
    final d = DateTime.fromMillisecondsSinceEpoch(ts, isUtc: true);
    out.add(adToBs(d.year, d.month, d.day));
  }
  return out;
}

/// Enumerate every BS day for an AD range, formatted as strings.
List<String> eachBsDayInAdRangeFormatted(
  AdDate start,
  AdDate end, {
  required String pattern,
  Object? locale,
}) => eachBsDayInAdRange(
  start,
  end,
).map((bs) => formatBs(bs, pattern, locale: locale)).toList();

/// Enumerate every BS month-start touched by an AD range, returning raw [BsDate]s.
///
/// Stops at the edge of the supported calendar range (BS 2099) instead of
/// throwing when the range reaches the last supported month.
List<BsDate> eachBsMonthInAdRange(AdDate start, AdDate end) {
  final bsA = adToBs(start.year, start.month, start.day);
  final bsB = adToBs(end.year, end.month, end.day);
  final sign = bsA.year * 12 + bsA.month <= bsB.year * 12 + bsB.month ? 1 : -1;
  var cur = NepaliDate.fromBs(bsA.year, bsA.month, 1);
  final last = NepaliDate.fromBs(bsB.year, bsB.month, 1);
  final out = <BsDate>[];
  while (sign == 1 ? !cur.isAfter(last) : !cur.isBefore(last)) {
    out.add(cur.toBs());
    // Stop before stepping past the last supported BS month.
    if (!monthStepIsSupported(cur, sign)) break;
    cur = cur.addMonths(sign);
  }
  return out;
}

// ─── BS range → AD ───

/// Convert just the bounds of a BS range into AD.
({AdDate start, AdDate end}) convertBsRangeToAd(BsDate start, BsDate end) {
  return (
    start: bsToAd(start.year, start.month, start.day),
    end: bsToAd(end.year, end.month, end.day),
  );
}

String _pad2(int n) => n < 10 ? '0$n' : '$n';

/// Format an AD date using BS token grammar (English month/weekday names).
///
/// Throws [RangeError] if [date] is not a real Gregorian calendar date.
String formatAd(AdDate date, String pattern) {
  _validateAdDate(date);
  final year = date.year;
  final month = date.month;
  final day = date.day;
  final idx = month - 1;
  final dow = DateTime.utc(year, month, day).weekday % 7; // 0=Sun…6=Sat

  final buf = StringBuffer();
  var i = 0;
  while (i < pattern.length) {
    if (pattern[i] == '[') {
      final close = pattern.indexOf(']', i + 1);
      if (close == -1) {
        buf.write(pattern.substring(i));
        break;
      }
      buf.write(pattern.substring(i + 1, close));
      i = close + 1;
      continue;
    }
    String? token;
    for (final t in _adTokens) {
      if (pattern.startsWith(t, i)) {
        token = t;
        break;
      }
    }
    if (token == null) {
      buf.write(pattern[i]);
      i++;
      continue;
    }
    switch (token) {
      case 'YYYY':
        buf.write(year);
      case 'YY':
        buf.write(_pad2(year % 100));
      case 'MMMM':
        buf.write(kAdMonthNames[idx]);
      case 'MMM':
        buf.write(kAdMonthNamesShort[idx]);
      case 'MM':
        buf.write(_pad2(month));
      case 'M':
        buf.write(month);
      case 'DD':
        buf.write(_pad2(day));
      case 'D':
        buf.write(day);
      case 'dddd':
        buf.write(kWeekdayNames[dow]);
      case 'ddd':
        buf.write(kWeekdayNamesShort[dow]);
      case 'dd':
        buf.write(kWeekdayNamesMin[dow]);
      default:
        buf.write(token);
    }
    i += token.length;
  }
  return buf.toString();
}

const List<String> _adTokens = [
  'YYYY',
  'YY',
  'MMMM',
  'MMM',
  'MM',
  'M',
  'DD',
  'D',
  'dddd',
  'ddd',
  'dd',
];

/// Enumerate every AD day for a BS range, returning raw [AdDate]s.
List<AdDate> eachAdDayInBsRange(BsDate start, BsDate end) {
  final a = NepaliDate.fromBs(start.year, start.month, start.day);
  final b = NepaliDate.fromBs(end.year, end.month, end.day);
  final sign = a.isAfter(b) ? -1 : 1;
  final total = a.diffDays(b).abs();
  final out = <AdDate>[];
  for (var i = 0; i <= total; i++) {
    out.add(a.addDays(i * sign).toAd());
  }
  return out;
}

/// Enumerate every AD day for a BS range, formatted as strings.
List<String> eachAdDayInBsRangeFormatted(
  BsDate start,
  BsDate end, {
  required String pattern,
}) =>
    eachAdDayInBsRange(start, end).map((ad) => formatAd(ad, pattern)).toList();
