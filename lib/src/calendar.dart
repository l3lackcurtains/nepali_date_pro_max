/// Calendar grid builders — the data shape every Nepali calendar UI needs.
///
/// [getCalendarMonth] returns a 7-column grid with rows of weeks, where each
/// cell shows the BS day, the corresponding AD day, and visual flags for
/// "today", "weekend", "from another month", etc.
library;

import 'constants.dart';
import 'data.dart';
import 'internal.dart';
import 'locale.dart';
import 'nepali_date.dart';
import 'types.dart';

/// One cell in the calendar grid. Pre-computed flags let UI code stay simple.
class CalendarDayCell {
  /// BS calendar fields.
  final BsDate bs;

  /// AD (Gregorian) calendar fields.
  final AdDate ad;

  /// 0=Sunday … 6=Saturday.
  final int weekday;

  /// English weekday name.
  final String weekdayName;

  /// Nepali weekday name (Devanagari).
  final String weekdayNameNepali;

  /// BS day-of-month (integer).
  final int bsDay;

  /// BS day-of-month in Devanagari (e.g. `"१"`, `"१५"`).
  final String bsDayNepali;

  /// BS day-of-month in the active locale's numeral system.
  final String bsDayLocalized;

  /// AD day-of-month.
  final int adDay;

  /// Full English Gregorian month name.
  final String adMonthName;

  /// Short English Gregorian month name.
  final String adMonthNameShort;

  /// `false` for adjacent-month padding cells.
  final bool isCurrentMonth;

  /// `true` if this day equals today's BS date.
  final bool isToday;

  /// `true` if Saturday (Nepal's weekly holiday).
  final bool isSaturday;

  /// `true` if Sunday.
  final bool isSunday;

  /// `true` if the day is in the configured weekend set.
  final bool isWeekend;

  /// [NepaliDate] instance for arithmetic from the cell.
  final NepaliDate date;

  /// Creates a [CalendarDayCell].
  const CalendarDayCell({
    required this.bs,
    required this.ad,
    required this.weekday,
    required this.weekdayName,
    required this.weekdayNameNepali,
    required this.bsDay,
    required this.bsDayNepali,
    required this.bsDayLocalized,
    required this.adDay,
    required this.adMonthName,
    required this.adMonthNameShort,
    required this.isCurrentMonth,
    required this.isToday,
    required this.isSaturday,
    required this.isSunday,
    required this.isWeekend,
    required this.date,
  });
}

/// One row of seven [CalendarDayCell]s.
class CalendarWeek {
  /// 1-based week index within the BS month.
  final int weekNumber;

  /// Always exactly 7 cells.
  final List<CalendarDayCell> days;

  /// Creates a [CalendarWeek].
  const CalendarWeek({required this.weekNumber, required this.days});
}

/// A full BS month, pre-shaped as a grid for direct UI rendering.
class CalendarMonth {
  /// BS year (e.g. 2081).
  final int year;

  /// BS year in Devanagari (e.g. `"२०८१"`).
  final String yearNepali;

  /// BS year in the active locale's numeral system.
  final String yearLocalized;

  /// BS month, 1..12.
  final int month;

  /// BS month name in the active locale.
  final String monthName;

  /// BS month name in Devanagari.
  final String monthNameNepali;

  /// Total number of BS days in this month.
  final int daysInMonth;

  /// First day of the month.
  final NepaliDate firstDay;

  /// Last day of the month.
  final NepaliDate lastDay;

  /// 7 weekday headers in configured week-start order.
  final List<String> weekdayHeaders;

  /// Short weekday headers.
  final List<String> weekdayHeadersShort;

  /// Min weekday headers.
  final List<String> weekdayHeadersMin;

  /// Rows of 7 cells each.
  final List<CalendarWeek> weeks;

  /// Creates a [CalendarMonth].
  const CalendarMonth({
    required this.year,
    required this.yearNepali,
    required this.yearLocalized,
    required this.month,
    required this.monthName,
    required this.monthNameNepali,
    required this.daysInMonth,
    required this.firstDay,
    required this.lastDay,
    required this.weekdayHeaders,
    required this.weekdayHeadersShort,
    required this.weekdayHeadersMin,
    required this.weeks,
  });
}

/// Sentinel cell used when `padding: false` leaves a slot empty, and for
/// padding days that fall outside the supported BS range (e.g. the leading
/// pad of the very first supported month).
///
/// Detect via `bs.year == 0`.
final CalendarDayCell kEmptyCell = CalendarDayCell(
  bs: const BsDate(0, 0, 0),
  ad: const AdDate(0, 0, 0),
  weekday: -1,
  weekdayName: '',
  weekdayNameNepali: '',
  bsDay: 0,
  bsDayNepali: '',
  bsDayLocalized: '',
  adDay: 0,
  adMonthName: '',
  adMonthNameShort: '',
  isCurrentMonth: false,
  isToday: false,
  isSaturday: false,
  isSunday: false,
  isWeekend: false,
  date: NepaliDate(1975, 1, 1),
);

CalendarDayCell _buildCell(
  NepaliDate date,
  bool isCurrentMonth,
  NepaliDate today,
  List<int> weekendDays,
  NepaliLocale loc,
) {
  final bs = date.toBs();
  final ad = date.toAd();
  final weekday = date.getDay();
  return CalendarDayCell(
    bs: bs,
    ad: ad,
    weekday: weekday,
    weekdayName: kWeekdayNames[weekday],
    weekdayNameNepali: kWeekdayNamesNp[weekday],
    bsDay: bs.day,
    bsDayNepali: toDevanagariDigits(bs.day),
    bsDayLocalized: loc.digits(bs.day),
    adDay: ad.day,
    adMonthName: kAdMonthNames[ad.month - 1],
    adMonthNameShort: kAdMonthNamesShort[ad.month - 1],
    isCurrentMonth: isCurrentMonth,
    isToday: date.isSameDay(today),
    isSaturday: weekday == 6,
    isSunday: weekday == 0,
    isWeekend: weekendDays.contains(weekday),
    date: date,
  );
}

/// Builds a padding cell for [anchor] shifted by [offsetDays] days.
///
/// Returns `null` when the shifted date falls outside the supported BS
/// range — the caller then substitutes [kEmptyCell] so that the grid keeps
/// its rectangular shape even at the very edges of the calendar table.
CalendarDayCell? _paddingCell(
  NepaliDate anchor,
  int offsetDays,
  NepaliDate today,
  List<int> weekendDays,
  NepaliLocale loc,
) {
  // Absolute bounds of the supported calendar, so that padding cells which
  // would fall outside it (first/last supported month) become empty slots
  // instead of throwing.
  final ad = anchor.toAd();
  final ts =
      DateTime.utc(ad.year, ad.month, ad.day).millisecondsSinceEpoch +
      offsetDays * kMsPerDay;
  if (!isWithinSupportedRange(ts)) return null;
  return _buildCell(anchor.addDays(offsetDays), false, today, weekendDays, loc);
}

/// Build a calendar grid for a single BS month.
///
/// ```dart
/// final cal = getCalendarMonth(2081, 1);
/// cal.weeks.length;           // 6
/// cal.weeks[0].days.length;   // 7 (always)
/// ```
CalendarMonth getCalendarMonth(
  int year,
  int month, {
  int weekStartsOn = 0,
  bool padding = true,
  NepaliDate? today,
  List<int> weekendDays = const [6],
  Object? locale,
}) {
  if (weekStartsOn < 0 || weekStartsOn > 6) {
    throw RangeError('weekStartsOn must be 0..6');
  }
  final loc = resolveLocaleArg(locale);
  final effectiveToday = today ?? NepaliDate.now();
  final dim = daysInBsMonth(year, month);
  final firstDay = NepaliDate.fromBs(year, month, 1);
  final lastDay = NepaliDate.fromBs(year, month, dim);

  // Leading padding
  final leadingPad = ((firstDay.getDay() - weekStartsOn) % 7 + 7) % 7;

  final cells = <CalendarDayCell>[];

  if (padding) {
    for (var i = leadingPad; i > 0; i--) {
      final cell = _paddingCell(firstDay, -i, effectiveToday, weekendDays, loc);
      cells.add(cell ?? kEmptyCell);
    }
  } else {
    for (var i = 0; i < leadingPad; i++) {
      cells.add(kEmptyCell);
    }
  }

  // Current month days
  for (var d = 1; d <= dim; d++) {
    final date = NepaliDate.fromBs(year, month, d);
    cells.add(_buildCell(date, true, effectiveToday, weekendDays, loc));
  }

  // Trailing padding
  final remainder = cells.length % 7;
  if (remainder != 0) {
    final need = 7 - remainder;
    for (var i = 1; i <= need; i++) {
      if (padding) {
        final cell = _paddingCell(lastDay, i, effectiveToday, weekendDays, loc);
        cells.add(cell ?? kEmptyCell);
      } else {
        cells.add(kEmptyCell);
      }
    }
  }

  // Group into weeks of 7
  final weeks = <CalendarWeek>[];
  for (var i = 0; i < cells.length; i += 7) {
    weeks.add(
      CalendarWeek(weekNumber: i ~/ 7 + 1, days: cells.sublist(i, i + 7)),
    );
  }

  List<String> orderedHeader(List<String> full) {
    return List.generate(7, (i) => full[(weekStartsOn + i) % 7]);
  }

  return CalendarMonth(
    year: year,
    yearNepali: toDevanagariDigits(year),
    yearLocalized: loc.digits(year),
    month: month,
    monthName: loc.months[month - 1],
    monthNameNepali: kBsMonthNamesNp[month - 1],
    daysInMonth: dim,
    firstDay: firstDay,
    lastDay: lastDay,
    weekdayHeaders: orderedHeader(loc.weekdays),
    weekdayHeadersShort: orderedHeader(loc.weekdaysShort),
    weekdayHeadersMin: orderedHeader(loc.weekdaysMin),
    weeks: weeks,
  );
}

/// Build calendar data for an entire BS year (12 months).
///
/// ```dart
/// final months = getCalendarYear(2081);
/// months[0].monthNameNepali; // "बैशाख"
/// ```
List<CalendarMonth> getCalendarYear(
  int year, {
  int weekStartsOn = 0,
  bool padding = true,
  NepaliDate? today,
  List<int> weekendDays = const [6],
  Object? locale,
}) {
  return List.generate(
    12,
    (i) => getCalendarMonth(
      year,
      i + 1,
      weekStartsOn: weekStartsOn,
      padding: padding,
      today: today,
      weekendDays: weekendDays,
      locale: locale,
    ),
  );
}

/// Build the cell metadata for a single day. Useful for "day detail" views.
CalendarDayCell getCalendarDay(
  NepaliDate date, {
  NepaliDate? today,
  List<int> weekendDays = const [6],
  Object? locale,
}) {
  final loc = resolveLocaleArg(locale);
  return _buildCell(date, true, today ?? NepaliDate.now(), weekendDays, loc);
}

/// Flatten a month grid back to a plain [List<CalendarDayCell>].
List<CalendarDayCell> flattenCalendarMonth(CalendarMonth month) =>
    month.weeks.expand((w) => w.days).toList();
