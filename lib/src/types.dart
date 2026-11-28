/// Core data-transfer types for Bikram Sambat and Gregorian dates.
library;

/// A plain Bikram Sambat calendar date (no time component).
///
/// - [year]: BS year, e.g. 2081
/// - [month]: 1-indexed (1=Baishakh, 12=Chaitra)
/// - [day]: 1-indexed day of month
class BsDate {
  /// BS year (e.g. 2081).
  final int year;

  /// BS month, 1-indexed (1=Baishakh, 12=Chaitra).
  final int month;

  /// Day of month, 1-indexed.
  final int day;

  /// Creates a [BsDate].
  const BsDate(this.year, this.month, this.day);

  @override
  String toString() => 'BsDate($year, $month, $day)';

  @override
  bool operator ==(Object other) =>
      other is BsDate &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);
}

/// A plain Gregorian (AD) calendar date (no time component).
///
/// - [year]: AD year, e.g. 2024
/// - [month]: 1-indexed (1=January, 12=December)
/// - [day]: 1-indexed day of month
class AdDate {
  /// AD year (e.g. 2024).
  final int year;

  /// AD month, 1-indexed (1=January, 12=December).
  final int month;

  /// Day of month, 1-indexed.
  final int day;

  /// Creates an [AdDate].
  const AdDate(this.year, this.month, this.day);

  @override
  String toString() => 'AdDate($year, $month, $day)';

  @override
  bool operator ==(Object other) =>
      other is AdDate &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);
}

/// A BS month/day pair — the result of resolving a BS day-of-year.
///
/// Returned by `bsFromDayOfYear`. Mirrors the `{ month, day }` object shape
/// of the TypeScript sibling package (`nepali-date-pro-max`).
class MonthDay {
  /// BS month, 1-indexed (1=Baishakh, 12=Chaitra).
  final int month;

  /// Day of month, 1-indexed.
  final int day;

  /// Creates a [MonthDay].
  const MonthDay(this.month, this.day);

  @override
  String toString() => 'MonthDay($month, $day)';

  @override
  bool operator ==(Object other) =>
      other is MonthDay && other.month == month && other.day == day;

  @override
  int get hashCode => Object.hash(month, day);
}

/// A BS date with optional time-of-day fields (Asia/Kathmandu wall clock).
class BsDateTime extends BsDate {
  /// Hour of day (0–23).
  final int hour;

  /// Minute of hour (0–59).
  final int minute;

  /// Second of minute (0–59).
  final int second;

  /// Millisecond of second (0–999).
  final int millisecond;

  /// Creates a [BsDateTime].
  const BsDateTime(
    super.year,
    super.month,
    super.day, {
    this.hour = 0,
    this.minute = 0,
    this.second = 0,
    this.millisecond = 0,
  });
}

/// Output of [NepaliDate.getDetails] — everything you might want to know about
/// a Nepali date.
class NepaliDateDetails {
  /// BS calendar fields.
  final BsDate bs;

  /// AD (Gregorian) calendar fields.
  final AdDate ad;

  /// Day of week: 0=Sunday, 1=Monday, …, 6=Saturday.
  final int weekday;

  /// Weekday name in the active locale (e.g. `"Saturday"` / `"शनिबार"`).
  final String weekdayName;

  /// Month name in the active locale (e.g. `"Baishakh"` / `"बैशाख"`).
  final String monthName;

  /// Day-of-year in BS (1-indexed).
  final int dayOfYear;

  /// Total days in this BS year.
  final int daysInYear;

  /// Total days in this BS month.
  final int daysInMonth;

  /// Locale used to render [weekdayName] and [monthName].
  final String locale;

  /// Creates a [NepaliDateDetails].
  const NepaliDateDetails({
    required this.bs,
    required this.ad,
    required this.weekday,
    required this.weekdayName,
    required this.monthName,
    required this.dayOfYear,
    required this.daysInYear,
    required this.daysInMonth,
    required this.locale,
  });
}
