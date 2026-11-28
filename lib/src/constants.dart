/// String constants: month names, weekday names, Devanagari digit tables.
library;

/// Nepali (Bikram Sambat) month names in Roman script. Index 0 = Baishakh.
const List<String> kBsMonthNames = [
  'Baishakh',
  'Jestha',
  'Ashadh',
  'Shrawan',
  'Bhadra',
  'Ashwin',
  'Kartik',
  'Mangsir',
  'Poush',
  'Magh',
  'Falgun',
  'Chaitra',
];

/// Short Roman BS month names. Index 0 = Bai.
const List<String> kBsMonthNamesShort = [
  'Bai',
  'Jes',
  'Ash',
  'Shr',
  'Bha',
  'Ashw',
  'Kar',
  'Man',
  'Pou',
  'Mag',
  'Fal',
  'Cha',
];

/// Nepali (Bikram Sambat) month names in Devanagari. Index 0 = बैशाख.
const List<String> kBsMonthNamesNp = [
  'बैशाख',
  'जेठ',
  'असार',
  'साउन',
  'भदौ',
  'असोज',
  'कार्तिक',
  'मंसिर',
  'पौष',
  'माघ',
  'फाल्गुन',
  'चैत',
];

/// English Gregorian month names (1-indexed: index 0 = January).
const List<String> kAdMonthNames = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

/// Short English Gregorian month names.
const List<String> kAdMonthNamesShort = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// Weekday names in English. Index 0 = Sunday … 6 = Saturday.
const List<String> kWeekdayNames = [
  'Sunday',
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
];

/// Short weekday names in English.
const List<String> kWeekdayNamesShort = [
  'Sun',
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
];

/// Minimum-width weekday labels (2 chars each).
const List<String> kWeekdayNamesMin = [
  'Su',
  'Mo',
  'Tu',
  'We',
  'Th',
  'Fr',
  'Sa',
];

/// Weekday names in Nepali (Devanagari). Index 0 = आइतबार (Sunday).
const List<String> kWeekdayNamesNp = [
  'आइतबार',
  'सोमबार',
  'मंगलबार',
  'बुधबार',
  'बिहीबार',
  'शुक्रबार',
  'शनिबार',
];

/// Short Nepali weekday names (Devanagari).
const List<String> kWeekdayNamesNpShort = [
  'आइत',
  'सोम',
  'मंगल',
  'बुध',
  'बिही',
  'शुक्र',
  'शनि',
];

/// Devanagari digit characters, indexed 0–9.
const List<String> kDevanagariDigits = [
  '०',
  '१',
  '२',
  '३',
  '४',
  '५',
  '६',
  '७',
  '८',
  '९',
];

/// Map from Devanagari digit → ASCII digit character.
const Map<String, String> kDevanagariToAscii = {
  '०': '0',
  '१': '1',
  '२': '2',
  '३': '3',
  '४': '4',
  '५': '5',
  '६': '6',
  '७': '7',
  '८': '8',
  '९': '9',
};

/// Convert an ASCII integer or string to its Devanagari representation.
///
/// Non-digit characters are passed through unchanged.
///
/// ```dart
/// toDevanagariDigits(2081)        // "२०८१"
/// toDevanagariDigits('2081-01-15') // "२०८१-०१-१५"
/// ```
String toDevanagariDigits(Object input) {
  final s = input.toString();
  final buf = StringBuffer();
  for (final ch in s.runes) {
    if (ch >= 48 && ch <= 57) {
      buf.write(kDevanagariDigits[ch - 48]);
    } else {
      buf.writeCharCode(ch);
    }
  }
  return buf.toString();
}

/// Convert a string containing Devanagari digits to ASCII digits.
///
/// Non-Devanagari characters are passed through unchanged.
///
/// ```dart
/// toAsciiDigits('२०८१-०१-१५') // "2081-01-15"
/// ```
String toAsciiDigits(String input) {
  final buf = StringBuffer();
  for (final ch in input.split('')) {
    buf.write(kDevanagariToAscii[ch] ?? ch);
  }
  return buf.toString();
}
