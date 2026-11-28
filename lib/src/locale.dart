/// Locale system — global + per-instance locale switching.
///
/// Two locales ship built-in:
///   - `"en"` — Roman script, ASCII digits (default)
///   - `"ne"` — Devanagari script, Devanagari digits
///
/// Register custom locales with [registerLocale].
/// Set the global default with [setGlobalLocale].
library;

import 'constants.dart';

/// Phrasebook used by [formatDistance], [formatDistanceToNow], and
/// [formatRelative]. Mirrors the TypeScript `LocaleRelativeTime` shape.
class LocaleRelativeTime {
  /// "less than a minute" phrase.
  final String lessThanMinute;

  /// N minutes phrase.
  final String Function(int n) minute;

  /// About N hours phrase.
  final String Function(int n) aboutHour;

  /// About N days phrase.
  final String Function(int n) aboutDay;

  /// N days phrase.
  final String Function(int n) day;

  /// About N months phrase.
  final String Function(int n) aboutMonth;

  /// N months phrase.
  final String Function(int n) month;

  /// About N years phrase.
  final String Function(int n) aboutYear;

  /// Almost N years phrase.
  final String Function(int n) almostYear;

  /// Over N years phrase.
  final String Function(int n) overYear;

  /// N years phrase.
  final String Function(int n) year;

  /// Wrap a duration phrase as past tense (e.g. `"5 minutes ago"`).
  final String Function(String phrase) ago;

  /// Wrap a duration phrase as future tense (e.g. `"in 5 minutes"`).
  final String Function(String phrase) inFuture;

  /// "today" phrase.
  final String today;

  /// "yesterday" phrase.
  final String yesterday;

  /// "tomorrow" phrase.
  final String tomorrow;

  /// "in N days" phrase.
  final String Function(int n) inNDays;

  /// "N days ago" phrase.
  final String Function(int n) nDaysAgo;

  /// Creates a [LocaleRelativeTime].
  const LocaleRelativeTime({
    required this.lessThanMinute,
    required this.minute,
    required this.aboutHour,
    required this.aboutDay,
    required this.day,
    required this.aboutMonth,
    required this.month,
    required this.aboutYear,
    required this.almostYear,
    required this.overYear,
    required this.year,
    required this.ago,
    required this.inFuture,
    required this.today,
    required this.yesterday,
    required this.tomorrow,
    required this.inNDays,
    required this.nDaysAgo,
  });
}

/// A locale describes how a [NepaliDate] renders to text.
///
/// Built-in locales are `"en"` and `"ne"`. Add custom locales with
/// [registerLocale].
class NepaliLocale {
  /// Locale identifier, e.g. `"en"`, `"ne"`.
  final String name;

  /// Full BS month names (length 12, index 0=Baishakh).
  final List<String> months;

  /// Short BS month names (length 12).
  final List<String> monthsShort;

  /// Full weekday names (length 7, index 0=Sunday).
  final List<String> weekdays;

  /// Short weekday names (length 7).
  final List<String> weekdaysShort;

  /// Minimum-width weekday names (length 7).
  final List<String> weekdaysMin;

  /// Convert an ASCII integer/string to this locale's numeral system.
  /// Identity for `"en"`, Devanagari for `"ne"`.
  final String Function(Object input) digits;

  /// Optional relative-time phrasebook. Falls back to `"en"` if null.
  final LocaleRelativeTime? relativeTime;

  /// Creates a [NepaliLocale].
  const NepaliLocale({
    required this.name,
    required this.months,
    required this.monthsShort,
    required this.weekdays,
    required this.weekdaysShort,
    required this.weekdaysMin,
    required this.digits,
    this.relativeTime,
  });
}

// ─── Built-in relative time phrasebooks ───

final _enRelative = LocaleRelativeTime(
  lessThanMinute: 'less than a minute',
  minute: (n) => '$n minute${n == 1 ? '' : 's'}',
  aboutHour: (n) => 'about $n hour${n == 1 ? '' : 's'}',
  aboutDay: (n) => 'about $n day${n == 1 ? '' : 's'}',
  day: (n) => '$n day${n == 1 ? '' : 's'}',
  aboutMonth: (n) => 'about $n month${n == 1 ? '' : 's'}',
  month: (n) => '$n month${n == 1 ? '' : 's'}',
  aboutYear: (n) => 'about $n year${n == 1 ? '' : 's'}',
  almostYear: (n) => 'almost $n year${n == 1 ? '' : 's'}',
  overYear: (n) => 'over $n year${n == 1 ? '' : 's'}',
  year: (n) => '$n year${n == 1 ? '' : 's'}',
  ago: (s) => '$s ago',
  inFuture: (s) => 'in $s',
  today: 'today',
  yesterday: 'yesterday',
  tomorrow: 'tomorrow',
  inNDays: (n) => 'in $n day${n == 1 ? '' : 's'}',
  nDaysAgo: (n) => '$n day${n == 1 ? '' : 's'} ago',
);

final _neRelative = LocaleRelativeTime(
  lessThanMinute: 'एक मिनेटभन्दा कम',
  minute: (n) => '${toDevanagariDigits(n)} मिनेट',
  aboutHour: (n) => 'लगभग ${toDevanagariDigits(n)} घण्टा',
  aboutDay: (n) => 'लगभग ${toDevanagariDigits(n)} दिन',
  day: (n) => '${toDevanagariDigits(n)} दिन',
  aboutMonth: (n) => 'लगभग ${toDevanagariDigits(n)} महिना',
  month: (n) => '${toDevanagariDigits(n)} महिना',
  aboutYear: (n) => 'लगभग ${toDevanagariDigits(n)} वर्ष',
  almostYear: (n) => 'झण्डै ${toDevanagariDigits(n)} वर्ष',
  overYear: (n) => '${toDevanagariDigits(n)} वर्षभन्दा बढी',
  year: (n) => '${toDevanagariDigits(n)} वर्ष',
  ago: (s) => '$s अघि',
  inFuture: (s) => '$s पछि',
  today: 'आज',
  yesterday: 'हिजो',
  tomorrow: 'भोलि',
  inNDays: (n) => '${toDevanagariDigits(n)} दिनमा',
  nDaysAgo: (n) => '${toDevanagariDigits(n)} दिन अघि',
);

// ─── Built-in locale objects ───

final _enLocale = NepaliLocale(
  name: 'en',
  months: kBsMonthNames,
  monthsShort: kBsMonthNamesShort,
  weekdays: kWeekdayNames,
  weekdaysShort: kWeekdayNamesShort,
  weekdaysMin: kWeekdayNamesMin,
  digits: (input) => input.toString(),
  relativeTime: _enRelative,
);

final _neLocale = NepaliLocale(
  name: 'ne',
  months: kBsMonthNamesNp,
  monthsShort: kBsMonthNamesNp, // Devanagari has no short form in common use
  weekdays: kWeekdayNamesNp,
  weekdaysShort: kWeekdayNamesNpShort,
  weekdaysMin: kWeekdayNamesNpShort,
  digits: toDevanagariDigits,
  relativeTime: _neRelative,
);

// ─── Registry ───

final Map<String, NepaliLocale> _registry = {'en': _enLocale, 'ne': _neLocale};

String _globalLocaleName = 'en';

/// Register a custom locale.
///
/// After registering, refer to it by name in `NepaliDate.withLocale('xx')`,
/// format calls, etc.
///
/// Throws [ArgumentError] if [locale] fields are malformed.
void registerLocale(NepaliLocale locale) {
  if (locale.name.isEmpty) {
    throw ArgumentError('registerLocale: locale.name is required');
  }
  if (locale.months.length != 12 ||
      locale.monthsShort.length != 12 ||
      locale.weekdays.length != 7 ||
      locale.weekdaysShort.length != 7 ||
      locale.weekdaysMin.length != 7) {
    throw ArgumentError(
      'registerLocale("${locale.name}"): months[12], monthsShort[12], '
      'weekdays[7], weekdaysShort[7], weekdaysMin[7] are required',
    );
  }
  _registry[locale.name] = locale;
}

/// Look up a registered locale by name. Throws [RangeError] if unknown.
NepaliLocale getLocale(String name) {
  final loc = _registry[name];
  if (loc == null) {
    final known = _registry.keys.map((n) => '"$n"').join(', ');
    throw RangeError(
      'Unknown locale "$name". Known locales: $known. '
      'Use registerLocale() to add custom ones.',
    );
  }
  return loc;
}

/// Returns `true` if a locale with [name] has been registered.
bool hasLocale(String name) => _registry.containsKey(name);

/// Returns all registered locale names.
List<String> listLocales() => _registry.keys.toList();

/// Returns the current global locale name (default `"en"`).
String getGlobalLocale() => _globalLocaleName;

/// Sets the global locale by name. Throws [RangeError] if unknown.
void setGlobalLocale(String name) {
  getLocale(name); // validates
  _globalLocaleName = name;
}

/// Returns the resolved global [NepaliLocale] object.
NepaliLocale resolveGlobalLocale() => getLocale(_globalLocaleName);

/// Resolves a locale argument: name string, [NepaliLocale] object, or null
/// (falls back to global).
NepaliLocale resolveLocaleArg(Object? locale) {
  if (locale == null) return resolveGlobalLocale();
  if (locale is String) return getLocale(locale);
  if (locale is NepaliLocale) return locale;
  throw ArgumentError('locale must be a String locale name or NepaliLocale');
}

/// Returns the relative-time phrasebook for [loc], falling back to `"en"`.
LocaleRelativeTime resolveRelativeTime(NepaliLocale loc) =>
    loc.relativeTime ?? _enRelative;

/// BS month names in the given locale.
///
/// [length] defaults to `"long"`. Pass `"short"` for the abbreviated set.
List<String> getMonthNames(Object? locale, {String length = 'long'}) {
  final loc = resolveLocaleArg(locale);
  return length == 'short' ? loc.monthsShort : loc.months;
}

/// Weekday names in the given locale, ordered Sun..Sat.
///
/// [length] defaults to `"long"`. Use `"short"` or `"min"` for compact labels.
List<String> getWeekdayNames(Object? locale, {String length = 'long'}) {
  final loc = resolveLocaleArg(locale);
  if (length == 'short') return loc.weekdaysShort;
  if (length == 'min') return loc.weekdaysMin;
  return loc.weekdays;
}

/// Render a number/string in the given locale's numeral system.
///
/// ```dart
/// localizeDigits(2081, locale: 'ne') // "२०८१"
/// ```
String localizeDigits(Object value, {Object? locale}) =>
    resolveLocaleArg(locale).digits(value);
