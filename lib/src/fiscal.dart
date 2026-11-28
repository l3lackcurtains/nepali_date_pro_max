/// Nepali fiscal-year helpers.
///
/// Nepal's fiscal year runs **Shrawan 1 (month 4)** through **Ashad end
/// (month 3 of the next BS year)**. The fiscal year is named after the BS year
/// in which Shrawan 1 falls — e.g. FY 2081/82 starts on Shrawan 1, 2081 BS.
library;

import 'data.dart';
import 'locale.dart';
import 'nepali_date.dart';

/// Month number where the Nepali fiscal year starts (Shrawan = 4).
const int kFiscalYearStartMonth = 4;

/// The BS fiscal year that [date] belongs to.
int getFiscalYear(NepaliDate date) {
  return date.getMonth() >= kFiscalYearStartMonth
      ? date.getYear()
      : date.getYear() - 1;
}

/// First day of the fiscal year [fy]: Shrawan 1, BS [fy].
NepaliDate startOfFiscalYear(int fy) =>
    NepaliDate.fromBs(fy, kFiscalYearStartMonth, 1);

/// Last day of the fiscal year [fy]: Ashad-end (month 3) of BS `fy + 1`.
NepaliDate endOfFiscalYear(int fy) {
  final lastDay = daysInBsMonth(fy + 1, kFiscalYearStartMonth - 1);
  return NepaliDate.fromBs(fy + 1, kFiscalYearStartMonth - 1, lastDay);
}

/// Format a fiscal year as `"YYYY/YY"` (e.g. `2081 → "2081/82"`).
///
/// Digits follow the active locale: ASCII for `"en"`, Devanagari for `"ne"`.
///
/// ```dart
/// formatFiscalYear(2081)               // "2081/82"
/// formatFiscalYear(2081, locale: 'ne') // "२०८१/८२"
/// ```
String formatFiscalYear(int fy, {Object? locale}) {
  final next = (fy + 1) % 100;
  final right = next < 10 ? '0$next' : '$next';
  final out = '$fy/$right';
  final loc = resolveLocaleArg(locale);
  return loc.digits(out);
}

/// Quarter (1..4) within the fiscal year that [date] belongs to.
///
/// - Q1: Shrawan–Ashwin (4–6)
/// - Q2: Kartik–Poush (7–9)
/// - Q3: Magh–Chaitra (10–12)
/// - Q4: Baishakh–Ashad (1–3)
int getFiscalQuarter(NepaliDate date) {
  final m = date.getMonth();
  if (m >= 4 && m <= 6) return 1;
  if (m >= 7 && m <= 9) return 2;
  if (m >= 10 && m <= 12) return 3;
  return 4;
}
