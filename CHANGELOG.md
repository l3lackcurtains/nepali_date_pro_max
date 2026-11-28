# Changelog

## 2.0.0

> **Major release.** Calendar data corrections, stricter validation, `diffDays` truncation and locale-preserving setters change public behaviour. Read the *Changed* list below before upgrading.

### Fixed
- **`NepaliDate.setGlobalLocale()` recursed into itself and crashed with a `StackOverflowError`.**
  The static method shadowed the top-level `setGlobalLocale()` from `locale.dart`, so the call
  inside the class body resolved to itself. It is a documented public API (the README calls it)
  and it always threw. It now calls the top-level function via an aliased import.
- **`bsFromDayOfYear()` returned an unnameable private type.** The public function returned
  `_MonthDay`, so consumers could not annotate the result and `toString()` printed
  `Instance of '_MonthDay'`. The helper is now a public `MonthDay` class (with `month`, `day`,
  `toString`, `==`, `hashCode`), mirroring the TypeScript sibling's `{ month, day }`.
- **`getCalendarMonth(1975, 1)` and `getCalendarMonth(2099, 12)` threw a `RangeError`** — the
  leading/trailing padding cells used `addDays()`, which walks off the supported BS range at the
  table edges. 2 of 1 500 months were unusable; padding cells now degrade to the empty cell.
- **`bsDayOfYear()` silently returned garbage for invalid input** — `bsDayOfYear(2081, 13, 5)`
  returned `371` and `bsDayOfYear(2081, 1, 40)` returned `40`. It now validates the month and
  day and throws a `RangeError`, like every sibling function.
- **`eachDayOfInterval()` counted elapsed days with a *rounded* day count** — a 1-day interval
  from `00:00` to `23:00` produced 2 entries, and an interval could emit a day outside itself.
  It now counts elapsed **whole** days, matching date-fns and the TypeScript sibling exactly
  (`00:00 → 23:00` → 1 entry; `23:00 → 01:00` → 1 entry; `06:00 → 06:00 (+2d)` → 3 entries).
- **`formatRelative()` ignored its `locale` argument** — `formatRelative(d, locale: 'ne')`
  returned ASCII `"2000-01-01"`. The Dart port had dropped the locale that the TypeScript
  sibling already threaded through. An explicit locale now wins; otherwise the date's own
  pinned locale is used.
- **`formatRelative(date, base)` was relative to *now*, not to `base`** — with an explicit base,
  "the day before the base" rendered `"1 days ago"` instead of `"yesterday"`. Every phrase is
  now computed from the base.
- **`formatDistance()` rounded durations across date-fns thresholds** — 23 h 30 min became
  "about 1 day", 91 min became "about 2 hours", 44.5 min became "about 1 hour". The
  TypeScript sibling rounds at each threshold, so this port now does too (the two packages
  produce identical output).
- **Invalid Gregorian dates silently rolled over** — `eachBsDayInAdRange(AdDate(2024, 2, 30), …)`
  enumerated March dates, and `formatAd(AdDate(2024, 2, 30), 'dddd')` printed March 1's
  weekday. Both now throw a `RangeError`, consistent with `adToBs`.
- **`diffDays()` rounded instead of truncating** — 23:00 vs 01:00 *on the same calendar day*
  reported 1 day apart. It now truncates toward zero, consistent with
  `differenceInHours/Minutes/Seconds` and the TypeScript sibling.
- **`weekStartsOn` was not validated** in `startOfWeek` / `setDay` (`weekStartsOn: 7` silently
  behaved like `0`). Both now throw a `RangeError`.
- **English relative-time phrases were not pluralised** — `inNDays(1)` produced `"in 1 days"` and
  `nDaysAgo(1)` produced `"1 days ago"`. Now `"in 1 day"` / `"1 day ago"`.
- **Interval enumerators threw at the supported-range boundary** — `eachMonthOfInterval` ending
  in BS 2099-12 threw *"addMonths: result BS year 2100 is outside supported range"*;
  `eachBsMonthInAdRange` did the same; `eachWeekOfInterval` threw when the interval ended in the
  last supported week or started in the first (whose week-start predates the range). They now
  stop/skip at the boundary.
- **BS 2084 / 2085 / 2086 month lengths were stale.** The authoritative table at
  [subeshb1/Nepali-Date](https://github.com/subeshb1/Nepali-Date) was corrected on **2026-10-26**
  (commit `fa1aad70`, *"fix(ISS-73): month days for 2084-2086"*) and this package still carried
  the pre-fix rows. **Baisakh 1, 2085 is AD 2028-04-13** (was 2028-04-14), and BS 2086 was off by
  a day from Magh onward.
- **BS 1981 / 1997 / 1998 month lengths were wrong** — three transcription slips in the
  hand-curated 1975–1999 block, confirmed against two independent reference tables.
  Chaitra 1, 1981 is now AD 1925-03-14 (was 03-13), Shrawan 1, 1997 is AD 1940-07-16 (was
  07-15) and Ashwin 1, 1998 is AD 1941-09-16 (was 09-17).
- Doc bugs: `cal.weeks.length` was documented as `~5` (it is 5 **or** 6); the class doc
  referenced a non-existent `NepaliDate.getGlobalLocale()`; `locale.dart` referenced the
  TypeScript-only `NepaliDate.locale('xx')` (the Dart API is `withLocale('xx')`); `setters.dart`
  claimed all setters clamp the day, but `setDate` throws; `diffDays` / `differenceInDays` are
  elapsed-time based (the same calendar day can differ by −1) and are now documented as such.

### Changed
- `bsDayOfYear()` and the AD-date range/format helpers now throw a `RangeError` on invalid
  input instead of silently returning a wrong value.
- `eachDayOfInterval()` counts elapsed whole days (date-fns semantics), matching the
  TypeScript sibling exactly.
- `formatDistance()` rounds at each threshold boundary, matching the TypeScript sibling.
- `formatRelative(date, base)` is now base-relative.
- `weekStartsOn` outside 0–6 throws a `RangeError` in `startOfWeek` / `setDay`.
- The interval enumerators no longer throw at the supported-range boundary.
- `bsFromDayOfYear()` now returns a public `MonthDay` instead of an unnameable private type —
  effectively additive, since the old type could not be annotated by consumers.

### Added
- `analysis_options.yaml` — the package had none. It now enables `package:lints/recommended.yaml`
  plus `strict-casts`, `strict-inference`, `strict-raw-types`, and extra lints
  (`type_annotate_public_apis`, `always_declare_return_types`, `prefer_final_locals`,
  `avoid_dynamic_calls`, `cancel_subscriptions`, `close_sinks`). `flutter analyze` is clean.
- Public `MonthDay` type.
- `lib/src/internal.dart` — private range-boundary helpers (not exported from the public API),
  mirroring the TypeScript sibling's `src/internal.ts`.
- GitHub Actions CI workflow (`pub get` → `dart format` check → `analyze` → `test`).
- pub.dev metadata: `topics`, `issue_tracker`, and a corrected `repository`/`homepage`
  (they pointed at the `flutter-packages` monorepo instead of this package's own repository).
- 148 tests (up from 76), including a full-calendar round-trip over all 45 657 supported days.

### Tooling
- SDK constraint raised to `>=3.8.0 <4.0.0`; `lints` 3.0.0 → 6.1.0; `test` → 1.33.0.
- Version 1.0.0 → 1.1.0.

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
