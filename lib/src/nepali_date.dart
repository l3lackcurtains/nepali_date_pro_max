/// `NepaliDate` — an immutable Bikram Sambat date+time value.
///
/// Internally stores BS calendar fields (year/month/day) plus optional
/// time-of-day (Asia/Kathmandu wall clock). All mutation-style methods
/// (`addDays`, `addMonths`, …) return a NEW instance, never modify the
/// original.
///
/// ```dart
/// NepaliDate.now();                               // current Nepal date+time
/// NepaliDate.fromBs(2081, 1, 1);                 // Baishakh 1, 2081
/// NepaliDate.fromAd(2024, 4, 13);                // AD → BS
/// NepaliDate.parse('2081-01-15');                // string → BS
/// NepaliDate.fromDateTime(DateTime.now());        // DateTime → BS
/// ```
library;

import 'convert.dart';
import 'data.dart';
import 'format.dart';
import 'locale.dart' as locale_api;
import 'parse.dart';
import 'types.dart';

const int _msPerDay = 86400000;

/// Truncates [value] toward zero, normalising `-0` to `0` so that strict
/// equality checks behave as users expect.
///
/// Dart integers have no negative zero, so the normalisation is a no-op here —
/// the helper exists to mirror the TypeScript sibling's `wholeUnits()`.
int _wholeUnits(num value) => value.truncate();

/// Validates that [weekStartsOn] is an integer in 0..6.
///
/// [context] is used to build the error message, e.g. `"startOfWeek"`.
void _validateWeekStartsOn(String context, int weekStartsOn) {
  if (weekStartsOn < 0 || weekStartsOn > 6) {
    throw RangeError('$context: weekStartsOn must be integer 0..6');
  }
}

/// An immutable Bikram Sambat date+time value.
class NepaliDate {
  // ─── private fields ───

  final int _year;
  final int _month;
  final int _day;
  final int _hour;
  final int _minute;
  final int _second;
  final int _millisecond;

  /// Locale name pinned to this instance, or null to defer to the global.
  final String? _locale;

  // ─── Constructor ───

  /// Creates a [NepaliDate] from BS calendar fields. Prefer the static
  /// factories ([fromBs], [fromAd], [now]) for clarity.
  NepaliDate(
    int year,
    int month,
    int day, {
    int hour = 0,
    int minute = 0,
    int second = 0,
    int millisecond = 0,
    String? locale,
  }) : _year = year,
       _month = month,
       _day = day,
       _hour = hour,
       _minute = minute,
       _second = second,
       _millisecond = millisecond,
       _locale = locale {
    // Validation
    final dim = daysInBsMonth(year, month);
    if (day < 1 || day > dim) {
      throw RangeError(
        'NepaliDate: BS day $day is invalid for $year-$month (1..$dim)',
      );
    }
    if (hour < 0 || hour > 23) {
      throw RangeError('NepaliDate: hour $hour must be 0..23');
    }
    if (minute < 0 || minute > 59) {
      throw RangeError('NepaliDate: minute $minute must be 0..59');
    }
    if (second < 0 || second > 59) {
      throw RangeError('NepaliDate: second $second must be 0..59');
    }
    if (millisecond < 0 || millisecond > 999) {
      throw RangeError('NepaliDate: millisecond $millisecond must be 0..999');
    }
    if (locale != null) {
      locale_api.getLocale(locale); // validate eagerly
    }
  }

  // ─── Global locale static methods ───

  /// Returns the current global default locale name (e.g. `"en"`).
  ///
  /// - `NepaliDate.getGlobalLocaleName()` → current global name.
  /// - `NepaliDate.setGlobalLocale("ne")` → set the default to `"ne"`.
  static String getGlobalLocaleName() => locale_api.getGlobalLocale();

  /// Sets the global locale. Affects all instances without a pinned locale.
  ///
  /// Throws [RangeError] if [name] is not a registered locale.
  static void setGlobalLocale(String name) => locale_api.setGlobalLocale(name);

  // ─── Factories ───

  /// Current moment in Nepal Time (Asia/Kathmandu, UTC+05:45).
  static NepaliDate now() => fromDateTime(DateTime.now());

  /// Create a [NepaliDate] from BS year/month/day (and optional time fields).
  static NepaliDate fromBs(
    int year,
    int month,
    int day, {
    int hour = 0,
    int minute = 0,
    int second = 0,
    int millisecond = 0,
  }) {
    return NepaliDate(
      year,
      month,
      day,
      hour: hour,
      minute: minute,
      second: second,
      millisecond: millisecond,
    );
  }

  /// Create a [NepaliDate] from AD year/month/day (and optional time fields).
  static NepaliDate fromAd(
    int year,
    int month,
    int day, {
    int hour = 0,
    int minute = 0,
    int second = 0,
    int millisecond = 0,
  }) {
    final bs = adToBs(year, month, day);
    return NepaliDate(
      bs.year,
      bs.month,
      bs.day,
      hour: hour,
      minute: minute,
      second: second,
      millisecond: millisecond,
    );
  }

  /// Convert a [DateTime] to a [NepaliDate].
  ///
  /// The instant is shifted into Asia/Kathmandu (UTC+05:45) before reading
  /// calendar fields and time-of-day.
  static NepaliDate fromDateTime(DateTime date) {
    final shifted = DateTime.fromMillisecondsSinceEpoch(
      date.millisecondsSinceEpoch + kNptOffsetMs,
      isUtc: true,
    );
    final bs = adToBs(shifted.year, shifted.month, shifted.day);
    return NepaliDate(
      bs.year,
      bs.month,
      bs.day,
      hour: shifted.hour,
      minute: shifted.minute,
      second: shifted.second,
      millisecond: shifted.millisecond,
    );
  }

  /// Parse a BS date string (YYYY-MM-DD with `-`, `/`, or `.`; ASCII or
  /// Devanagari digits).
  static NepaliDate parse(String input) {
    final bs = parseBs(input);
    return NepaliDate(bs.year, bs.month, bs.day);
  }

  // ─── Locale methods ───

  /// Returns this instance's locale name, or the global locale if none is set.
  String getLocaleName() => _locale ?? locale_api.getGlobalLocale();

  /// Returns a NEW [NepaliDate] whose `format()`, `getMonthName()`, and
  /// `getDayName()` use the given locale.
  ///
  /// ```dart
  /// d.withLocale('ne').format('DD MMMM YYYY') // "१५ बैशाख २०८१"
  /// ```
  NepaliDate withLocale(String name) {
    return NepaliDate(
      _year,
      _month,
      _day,
      hour: _hour,
      minute: _minute,
      second: _second,
      millisecond: _millisecond,
      locale: name,
    );
  }

  // ─── Accessors ───

  /// BS year.
  int getYear() => _year;

  /// BS month, **1-indexed** (1=Baishakh, 12=Chaitra).
  int getMonth() => _month;

  /// BS day of month, 1-indexed.
  int getDate() => _day;

  /// Day of week, 0=Sunday … 6=Saturday.
  int getDay() => bsWeekday(_year, _month, _day);

  /// Day of year in BS, 1..(365|366).
  int getDayOfYear() => bsDayOfYear(_year, _month, _day);

  /// Hour of day (0–23).
  int getHours() => _hour;

  /// Minute of hour (0–59).
  int getMinutes() => _minute;

  /// Second of minute (0–59).
  int getSeconds() => _second;

  /// Millisecond of second (0–999).
  int getMilliseconds() => _millisecond;

  /// Month name in this instance's locale.
  String getMonthName() =>
      locale_api.getLocale(getLocaleName()).months[_month - 1];

  /// Weekday name in this instance's locale.
  String getDayName() =>
      locale_api.getLocale(getLocaleName()).weekdays[getDay()];

  /// Total days in this BS month.
  int daysInMonth() => daysInBsMonth(_year, _month);

  /// Total days in this BS year (365 or 366).
  int daysInYear() => daysInBsYear(_year);

  // ─── Conversions ───

  /// As a plain [BsDate] (no time).
  BsDate toBs() => BsDate(_year, _month, _day);

  /// As a plain [AdDate] (Gregorian).
  AdDate toAd() => bsToAd(_year, _month, _day);

  /// As a UTC [DateTime] representing the actual instant when Nepal Time reads
  /// this date+time value.
  DateTime toDateTimeUtc() {
    final ad = toAd();
    final utcMs = DateTime.utc(
      ad.year,
      ad.month,
      ad.day,
      _hour,
      _minute,
      _second,
      _millisecond,
    ).millisecondsSinceEpoch;
    return DateTime.fromMillisecondsSinceEpoch(
      utcMs - kNptOffsetMs,
      isUtc: true,
    );
  }

  /// As a local [DateTime] whose calendar fields match the AD-equivalent
  /// BS date.
  DateTime toDateTime() {
    final ad = toAd();
    return DateTime(
      ad.year,
      ad.month,
      ad.day,
      _hour,
      _minute,
      _second,
      _millisecond,
    );
  }

  /// Default ISO-style BS string, e.g. `"2081-01-15"`. ASCII digits regardless of locale.
  @override
  String toString() => formatBs(toBs(), 'YYYY-MM-DD', locale: 'en');

  /// Format using a token pattern.
  ///
  /// Renders in this instance's locale by default. Override with [locale].
  ///
  /// ```dart
  /// d.format('DD MMMM, YYYY (dddd)')
  /// d.format('DD MMMM YYYY', locale: 'ne')
  /// ```
  String format(String pattern, {Object? locale}) {
    final effectiveLocale = locale ?? getLocaleName();
    return formatBs(
      BsDateTime(
        _year,
        _month,
        _day,
        hour: _hour,
        minute: _minute,
        second: _second,
        millisecond: _millisecond,
      ),
      pattern,
      locale: effectiveLocale,
    );
  }

  /// Comprehensive details object.
  NepaliDateDetails getDetails() {
    return NepaliDateDetails(
      bs: toBs(),
      ad: toAd(),
      weekday: getDay(),
      weekdayName: getDayName(),
      monthName: getMonthName(),
      dayOfYear: getDayOfYear(),
      daysInYear: daysInYear(),
      daysInMonth: daysInMonth(),
      locale: getLocaleName(),
    );
  }

  // ─── Arithmetic (returns NEW instance) ───

  /// Returns a new instance with [n] days added (negative subtracts).
  NepaliDate addDays(int n) {
    final ad = toAd();
    final ts =
        DateTime.utc(ad.year, ad.month, ad.day).millisecondsSinceEpoch +
        n * _msPerDay;
    final d = DateTime.fromMillisecondsSinceEpoch(ts, isUtc: true);
    final bs = adToBs(d.year, d.month, d.day);
    return NepaliDate(
      bs.year,
      bs.month,
      bs.day,
      hour: _hour,
      minute: _minute,
      second: _second,
      millisecond: _millisecond,
      locale: _locale,
    );
  }

  /// Returns a new instance [n] BS-months later. Day-of-month is **clamped**
  /// if the target month is shorter.
  NepaliDate addMonths(int n) {
    final totalMonths = (_year - kFirstBsYear) * 12 + (_month - 1) + n;
    final newYear = kFirstBsYear + (totalMonths / 12).floor();
    final newMonth = ((totalMonths % 12) + 12) % 12 + 1;
    if (newYear < kFirstBsYear || newYear > kLastBsYear) {
      throw RangeError(
        'addMonths: result BS year $newYear is outside supported range',
      );
    }
    final dim = daysInBsMonth(newYear, newMonth);
    final newDay = _day < dim ? _day : dim;
    return NepaliDate(
      newYear,
      newMonth,
      newDay,
      hour: _hour,
      minute: _minute,
      second: _second,
      millisecond: _millisecond,
      locale: _locale,
    );
  }

  /// Returns a new instance [n] BS-years later. Clamps day if needed.
  NepaliDate addYears(int n) => addMonths(n * 12);

  /// Returns a new instance with [n] hours added.
  NepaliDate addHours(int n) => addMilliseconds(n * 3600000);

  /// Returns a new instance with [n] minutes added.
  NepaliDate addMinutes(int n) => addMilliseconds(n * 60000);

  /// Returns a new instance with [n] seconds added.
  NepaliDate addSeconds(int n) => addMilliseconds(n * 1000);

  /// Returns a new instance with [n] milliseconds added.
  NepaliDate addMilliseconds(int n) {
    final base = toDateTimeUtc();
    final next = DateTime.fromMillisecondsSinceEpoch(
      base.millisecondsSinceEpoch + n,
      isUtc: true,
    );
    final result = NepaliDate.fromDateTime(next);
    return _locale == null ? result : result.withLocale(_locale);
  }

  /// Returns a new instance with [n] days subtracted.
  NepaliDate subDays(int n) => addDays(-n);

  /// Returns a new instance with [n] BS-months subtracted.
  NepaliDate subMonths(int n) => addMonths(-n);

  /// Returns a new instance with [n] BS-years subtracted.
  NepaliDate subYears(int n) => addYears(-n);

  /// Returns a new instance with [n] hours subtracted.
  NepaliDate subHours(int n) => addHours(-n);

  /// Returns a new instance with [n] minutes subtracted.
  NepaliDate subMinutes(int n) => addMinutes(-n);

  /// Returns a new instance with [n] seconds subtracted.
  NepaliDate subSeconds(int n) => addSeconds(-n);

  /// Returns a new instance with [n] milliseconds subtracted.
  NepaliDate subMilliseconds(int n) => addMilliseconds(-n);

  // ─── Bounds (immutable) ───

  /// Returns a new instance at the first day of this BS month.
  NepaliDate startOfMonth() => NepaliDate(_year, _month, 1, locale: _locale);

  /// Returns a new instance at the last day of this BS month.
  NepaliDate endOfMonth() =>
      NepaliDate(_year, _month, daysInBsMonth(_year, _month), locale: _locale);

  /// Returns a new instance at Baishakh 1 of this BS year.
  NepaliDate startOfYear() => NepaliDate(_year, 1, 1, locale: _locale);

  /// Returns a new instance at the last day of Chaitra of this BS year.
  NepaliDate endOfYear() {
    final row = kBsYearData[_year]!;
    return NepaliDate(_year, 12, row[11], locale: _locale);
  }

  /// Returns a new instance at 00:00:00.000 on the same calendar day.
  NepaliDate startOfDay() => NepaliDate(_year, _month, _day, locale: _locale);

  /// Returns a new instance at 23:59:59.999 on the same calendar day.
  NepaliDate endOfDay() => NepaliDate(
    _year,
    _month,
    _day,
    hour: 23,
    minute: 59,
    second: 59,
    millisecond: 999,
    locale: _locale,
  );

  /// Returns a new instance at the start of the week.
  ///
  /// [weekStartsOn] defaults to 0 (Sunday — Nepal standard). Time-of-day is
  /// preserved.
  ///
  /// Throws [RangeError] if [weekStartsOn] is not an integer in 0..6.
  NepaliDate startOfWeek({int weekStartsOn = 0}) {
    _validateWeekStartsOn('startOfWeek', weekStartsOn);
    final diff = (getDay() - weekStartsOn + 7) % 7;
    return addDays(-diff);
  }

  /// Returns a new instance at the end of the week (6 days after week-start).
  NepaliDate endOfWeek({int weekStartsOn = 0}) =>
      startOfWeek(weekStartsOn: weekStartsOn).addDays(6);

  // ─── Setters (immutable) ───

  /// Returns a new instance with the BS year set. Clamps day-of-month.
  NepaliDate setYear(int year) {
    if (year < kFirstBsYear || year > kLastBsYear) {
      throw RangeError(
        'setYear: $year is outside supported range [$kFirstBsYear, $kLastBsYear]',
      );
    }
    final dim = daysInBsMonth(year, _month);
    return NepaliDate(
      year,
      _month,
      _day < dim ? _day : dim,
      hour: _hour,
      minute: _minute,
      second: _second,
      millisecond: _millisecond,
      locale: _locale,
    );
  }

  /// Returns a new instance with the BS month set (1..12). Clamps day-of-month.
  NepaliDate setMonth(int month) {
    if (month < 1 || month > 12) {
      throw RangeError('setMonth: $month must be 1..12');
    }
    final dim = daysInBsMonth(_year, month);
    return NepaliDate(
      _year,
      month,
      _day < dim ? _day : dim,
      hour: _hour,
      minute: _minute,
      second: _second,
      millisecond: _millisecond,
      locale: _locale,
    );
  }

  /// Returns a new instance with the day-of-month set. Throws if out of range.
  NepaliDate setDate(int day) {
    return NepaliDate(
      _year,
      _month,
      day,
      hour: _hour,
      minute: _minute,
      second: _second,
      millisecond: _millisecond,
      locale: _locale,
    );
  }

  /// Returns a new instance moved to the given weekday within the same week.
  ///
  /// [weekday]: 0=Sunday … 6=Saturday.
  ///
  /// Throws [RangeError] if [weekday] is not an integer in 0..6, or if
  /// [weekStartsOn] is not an integer in 0..6.
  NepaliDate setDay(int weekday, {int weekStartsOn = 0}) {
    if (weekday < 0 || weekday > 6) {
      throw RangeError('setDay: weekday must be 0..6');
    }
    _validateWeekStartsOn('setDay', weekStartsOn);
    final curIdx = ((getDay() - weekStartsOn) % 7 + 7) % 7;
    final targetIdx = ((weekday - weekStartsOn) % 7 + 7) % 7;
    return addDays(targetIdx - curIdx);
  }

  /// Returns a new instance with the day-of-year set (1..(365|366)).
  NepaliDate setDayOfYear(int dayOfYear) {
    final total = daysInBsYear(_year);
    if (dayOfYear < 1 || dayOfYear > total) {
      throw RangeError(
        'setDayOfYear: $dayOfYear invalid for $_year (1..$total)',
      );
    }
    return startOfYear().addDays(dayOfYear - 1);
  }

  /// Returns a new instance with the hour-of-day set (0..23).
  NepaliDate setHours(int hours) {
    if (hours < 0 || hours > 23) {
      throw RangeError('setHours: $hours must be 0..23');
    }
    return NepaliDate(
      _year,
      _month,
      _day,
      hour: hours,
      minute: _minute,
      second: _second,
      millisecond: _millisecond,
      locale: _locale,
    );
  }

  /// Returns a new instance with the minute-of-hour set (0..59).
  NepaliDate setMinutes(int minutes) {
    if (minutes < 0 || minutes > 59) {
      throw RangeError('setMinutes: $minutes must be 0..59');
    }
    return NepaliDate(
      _year,
      _month,
      _day,
      hour: _hour,
      minute: minutes,
      second: _second,
      millisecond: _millisecond,
      locale: _locale,
    );
  }

  /// Returns a new instance with the second-of-minute set (0..59).
  NepaliDate setSeconds(int seconds) {
    if (seconds < 0 || seconds > 59) {
      throw RangeError('setSeconds: $seconds must be 0..59');
    }
    return NepaliDate(
      _year,
      _month,
      _day,
      hour: _hour,
      minute: _minute,
      second: seconds,
      millisecond: _millisecond,
      locale: _locale,
    );
  }

  /// Returns a new instance with the millisecond-of-second set (0..999).
  NepaliDate setMilliseconds(int ms) {
    if (ms < 0 || ms > 999) {
      throw RangeError('setMilliseconds: $ms must be 0..999');
    }
    return NepaliDate(
      _year,
      _month,
      _day,
      hour: _hour,
      minute: _minute,
      second: _second,
      millisecond: ms,
      locale: _locale,
    );
  }

  // ─── Comparison ───

  /// Signed difference in whole days: `this - other`.
  ///
  /// Measured by **elapsed time** and **truncated toward zero**, so two times
  /// less than a day apart are `0` days apart (matching [differenceInHours]
  /// and the date-fns convention). Use [differenceInCalendarDays] to count
  /// calendar-day boundaries instead of elapsed time.
  int diffDays(NepaliDate other) {
    return _wholeUnits(
      (toDateTimeUtc().millisecondsSinceEpoch -
              other.toDateTimeUtc().millisecondsSinceEpoch) /
          _msPerDay,
    );
  }

  /// Signed whole days, `this − other`. Alias of [diffDays].
  int differenceInDays(NepaliDate other) => diffDays(other);

  /// Signed whole weeks, truncated toward zero.
  int differenceInWeeks(NepaliDate other) => _wholeUnits(diffDays(other) / 7);

  /// Signed whole hours, truncated toward zero.
  int differenceInHours(NepaliDate other) =>
      _wholeUnits(differenceInMilliseconds(other) / 3600000);

  /// Signed whole minutes, truncated toward zero.
  int differenceInMinutes(NepaliDate other) =>
      _wholeUnits(differenceInMilliseconds(other) / 60000);

  /// Signed whole seconds, truncated toward zero.
  int differenceInSeconds(NepaliDate other) =>
      _wholeUnits(differenceInMilliseconds(other) / 1000);

  /// Signed milliseconds, `this − other`.
  int differenceInMilliseconds(NepaliDate other) =>
      toDateTimeUtc().millisecondsSinceEpoch -
      other.toDateTimeUtc().millisecondsSinceEpoch;

  /// Calendar-day difference, ignoring time-of-day.
  int differenceInCalendarDays(NepaliDate other) =>
      startOfDay().diffDays(other.startOfDay());

  /// Number of BS month-boundaries crossed (signed).
  int differenceInCalendarMonths(NepaliDate other) =>
      (_year - other._year) * 12 + (_month - other._month);

  /// Whole BS months between, signed.
  int differenceInMonths(NepaliDate other) {
    final sign = isBefore(other) ? -1 : 1;
    final later = sign == 1 ? this : other;
    final earlier = sign == 1 ? other : this;
    var months = later.differenceInCalendarMonths(earlier);
    if (later._day < earlier._day) months -= 1;
    if (months <= 0) return 0;
    return sign * months;
  }

  /// Number of BS year-boundaries crossed (signed).
  int differenceInCalendarYears(NepaliDate other) => _year - other._year;

  /// Whole BS years between, signed.
  int differenceInYears(NepaliDate other) =>
      _wholeUnits(differenceInMonths(other) / 12);

  /// True if `this` precedes [other] (date+time).
  bool isBefore(NepaliDate other) =>
      toDateTimeUtc().millisecondsSinceEpoch <
      other.toDateTimeUtc().millisecondsSinceEpoch;

  /// True if `this` follows [other] (date+time).
  bool isAfter(NepaliDate other) =>
      toDateTimeUtc().millisecondsSinceEpoch >
      other.toDateTimeUtc().millisecondsSinceEpoch;

  /// True if both BS dates (ignoring time) are the same calendar day.
  bool isSameDay(NepaliDate other) =>
      _year == other._year && _month == other._month && _day == other._day;

  // ─── Convenience predicates ───

  /// True when this is the first day of its BS month.
  bool isFirstDayOfMonth() => _day == 1;

  /// True when this is the last day of its BS month.
  bool isLastDayOfMonth() => _day == daysInBsMonth(_year, _month);

  /// True when this BS year has 366 days.
  bool isLeapYear() => daysInBsYear(_year) == 366;

  /// True when this calendar day falls on a weekend day.
  ///
  /// Default weekend is `[6]` (Saturday — Nepal's standard). Pass `[0, 6]`
  /// for Sun+Sat.
  bool isWeekend({List<int> weekendDays = const [6]}) =>
      weekendDays.contains(getDay());

  // ─── Fiscal year ───

  /// BS fiscal year that this date belongs to.
  ///
  /// Nepal's FY runs Shrawan 1 (m4) through Ashad-end (m3 of next BS year),
  /// named after the BS year of Shrawan.
  int getFiscalYear() => _month >= 4 ? _year : _year - 1;

  /// Quarter (1..4) within the fiscal year.
  int getFiscalQuarter() {
    if (_month >= 4 && _month <= 6) return 1;
    if (_month >= 7 && _month <= 9) return 2;
    if (_month >= 10 && _month <= 12) return 3;
    return 4;
  }

  /// Returns a new instance at Shrawan 1 of this date's fiscal year.
  NepaliDate startOfFiscalYear() =>
      NepaliDate(getFiscalYear(), 4, 1, locale: _locale);

  /// Returns a new instance at the last day of Ashad of this date's fiscal year.
  NepaliDate endOfFiscalYear() {
    final fy = getFiscalYear();
    return NepaliDate(fy + 1, 3, daysInBsMonth(fy + 1, 3), locale: _locale);
  }

  // ─── JSON / equality ───

  /// JSON-friendly representation.
  Map<String, Object> toJson() {
    final ad = toAd();
    return {
      'bs': {'year': _year, 'month': _month, 'day': _day},
      'ad': {'year': ad.year, 'month': ad.month, 'day': ad.day},
      'iso': toDateTimeUtc().toIso8601String(),
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NepaliDate &&
        other._year == _year &&
        other._month == _month &&
        other._day == _day &&
        other._hour == _hour &&
        other._minute == _minute &&
        other._second == _second &&
        other._millisecond == _millisecond;
  }

  @override
  int get hashCode =>
      Object.hash(_year, _month, _day, _hour, _minute, _second, _millisecond);
}
