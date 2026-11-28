/// Token-based formatting for BS dates and times.
///
/// Supported tokens (case-sensitive):
///
///   YYYY   — 4-digit BS year                  e.g. 2081
///   YY     — 2-digit BS year                  e.g. 81
///   MMMM   — Full month name (locale)         e.g. Baishakh / बैशाख
///   MMM    — Short month name (locale)        e.g. Bai / बैशाख
///   MM     — 2-digit month                    e.g. 01
///   M      — Month, no padding                e.g. 1
///   DD     — 2-digit day of month             e.g. 05
///   D      — Day of month, no padding         e.g. 5
///   dddd   — Full weekday (locale)            e.g. Saturday / शनिबार
///   ddd    — Short weekday (locale)           e.g. Sat / शनि
///   dd     — Min weekday (locale)             e.g. Sa / शनि
///   HH     — 2-digit 24h hour                 e.g. 09
///   H      — 24h hour, no padding             e.g. 9
///   hh     — 2-digit 12h hour                 e.g. 09
///   h      — 12h hour, no padding             e.g. 9
///   mm     — 2-digit minutes                  e.g. 03
///   m      — Minutes, no padding              e.g. 3
///   ss     — 2-digit seconds                  e.g. 07
///   s      — Seconds, no padding              e.g. 7
///   A      — AM/PM
///   a      — am/pm
///
/// Use square brackets to escape literal text: `"[year] YYYY"` → `"year 2081"`.
library;

import 'convert.dart';
import 'locale.dart';
import 'types.dart';

String _pad2(int n) => n < 10 ? '0$n' : '$n';

/// Format a BS date (with optional time) as a string.
///
/// ```dart
/// formatBs(BsDate(2081, 1, 1), 'YYYY-MM-DD')        // "2081-01-01"
/// formatBs(BsDate(2081, 1, 1), 'DD MMMM YYYY', locale: 'ne') // "०१ बैशाख २०८१"
/// ```
String formatBs(
  BsDate date,
  String pattern, {
  Object? locale,
  int hour = 0,
  int minute = 0,
  int second = 0,
}) {
  final loc = resolveLocaleArg(locale);
  final d = loc.digits;
  final wd = bsWeekday(date.year, date.month, date.day);
  final monthIdx = date.month - 1;

  // If date is BsDateTime, extract time fields
  final h = date is BsDateTime ? date.hour : hour;
  final mi = date is BsDateTime ? date.minute : minute;
  final s = date is BsDateTime ? date.second : second;

  final buf = StringBuffer();
  var i = 0;
  while (i < pattern.length) {
    // Escaped literal: [text]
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

    // Try longest tokens first
    String? token;
    for (final t in _tokens) {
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
        buf.write(d(date.year));
      case 'YY':
        buf.write(d(_pad2(date.year % 100)));
      case 'MMMM':
        buf.write(loc.months[monthIdx]);
      case 'MMM':
        buf.write(loc.monthsShort[monthIdx]);
      case 'MM':
        buf.write(d(_pad2(date.month)));
      case 'M':
        buf.write(d(date.month));
      case 'DD':
        buf.write(d(_pad2(date.day)));
      case 'D':
        buf.write(d(date.day));
      case 'dddd':
        buf.write(loc.weekdays[wd]);
      case 'ddd':
        buf.write(loc.weekdaysShort[wd]);
      case 'dd':
        buf.write(loc.weekdaysMin[wd]);
      case 'HH':
        buf.write(d(_pad2(h)));
      case 'H':
        buf.write(d(h));
      case 'hh':
        final h12 = h % 12 == 0 ? 12 : h % 12;
        buf.write(d(_pad2(h12)));
      case 'h':
        final h12 = h % 12 == 0 ? 12 : h % 12;
        buf.write(d(h12));
      case 'mm':
        buf.write(d(_pad2(mi)));
      case 'm':
        buf.write(d(mi));
      case 'ss':
        buf.write(d(_pad2(s)));
      case 's':
        buf.write(d(s));
      case 'A':
        buf.write(h < 12 ? 'AM' : 'PM');
      case 'a':
        buf.write(h < 12 ? 'am' : 'pm');
      default:
        buf.write(token);
    }
    i += token.length;
  }
  return buf.toString();
}

/// Ordered longest-first token list (order matters for prefix matching).
const List<String> _tokens = [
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
  'HH',
  'H',
  'hh',
  'h',
  'mm',
  'ss',
  'm',
  's',
  'A',
  'a',
];
