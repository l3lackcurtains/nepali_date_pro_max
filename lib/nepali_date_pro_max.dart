/// `nepali_date_pro_max` — production-grade Nepali Bikram Sambat ↔ Gregorian
/// date converter with a full date-fns-style utility layer.
///
/// Supported BS year range: **1975 → 2099** (≈ AD 1918-04-13 → 2043-04-13).
///
/// Three layers of API:
///
/// 1. **Functional core** (lightweight):
/// ```dart
/// import 'package:nepali_date_pro_max/nepali_date_pro_max.dart';
/// bsToAd(2081, 1, 1);          // AdDate(2024, 4, 13)
/// adToBs(2024, 4, 13);         // BsDate(2081, 1, 1)
/// ```
///
/// 2. **Object-oriented** (rich, immutable):
/// ```dart
/// NepaliDate.now().format('YYYY-MM-DD dddd');
/// NepaliDate.fromAd(2024, 4, 13).addDays(7).toAd();
/// ```
///
/// 3. **date-fns-style utilities**:
/// ```dart
/// addDays(d, 7);
/// isToday(d);
/// differenceInDays(a, b);
/// eachDayOfInterval(NepaliInterval(start, end));
/// formatDistance(a, b);
/// getCalendarMonth(2081, 1);
/// getFiscalYear(d);
/// ```
library;

// ─── Types ───
export 'src/types.dart';

// ─── Data ───
export 'src/data.dart'
    show
        kFirstBsYear,
        kLastBsYear,
        kAnchorAdYear,
        kAnchorAdMonth,
        kAnchorAdDay,
        kAnchorWeekday,
        kBsYearData,
        kBsYearTotals,
        daysInBsMonth,
        daysInBsYear,
        isBsLeapYear;

// ─── Constants ───
export 'src/constants.dart';

// ─── Locale ───
export 'src/locale.dart'
    show
        NepaliLocale,
        LocaleRelativeTime,
        registerLocale,
        getLocale,
        hasLocale,
        listLocales,
        getGlobalLocale,
        setGlobalLocale,
        resolveGlobalLocale,
        resolveLocaleArg,
        resolveRelativeTime,
        getMonthNames,
        getWeekdayNames,
        localizeDigits;

// ─── Core conversion ───
export 'src/convert.dart'
    show
        bsToAd,
        adToBs,
        fromJsDate,
        bsWeekday,
        bsDayOfYear,
        bsFromDayOfYear,
        kNptOffsetMs;

// ─── Formatting & parsing ───
export 'src/format.dart' show formatBs;
export 'src/parse.dart' show parseBs;

// ─── The class ───
export 'src/nepali_date.dart';

// ─── Arithmetic helpers ───
export 'src/arithmetic.dart';

// ─── Setters ───
export 'src/setters.dart';

// ─── Comparisons / is* ───
export 'src/comparisons.dart';

// ─── Bounds ───
export 'src/bounds.dart' hide startOfWeek, endOfWeek;

// ─── Differences ───
export 'src/diff.dart';

// ─── Interval enumerators ───
export 'src/intervals.dart';

// ─── Aggregate util ───
export 'src/util.dart';

// ─── Distance / relative ───
export 'src/distance.dart';

// ─── Fiscal year ───
export 'src/fiscal.dart';

// ─── Calendar grid ───
export 'src/calendar.dart';

// ─── Cross-calendar range ───
export 'src/range.dart';
