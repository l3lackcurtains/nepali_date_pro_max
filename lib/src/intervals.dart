/// Interval enumerators — date-fns-style.
///
/// Each function yields every BS unit (day, week, month, year) within
/// `[start, end]` inclusive.

import 'comparisons.dart';
import 'nepali_date.dart';

/// Every BS calendar day in [interval], inclusive of both endpoints.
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
  var cur = NepaliDate.fromBs(start.getYear(), start.getMonth(), 1);
  final last = NepaliDate.fromBs(end.getYear(), end.getMonth(), 1);
  while (sign == 1 ? !cur.isAfter(last) : !cur.isBefore(last)) {
    out.add(cur);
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
  var y = start.getYear();
  while (sign == 1 ? y <= end.getYear() : y >= end.getYear()) {
    out.add(NepaliDate.fromBs(y, 1, 1));
    y += sign;
  }
  return out;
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
  var cur = startOfWeek(start, weekStartsOn: weekStartsOn);
  final last = startOfWeek(end, weekStartsOn: weekStartsOn);
  while (sign == 1 ? !cur.isAfter(last) : !cur.isBefore(last)) {
    out.add(cur);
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
}) =>
    eachDayOfInterval(interval)
        .where((d) => d.getDay() == weekday)
        .toList();
