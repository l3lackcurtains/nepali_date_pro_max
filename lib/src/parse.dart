/// Parse a BS date string.
///
/// Accepts both ASCII and Devanagari digits and the common separators
/// `-`, `/`, `.`. Strict order: `YYYY{sep}MM{sep}DD`.
library;

import 'constants.dart';
import 'data.dart';
import 'types.dart';

final _parseRe = RegExp(r'^(\d{4})[-/.](\d{1,2})[-/.](\d{1,2})$');

/// Parse a BS date string into a [BsDate].
///
/// ```dart
/// parseBs('2081-01-15')  // BsDate(2081, 1, 15)
/// parseBs('२०८१/०१/१५') // BsDate(2081, 1, 15)
/// parseBs('2081.1.5')    // BsDate(2081, 1, 5)
/// ```
///
/// Throws [FormatException] when the string is malformed.
/// Throws [RangeError] when the date is out of range.
BsDate parseBs(String input) {
  final ascii = toAsciiDigits(input).trim();
  final m = _parseRe.firstMatch(ascii);
  if (m == null) {
    throw FormatException(
      'parseBs: cannot parse "$input" — expected YYYY-MM-DD '
      '(also accepts / or . separators)',
    );
  }
  final year = int.parse(m.group(1)!);
  final month = int.parse(m.group(2)!);
  final day = int.parse(m.group(3)!);

  if (year < kFirstBsYear || year > kLastBsYear) {
    throw RangeError(
      'parseBs: BS year $year is outside supported range '
      '[$kFirstBsYear, $kLastBsYear]',
    );
  }
  if (month < 1 || month > 12) {
    throw RangeError('parseBs: BS month $month must be 1..12');
  }
  final dim = daysInBsMonth(year, month);
  if (day < 1 || day > dim) {
    throw RangeError(
      'parseBs: BS day $day is invalid for $year-$month (1..$dim)',
    );
  }
  return BsDate(year, month, day);
}
