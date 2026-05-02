# Changelog

## 1.0.0

- Initial release: Dart port of nepali-date-pro-max (TypeScript).
- Full BS 1975–2099 lookup table (125 years).
- `NepaliDate` immutable class with rich API.
- Locale support: `en` (ASCII) and `ne` (Devanagari).
- Calendar grid builder (`getCalendarMonth`, `getCalendarYear`).
- Fiscal-year helpers.
- Distance formatters (`formatDistance`, `formatDistanceToNow`, `formatRelative`).
- Range converters (`convertAdRangeToBs`, `eachBsDayInAdRange`, etc.).
- Interval enumerators (`eachDayOfInterval`, `eachMonthOfInterval`, etc.).
- date-fns-style functional wrappers for arithmetic, setters, comparisons, and diffs.
