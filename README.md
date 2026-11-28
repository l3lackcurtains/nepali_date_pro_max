# nepali_date_pro_max

Production-grade Bikram Sambat (BS) ↔ Gregorian (AD) date converter for Dart/Flutter.

Dart port of the [nepali-date-pro-max](https://www.npmjs.com/package/nepali-date-pro-max) TypeScript library.

## Features

- **Full BS 1975–2099 lookup table** (125 years, ~AD 1918–2043)
- **Immutable `NepaliDate` class** — arithmetic returns new instances
- **Locale-aware formatting** — `en` (ASCII, Roman) and `ne` (Devanagari)
- **Calendar grid builder** — ready-to-render 7-column month grids
- **Fiscal-year helpers** — Nepal FY runs Shrawan 1 → Ashad end
- **Distance formatters** — `formatDistance`, `formatDistanceToNow`, `formatRelative`
- **Range converters** — AD↔BS range endpoints and day/month enumerations
- **Interval enumerators** — every day/week/month/year in a range
- **date-fns-style helpers** — `addDays`, `setMonth`, `isToday`, `differenceInDays`, etc.

## Quick Start

```dart
import 'package:nepali_date_pro_max/nepali_date_pro_max.dart';

// Construction
final d = NepaliDate.fromBs(2081, 1, 1);
print(d.format('YYYY-MM-DD'));   // 2081-01-01
print(d.format('DD MMMM YYYY')); // 01 Baishakh 2081

// Devanagari
NepaliDate.setGlobalLocale('ne');
print(d.format('DD MMMM YYYY')); // ०१ बैशाख २०८१

// AD ↔ BS conversion
final ad = bsToAd(2081, 1, 1);   // AdDate(2024, 4, 13)
final bs = adToBs(2024, 4, 13);   // BsDate(2081, 1, 1)

// Arithmetic
final next = d.addDays(7);
final prev = d.subMonths(1);

// Calendar grid
final cal = getCalendarMonth(2081, 1);
print(cal.monthName);        // Baishakh
print(cal.weeks.length);     // 6 (a Nepali month spans 5 or 6 weeks)

// Fiscal year
print(getFiscalYear(d));        // 2081
print(formatFiscalYear(2081));  // 2081/82
```

## Supported Locales

| Name | Script | Digits |
|------|--------|--------|
| `en` | Roman  | ASCII  |
| `ne` | Devanagari | Devanagari |

Register custom locales with `registerLocale(NepaliLocale(...))`.

## Public types

Every public type is exported from `package:nepali_date_pro_max/nepali_date_pro_max.dart`:

```dart
import 'package:nepali_date_pro_max/nepali_date_pro_max.dart';

BsDate        // { year, month, day } in BS
AdDate        // { year, month, day } in AD
BsDateTime    // BS date + time-of-day
MonthDay      // { month, day } — returned by bsFromDayOfYear
NepaliDateDetails
NepaliLocale
LocaleRelativeTime
NepaliInterval
DateInput
CalendarDayCell
CalendarWeek
CalendarMonth
CalendarMonthOptions
```

## BS Year Range

BS 1975 → 2099, anchored to AD 1918-04-13 (Saturday).
