/// Interval enumerators — date-fns-style.
///
/// Each function yields every BS unit (day, week, month, year) within
/// `[start, end]` inclusive.
///
/// The enumerators stop at the edges of the supported calendar range
/// (BS 1975 → 2099) instead of throwing: an interval that ends on the last
/// supported month, or starts inside the very first supported week, simply
/// yields the days/months/weeks that exist.
library;

import 'comparisons.dart';
import 'data.dart';
import 'internal.dart';
import 'nepali_date.dart';

/// Every BS calendar day in [interval], inclusive of both endpoints.
///
/// The span is measured in **elapsed whole days** (the same rule as date-fns
/// and the TypeScript sibling): the interval yields one entry per day the
/// start timestamp advances, so a sub-day gap yields a single entry and only
/// whole days are counted.
///
/// ```dart
/// eachDayOfInterval(NepaliInterval(
///   NepaliDate.fromBs(2081, 1, 1),
///   NepaliDate.fromBs(2081, 1, 7),
/// )).map((d) => d.toString()).toList()
/// // → ["2081-01-01", …, "2081-01-07"]
/// ```
List<NepaliDate> eachDayOfInterval(NepaliInterval interval) {
  final start = interval.start;
  final end = interval.end;
  final sign = start.isAfter(end) ? -1 : 1;
  final total = start.diffDays(end).abs();
  final out = <NepaliDate>[];
  for (var i = 0; i <= total; i++) {
    out.add(start.addDays(i * sign));
  }
  return out;
}

/// Every BS month within [interval], returning the **first day** of each month.
List<NepaliDate> eachMonthOfInterval(NepaliInterval interval) {
  final start = interval.start;
  final end = interval.end;
  final sign = start.isAfter(end) ? -1 : 1;
  final out = <NepaliDate>[];
  var cur = start.startOfMonth();
  final last = end.startOfMonth();
  while (sign == 1 ? !cur.isAfter(last) : !cur.isBefore(last)) {
    out.add(cur);
    // Stop before stepping past the last supported BS month.
    if (!monthStepIsSupported(cur, sign)) break;
    cur = cur.addMonths(sign);
  }
  return out;
}

/// Every BS year within [interval], returning Baishakh 1 of each.
List<NepaliDate> eachYearOfInterval(NepaliInterval interval) {
  final start = interval.start;
  final end = interval.end;
  final sign = start.isAfter(end) ? -1 : 1;
  final out = <NepaliDate>[];
  final count = (end.getYear() - start.getYear()).abs() + 1;
  var cur = start.startOfYear();
  for (var i = 0; i < count; i++) {
    out.add(cur);
    if (i < count - 1) cur = cur.addYears(sign);
  }
  return out;
}

/// The week-start (weekday == [weekStartsOn]) of the week containing [date].
///
/// Returns `null` when that week begins before the supported calendar range
/// (only possible in the first week of BS 1975), because no representable
/// week-start exists for it.
NepaliDate? _weekStartWithinRange(NepaliDate date, int weekStartsOn) {
  final diff = (date.getDay() - weekStartsOn + 7) % 7;
  if (date.getYear() == kFirstBsYear && diff > date.getDayOfYear() - 1) {
    return null;
  }
  return date.subDays(diff);
}

/// Every week-start within [interval].
///
/// [weekStartsOn] defaults to 0 (Sunday).
List<NepaliDate> eachWeekOfInterval(
  NepaliInterval interval, {
  int weekStartsOn = 0,
}) {
  final start = interval.start;
  final end = interval.end;
  final sign = start.isAfter(end) ? -1 : 1;
  final out = <NepaliDate>[];
  final last = _weekStartWithinRange(end, weekStartsOn);
  if (last == null) return out;
  final first = _weekStartWithinRange(start, weekStartsOn);
  // The week containing `start` may begin before the supported calendar — in
  // that case the first week-start inside the range is used instead.
  var cur =
      first ?? start.addDays(7 - ((start.getDay() - weekStartsOn + 7) % 7));
  while (sign == 1 ? !cur.isAfter(last) : !cur.isBefore(last)) {
    out.add(cur);
    // Stop before stepping past the last supported BS week.
    if (!weekStepIsSupported(cur, sign)) break;
    cur = cur.addDays(7 * sign);
  }
  return out;
}

/// Every Nth weekday within [interval] (e.g. all Saturdays when [weekday]=6).
///
/// [weekday] 0=Sun … 6=Sat. Defaults to 6 (Saturday).
List<NepaliDate> eachWeekendOfInterval(
  NepaliInterval interval, {
  int weekday = 6,
}) => eachDayOfInterval(interval).where((d) => d.getDay() == weekday).toList();
