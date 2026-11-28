/// Internal helpers shared across modules. **Not part of the public API** —
/// nothing here is re-exported from `nepali_date_pro_max.dart`.
///
/// Mirrors the TypeScript sibling's `src/internal.ts`.
library;

import 'data.dart';
import 'nepali_date.dart';

/// Milliseconds in a day.
const int kMsPerDay = 86400000;

/// UTC timestamp of the first supported day (BS 1975-01-01 = AD 1918-04-13).
final int kSupportedStartMs = DateTime.utc(
  kAnchorAdYear,
  kAnchorAdMonth,
  kAnchorAdDay,
).millisecondsSinceEpoch;

/// Number of days from BS 1975-01-01 to the last day of BS 2099.
int _daysToLastSupportedDay() {
  var days = 0;
  for (var y = kFirstBsYear; y < kLastBsYear; y++) {
    days += kBsYearTotals[y]!;
  }
  final lastYear = kBsYearData[kLastBsYear]!;
  for (var m = 0; m < 11; m++) {
    days += lastYear[m];
  }
  return days + daysInBsMonth(kLastBsYear, 12) - 1;
}

/// UTC timestamp of the last supported day (the final day of BS 2099).
final int kSupportedEndMs =
    kSupportedStartMs + _daysToLastSupportedDay() * kMsPerDay;

/// True when [utcMs] falls inside the supported calendar range.
bool isWithinSupportedRange(int utcMs) =>
    utcMs >= kSupportedStartMs && utcMs <= kSupportedEndMs;

/// True when stepping [sign] months from [cur] stays inside the supported BS
/// range — used to stop enumerations before walking past the last month.
bool monthStepIsSupported(NepaliDate cur, int sign) {
  final total =
      (cur.getYear() - kFirstBsYear) * 12 + (cur.getMonth() - 1) + sign;
  final year = kFirstBsYear + (total / 12).floor();
  return year >= kFirstBsYear && year <= kLastBsYear;
}

/// True when stepping [sign] weeks from [cur] stays inside the supported BS
/// range — used to stop enumerations before walking past the last week.
bool weekStepIsSupported(NepaliDate cur, int sign) {
  final ad = cur.toAd();
  final ts =
      DateTime.utc(ad.year, ad.month, ad.day).millisecondsSinceEpoch +
      sign * 7 * kMsPerDay;
  return isWithinSupportedRange(ts);
}

/// Truncates [value] toward zero, normalising `-0` to `0` so that strict
/// equality checks behave as users expect.
///
/// Dart integers have no negative zero, so the normalisation is a no-op here —
/// the helper exists to mirror the TypeScript sibling's `wholeUnits()`.
int wholeUnits(num value) => value.truncate();
