// Regression tests for bugs found while auditing `nepali_date_pro_max`.
//
// Every test in this file failed (or did not compile) before the
// corresponding fix landed.
import 'package:nepali_date_pro_max/nepali_date_pro_max.dart';
import 'package:test/test.dart';

void main() {
  // ─── BUG: `NepaliDate.setGlobalLocale` recursed into itself ───────────────
  group('NepaliDate.setGlobalLocale', () {
    tearDown(() => setGlobalLocale('en'));

    test('sets the global locale instead of recursing infinitely', () {
      // Before the fix this threw a StackOverflowError: the static method
      // shadowed the top-level `setGlobalLocale()` from `locale.dart`.
      NepaliDate.setGlobalLocale('ne');
      expect(NepaliDate.getGlobalLocaleName(), 'ne');
      expect(getGlobalLocale(), 'ne');
    });

    test('affects instances without a pinned locale', () {
      NepaliDate.setGlobalLocale('ne');
      final d = NepaliDate.fromBs(2081, 1, 1);
      expect(d.getLocaleName(), 'ne');
      expect(d.format('YYYY'), '२०८१');
    });

    test('does not affect instances with a pinned locale', () {
      NepaliDate.setGlobalLocale('ne');
      final d = NepaliDate.fromBs(2081, 1, 1).withLocale('en');
      expect(d.getLocaleName(), 'en');
      expect(d.format('YYYY'), '2081');
    });

    test('throws RangeError for an unknown locale', () {
      expect(() => NepaliDate.setGlobalLocale('zz'), throwsRangeError);
    });
  });

  // ─── BUG: `bsFromDayOfYear` returned an unnameable private type ──────────
  group('bsFromDayOfYear', () {
    test('returns a public, nameable MonthDay value', () {
      // Before the fix the return type was the private `_MonthDay`, so
      // consumers could not even name it — `library_private_types_in_public_api`.
      const MonthDay md = MonthDay(1, 1);
      final result = bsFromDayOfYear(2081, 1);
      expect(result, isA<MonthDay>());
      expect(result.month, md.month);
      expect(result.day, md.day);
      expect(result, const MonthDay(1, 1));
      expect(result.hashCode, const MonthDay(1, 1).hashCode);
      expect(result.toString(), 'MonthDay(1, 1)');
    });

    test('resolves the last day of a 366-day year', () {
      final result = bsFromDayOfYear(1976, 366);
      expect(result.month, 12);
      expect(result.day, daysInBsMonth(1976, 12));
    });

    test('round-trips against bsDayOfYear for every day of 2081', () {
      for (var doy = 1; doy <= daysInBsYear(2081); doy++) {
        final md = bsFromDayOfYear(2081, doy);
        expect(bsDayOfYear(2081, md.month, md.day), doy);
      }
    });

    test('rejects an out-of-range dayOfYear', () {
      expect(() => bsFromDayOfYear(2080, 0), throwsRangeError);
      expect(() => bsFromDayOfYear(2080, 400), throwsRangeError);
    });
  });

  // ─── BUG: `bsDayOfYear` silently accepted an invalid month/day ───────────
  group('bsDayOfYear validation', () {
    test('throws RangeError for an invalid month', () {
      expect(() => bsDayOfYear(2081, 13, 5), throwsRangeError);
      expect(() => bsDayOfYear(2081, 0, 5), throwsRangeError);
    });

    test('throws RangeError for an invalid day', () {
      expect(() => bsDayOfYear(2081, 1, 40), throwsRangeError);
      expect(() => bsDayOfYear(2081, 1, 0), throwsRangeError);
    });

    test('throws RangeError for an out-of-range year', () {
      expect(() => bsDayOfYear(1974, 1, 1), throwsRangeError);
      expect(() => bsDayOfYear(2100, 1, 1), throwsRangeError);
    });

    test('still returns the correct value for valid input', () {
      expect(bsDayOfYear(2081, 1, 1), 1);
      expect(bsDayOfYear(2081, 1, 31), 31);
      expect(bsDayOfYear(2081, 12, daysInBsMonth(2081, 12)), 366);
    });
  });

  // ─── BUG: calendar grids threw at the edges of the supported range ───────
  group('calendar grid at range boundaries', () {
    test('getCalendarMonth(1975, 1) does not throw', () {
      // Before the fix the leading padding cells fell before AD 1918-04-13
      // and `addDays` threw a RangeError.
      final cal = getCalendarMonth(1975, 1);
      expect(cal.weeks.length, greaterThan(0));
      for (final week in cal.weeks) {
        expect(week.days.length, 7);
      }
      final cells = flattenCalendarMonth(cal);
      expect(cells.where((c) => c.isCurrentMonth).length, 31);
      // The out-of-range leading slots degrade to empty cells.
      expect(cells.first.bs.year, 0);
    });

    test('getCalendarMonth(2099, 12) does not throw', () {
      final cal = getCalendarMonth(2099, 12);
      for (final week in cal.weeks) {
        expect(week.days.length, 7);
      }
      final cells = flattenCalendarMonth(cal);
      expect(
        cells.where((c) => c.isCurrentMonth).length,
        daysInBsMonth(2099, 12),
      );
      expect(cells.last.bs.year, 0);
    });

    test('every month of every supported year builds a rectangular grid', () {
      for (var y = kFirstBsYear; y <= kLastBsYear; y++) {
        for (var m = 1; m <= 12; m++) {
          final cal = getCalendarMonth(y, m);
          final cells = flattenCalendarMonth(cal);
          expect(cells.length % 7, 0, reason: '$y-$m');
          expect(
            cells.where((c) => c.isCurrentMonth).length,
            daysInBsMonth(y, m),
            reason: '$y-$m',
          );
        }
      }
    });
  });

  // ─── `eachDayOfInterval` counts elapsed whole days (date-fns semantics) ────
  group('eachDayOfInterval counts elapsed whole days', () {
    test('a single calendar day yields one entry even with times attached', () {
      final start = NepaliDate.fromBs(2081, 1, 1, hour: 0);
      final end = NepaliDate.fromBs(2081, 1, 1, hour: 23);
      final days = eachDayOfInterval(NepaliInterval(start, end));
      expect(days.length, 1);
      expect(days.first.getDate(), 1);
    });

    test('midnight-to-midnight intervals are unchanged', () {
      final start = NepaliDate.fromBs(2081, 1, 1);
      final end = NepaliDate.fromBs(2081, 1, 7);
      expect(eachDayOfInterval(NepaliInterval(start, end)).length, 7);
    });

    test('spans every calendar day it touches', () {
      final start = NepaliDate.fromBs(2081, 1, 1, hour: 6);
      final end = NepaliDate.fromBs(2081, 1, 3, hour: 6);
      final days = eachDayOfInterval(NepaliInterval(start, end));
      expect(days.length, 3);
      expect(days.map((d) => d.getDate()).toList(), [1, 2, 3]);
    });

    test('a sub-day gap across midnight yields a single entry', () {
      // date-fns semantics: the start timestamp advances one whole day at a
      // time, so 23:00 → 01:00 (two hours) produces one entry, not two.
      final start = NepaliDate.fromBs(2081, 1, 1, hour: 23);
      final end = NepaliDate.fromBs(2081, 1, 2, hour: 1);
      final days = eachDayOfInterval(NepaliInterval(start, end));
      expect(days.length, 1);
      expect(days.first.getDate(), 1);
    });
  });

  // ─── BUG: `formatRelative` ignored the requested locale in the fallback ──
  group('formatRelative honours the locale argument', () {
    test('falls back to a locale-localised ISO date', () {
      final old = NepaliDate.fromBs(2000, 1, 1);
      final base = NepaliDate.fromBs(2001, 1, 1);
      expect(formatRelative(old, base: base, locale: 'ne'), '२०००-०१-०१');
      expect(formatRelative(old, base: base, locale: 'en'), '2000-01-01');
    });

    test('uses the date\'s own pinned locale when none is requested', () {
      final old = NepaliDate.fromBs(2000, 1, 1).withLocale('ne');
      final base = NepaliDate.fromBs(2001, 1, 1);
      expect(formatRelative(old, base: base), '२०००-०१-०१');
    });
  });

  // ─── `formatDistance` rounds whole units (matches the TS sibling) ───────
  group('formatDistance rounds whole units', () {
    final base = NepaliDate.fromBs(2081, 1, 1);

    test('23h30m rounds up to "about 1 day"', () {
      final other = base.addHours(23).addMinutes(30);
      expect(formatDistance(other, base), 'about 1 day');
    });

    test('91 minutes rounds up to "about 2 hours"', () {
      final other = base.addHours(1).addMinutes(31);
      expect(formatDistance(other, base), 'about 2 hours');
    });

    test('44 minutes stays "44 minutes"', () {
      final other = base.addMinutes(44);
      expect(formatDistance(other, base), '44 minutes');
    });

    test('29.5 days rounds up to "about 1 month"', () {
      final other = base.addDays(29).addHours(12);
      expect(formatDistance(other, base), 'about 1 month');
    });

    test('29 days stays "29 days"', () {
      final other = base.addDays(29);
      expect(formatDistance(other, base), '29 days');
    });

    test('plain durations are still correct', () {
      expect(formatDistance(base.addDays(7), base), '7 days');
      expect(formatDistance(base.addDays(7), base, locale: 'ne'), '७ दिन');
      expect(formatDistance(base, base), 'less than a minute');
    });
  });

  // ─── BUG: invalid Gregorian dates were silently rolled over ──────────────
  group('invalid AD dates are rejected', () {
    test('eachBsDayInAdRange throws RangeError', () {
      expect(
        () => eachBsDayInAdRange(
          const AdDate(2024, 2, 30),
          const AdDate(2024, 3, 1),
        ),
        throwsRangeError,
      );
    });

    test('formatAd throws RangeError', () {
      expect(
        () => formatAd(const AdDate(2024, 2, 30), 'YYYY-MM-DD'),
        throwsRangeError,
      );
    });
  });

  // ─── Calendar invariants (guard for the whole BS 1975–2099 table) ───────
  group('calendar data invariants', () {
    test('every BS year has 365 or 366 days', () {
      for (var y = kFirstBsYear; y <= kLastBsYear; y++) {
        final total = daysInBsYear(y);
        expect(total == 365 || total == 366, isTrue, reason: '$y');
        var sum = 0;
        for (var m = 1; m <= 12; m++) {
          final dim = daysInBsMonth(y, m);
          expect(dim, inInclusiveRange(29, 32), reason: '$y-$m');
          sum += dim;
        }
        expect(sum, total, reason: '$y');
      }
    });

    test('the anchor is AD 1918-04-13, a Saturday', () {
      final anchor = DateTime.utc(kAnchorAdYear, kAnchorAdMonth, kAnchorAdDay);
      expect(anchor.weekday, DateTime.saturday);
      expect(anchor.weekday, kAnchorWeekday);
      expect(bsToAd(1975, 1, 1), const AdDate(1918, 4, 13));
    });

    test('BS → AD → BS round-trips for every supported day', () {
      for (var y = kFirstBsYear; y <= kLastBsYear; y++) {
        for (var m = 1; m <= 12; m++) {
          final dim = daysInBsMonth(y, m);
          for (var d = 1; d <= dim; d++) {
            final ad = bsToAd(y, m, d);
            expect(adToBs(ad.year, ad.month, ad.day), BsDate(y, m, d));
          }
        }
      }
    });

    test('consecutive BS days map to consecutive AD days', () {
      // The day before the anchor, so the very first supported BS day is
      // compared against its predecessor too.
      var previous = DateTime.utc(1918, 4, 12);
      for (var y = kFirstBsYear; y <= kLastBsYear; y++) {
        for (var m = 1; m <= 12; m++) {
          final dim = daysInBsMonth(y, m);
          for (var d = 1; d <= dim; d++) {
            final ad = bsToAd(y, m, d);
            final current = DateTime.utc(ad.year, ad.month, ad.day);
            expect(current.difference(previous).inDays, 1, reason: '$y-$m-$d');
            previous = current;
          }
        }
      }
    });

    test('known reference dates hold', () {
      expect(bsToAd(2081, 1, 1), const AdDate(2024, 4, 13)); // New Year
      expect(bsToAd(2065, 2, 15), const AdDate(2008, 5, 28)); // Republic Day
      expect(bsToAd(2072, 6, 3), const AdDate(2015, 9, 20)); // Constitution Day
      expect(bsToAd(2081, 4, 1), const AdDate(2024, 7, 16)); // FY start
      expect(bsToAd(2081, 10, 15), const AdDate(2025, 1, 28)); // Magh 15
    });
  });

  // ─── Timezone independence ──────────────────────────────────────────────
  group('timezone independence', () {
    test('fromDateTime gives the same BS date for UTC and local input', () {
      final instant = DateTime.utc(2024, 4, 12, 18, 30);
      final fromUtc = NepaliDate.fromDateTime(instant);
      final fromLocal = NepaliDate.fromDateTime(instant.toLocal());
      expect(fromUtc.isSameDay(fromLocal), isTrue);
      expect(fromUtc.getYear(), 2081);
      expect(fromUtc.getMonth(), 1);
      expect(fromUtc.getDate(), 1);
    });

    test('toDateTimeUtc round-trips the original instant', () {
      final instant = DateTime.utc(2024, 4, 12, 18, 30);
      final d = NepaliDate.fromDateTime(instant);
      expect(d.toDateTimeUtc().isAtSameMomentAs(instant), isTrue);
    });

    test('Nepal Time offset is +05:45', () {
      expect(kNptOffsetMs, (5 * 60 + 45) * 60 * 1000);
    });
  });

  // ─── Doc-accuracy pins ──────────────────────────────────────────────────
  group('documented examples', () {
    test('getCalendarMonth(2081, 1) produces 6 weeks of 7 cells', () {
      final cal = getCalendarMonth(2081, 1);
      expect(cal.weeks.length, 6);
      expect(cal.weeks[0].days.length, 7);
    });

    test('convertAdRangeToBs matches its documented output', () {
      final r = convertAdRangeToBs(
        const AdDate(2024, 1, 1),
        const AdDate(2024, 12, 31),
      );
      expect(r.start, const BsDate(2080, 9, 16));
      expect(r.end, const BsDate(2081, 9, 16));
    });

    test('eachDayOfInterval matches its documented output', () {
      final days = eachDayOfInterval(
        NepaliInterval(
          NepaliDate.fromBs(2081, 1, 1),
          NepaliDate.fromBs(2081, 1, 7),
        ),
      ).map((d) => d.toString()).toList();
      expect(days.first, '2081-01-01');
      expect(days.last, '2081-01-07');
      expect(days.length, 7);
    });
  });

  // ═══════════════════════════════════════════════════════════════════════
  // 2026-27 sync round — parity with the TypeScript sibling
  // `nepali-date-pro-max` (npm). Every expectation below mirrors the
  // sibling's `test/regressions.test.ts` so both ports stay identical.
  // ═══════════════════════════════════════════════════════════════════════

  // ─── BS calendar data — 2084–2086 (committee corrections) ───────────────
  group('BS calendar data — 2084–2086 (committee corrections)', () {
    List<int> monthsOf(int year) =>
        List.generate(12, (i) => daysInBsMonth(year, i + 1));

    test('uses the corrected month lengths for 2084', () {
      expect(monthsOf(2084), [31, 31, 32, 31, 31, 30, 30, 30, 29, 30, 30, 30]);
    });

    test('uses the corrected month lengths for 2085 and 2086', () {
      expect(monthsOf(2085), [31, 32, 31, 32, 30, 31, 30, 30, 29, 30, 30, 30]);
      expect(monthsOf(2086), [30, 32, 31, 32, 31, 30, 30, 30, 29, 30, 30, 30]);
    });

    test('converts the reference dates of the upstream correction', () {
      // AD 2027-06-22 is Asar 8, 2084 (not Asar 7).
      expect(adToBs(2027, 6, 22), const BsDate(2084, 3, 8));
      // Baisakh 1, 2085 falls on AD 2028-04-13 (not 2028-04-14).
      expect(adToBs(2028, 4, 13), const BsDate(2085, 1, 1));
      // Magh 30, 2086 is AD 2030-02-12 (not 2030-02-13).
      expect(adToBs(2030, 2, 12), const BsDate(2086, 10, 30));
    });

    test('keeps the BS year boundaries of 2084–2086 correct', () {
      expect(bsToAd(2084, 1, 1), const AdDate(2027, 4, 14));
      expect(bsToAd(2085, 1, 1), const AdDate(2028, 4, 13));
      expect(bsToAd(2086, 1, 1), const AdDate(2029, 4, 14));
      // 2087 is unaffected — the corrected years have the same total length.
      expect(bsToAd(2087, 1, 1), const AdDate(2030, 4, 14));
    });

    test('still totals 365/366 days per year', () {
      expect(daysInBsYear(2084), 365);
      expect(daysInBsYear(2085), 366);
      expect(daysInBsYear(2086), 365);
    });
  });

  // ─── BS calendar data — pre-2000 corrections ────────────────────────────
  group('BS calendar data — pre-2000 corrections', () {
    test('uses the correct Falgun/Chaitra lengths for 1981', () {
      expect(daysInBsMonth(1981, 11), 30);
      expect(daysInBsMonth(1981, 12), 30);
      expect(bsToAd(1981, 12, 1), const AdDate(1925, 3, 14));
    });

    test('uses the correct Asar/Shrawan lengths for 1997', () {
      expect(daysInBsMonth(1997, 3), 32);
      expect(daysInBsMonth(1997, 4), 31);
      expect(bsToAd(1997, 4, 1), const AdDate(1940, 7, 16));
    });

    test('uses the correct Bhadra/Ashwin lengths for 1998', () {
      expect(daysInBsMonth(1998, 5), 31);
      expect(daysInBsMonth(1998, 6), 31);
      expect(bsToAd(1998, 6, 1), const AdDate(1941, 9, 16));
    });

    test('round-trips every day of the corrected years', () {
      for (final year in [1981, 1997, 1998, 2084, 2085, 2086]) {
        for (var month = 1; month <= 12; month++) {
          final dim = daysInBsMonth(year, month);
          for (var day = 1; day <= dim; day++) {
            final ad = bsToAd(year, month, day);
            expect(
              adToBs(ad.year, ad.month, ad.day),
              BsDate(year, month, day),
              reason: '$year-$month-$day',
            );
          }
        }
      }
    });

    test('keeps the year totals unchanged (365 days)', () {
      expect(daysInBsYear(1981), 365);
      expect(daysInBsYear(1997), 365);
      expect(daysInBsYear(1998), 365);
    });
  });

  // ─── diffDays truncates toward zero ─────────────────────────────────────
  group('diffDays truncates toward zero', () {
    test('reports 0 days for two times on the same calendar day', () {
      final late = NepaliDate.fromBs(2081, 1, 1, hour: 23);
      final early = NepaliDate.fromBs(2081, 1, 1, hour: 1);
      expect(late.diffDays(early), 0);
      expect(early.diffDays(late), 0);
    });

    test('reports 0 days for a 12-hour gap', () {
      final a = NepaliDate.fromBs(2081, 1, 1, hour: 0);
      final b = NepaliDate.fromBs(2081, 1, 1, hour: 12);
      expect(b.diffDays(a), 0);
    });

    test('keeps whole-day differences exact', () {
      final a = NepaliDate.fromBs(2081, 1, 1);
      final b = NepaliDate.fromBs(2081, 1, 8);
      expect(b.diffDays(a), 7);
      expect(a.diffDays(b), -7);
    });

    test('never returns -0', () {
      // Dart integers have no negative zero, but the values must be exactly 0.
      final a = NepaliDate.fromBs(2081, 1, 1, hour: 10);
      final b = NepaliDate.fromBs(2081, 1, 1, hour: 18);
      expect(a.diffDays(b), 0);
      expect(a.differenceInMonths(b), 0);
      expect(a.differenceInWeeks(b), 0);
      expect(a.differenceInYears(b), 0);
      final c = NepaliDate.fromBs(
        2081,
        1,
        1,
        hour: 10,
        second: 0,
        millisecond: 0,
      );
      final d = NepaliDate.fromBs(
        2081,
        1,
        1,
        hour: 10,
        second: 0,
        millisecond: 500,
      );
      expect(c.differenceInSeconds(d), 0);
      expect(c.differenceInHours(d), 0);
      // The standalone helpers must agree with the instance methods.
      expect(differenceInDays(a, b), 0);
      expect(differenceInWeeks(a, b), 0);
      expect(differenceInMonths(a, b), 0);
      expect(differenceInYears(a, b), 0);
      expect(differenceInSeconds(c, d), 0);
      expect(differenceInHours(c, d), 0);
      expect(differenceInMinutes(c, d), 0);
    });
  });

  // ─── standalone helpers keep the instance locale ─────────────────────────
  group('standalone helpers keep the instance locale', () {
    final d = NepaliDate.fromBs(2081, 1, 15).withLocale('ne');

    test('setters preserve the locale', () {
      expect(setYear(d, 2082).getLocaleName(), 'ne');
      expect(setMonth(d, 2).getLocaleName(), 'ne');
      expect(setDate(d, 2).getLocaleName(), 'ne');
      expect(setDay(d, 1).getLocaleName(), 'ne');
      expect(setDayOfYear(d, 5).getLocaleName(), 'ne');
      expect(setHours(d, 5).getLocaleName(), 'ne');
      expect(setMinutes(d, 5).getLocaleName(), 'ne');
      expect(setSeconds(d, 5).getLocaleName(), 'ne');
      expect(setMilliseconds(d, 5).getLocaleName(), 'ne');
    });

    test('day/week bounds preserve the locale', () {
      expect(startOfDay(d).getLocaleName(), 'ne');
      expect(endOfDay(d).getLocaleName(), 'ne');
      expect(startOfWeek(d).getLocaleName(), 'ne');
      expect(endOfWeek(d).getLocaleName(), 'ne');
    });

    test('the pinned locale survives the round-trip into Devanagari', () {
      expect(setYear(d, 2082).format('YYYY'), '२०८२');
      expect(startOfDay(d).format('YYYY'), '२०८१');
    });
  });

  // ─── standalone setDayOfYear validates its input ─────────────────────────
  group('standalone setDayOfYear validates its input', () {
    final d = NepaliDate.fromBs(2081, 1, 15);

    test('rejects a day-of-year outside the year', () {
      expect(() => setDayOfYear(d, 0), throwsRangeError);
      expect(() => setDayOfYear(d, 400), throwsRangeError);
    });

    test('rejects a negative day-of-year', () {
      expect(() => setDayOfYear(d, -1), throwsRangeError);
    });

    test('accepts a valid day-of-year', () {
      expect(setDayOfYear(d, 1).toBs(), const BsDate(2081, 1, 1));
    });
  });

  // ─── weekStartsOn is validated ───────────────────────────────────────────
  group('weekStartsOn is validated', () {
    final d = NepaliDate.fromBs(2081, 1, 15);

    test('rejects an out-of-range weekStartsOn', () {
      expect(() => d.startOfWeek(weekStartsOn: 7), throwsRangeError);
      expect(() => d.startOfWeek(weekStartsOn: -1), throwsRangeError);
      expect(() => startOfWeek(d, weekStartsOn: 7), throwsRangeError);
      expect(() => endOfWeek(d, weekStartsOn: 7), throwsRangeError);
      expect(() => d.setDay(1, weekStartsOn: 7), throwsRangeError);
      expect(() => setDay(d, 1, weekStartsOn: 7), throwsRangeError);
    });

    test('accepts every valid weekStartsOn', () {
      for (var w = 0; w <= 6; w++) {
        expect(d.startOfWeek(weekStartsOn: w).getDay(), w);
        expect(d.setDay(w, weekStartsOn: w).getDay(), w);
      }
    });
  });

  // ─── relative-time phrases ──────────────────────────────────────────────
  group('relative-time phrases', () {
    test('pluralises correctly in the English phrasebook', () {
      final en = getLocale('en');
      final s = en.relativeTime!;
      expect(s.inNDays(1), 'in 1 day');
      expect(s.inNDays(3), 'in 3 days');
      expect(s.nDaysAgo(1), '1 day ago');
      expect(s.nDaysAgo(3), '3 days ago');
    });

    test('the singular form is used for the "+/- 1 day" branches', () {
      // `formatRelative` maps ±1 day to "tomorrow"/"yesterday" before it
      // reaches the plural branches, so the singular phrasing is exercised
      // through the phrasebook itself.
      final en = getLocale('en').relativeTime!;
      expect(en.inNDays(1), 'in 1 day');
      expect(en.nDaysAgo(1), '1 day ago');
      final base = NepaliDate.fromBs(2081, 6, 15);
      expect(formatRelative(base.addDays(1), base: base), 'tomorrow');
      expect(formatRelative(base.addDays(-1), base: base), 'yesterday');
      expect(formatRelative(base.addDays(2), base: base), 'in 2 days');
      expect(formatRelative(base.addDays(-2), base: base), '2 days ago');
    });
  });

  // ─── formatRelative is relative to the given base ───────────────────────
  group('formatRelative is relative to the given base', () {
    final base = NepaliDate.fromBs(2081, 6, 15);

    test('describes yesterday/tomorrow relative to the base, not to now', () {
      expect(formatRelative(base.addDays(-1), base: base), 'yesterday');
      expect(formatRelative(base.addDays(1), base: base), 'tomorrow');
      expect(formatRelative(base, base: base), 'today');
      expect(formatRelative(base.addDays(3), base: base), 'in 3 days');
      expect(formatRelative(base.addDays(-3), base: base), '3 days ago');
    });

    test('does not depend on the wall clock', () {
      // The base is decades away from "now" — the phrases must still be
      // computed against the base.
      expect(formatRelative(base.addDays(-1), base: base), 'yesterday');
      expect(formatRelative(base.addDays(7), base: base), 'in 7 days');
      expect(formatRelative(base.addDays(-7), base: base), '7 days ago');
      // Beyond a week it falls back to an absolute date.
      expect(formatRelative(base.addDays(8), base: base), '2081-06-23');
      expect(formatRelative(base.addDays(-8), base: base), '2081-06-07');
    });
  });

  // ─── interval enumerators work at the supported-range boundaries ────────
  group('interval enumerators work at the supported-range boundaries', () {
    test('eachMonthOfInterval can end on the last supported month', () {
      final months = eachMonthOfInterval(
        NepaliInterval(
          NepaliDate.fromBs(2099, 1, 1),
          NepaliDate.fromBs(2099, 12, 1),
        ),
      );
      expect(months.length, 12);
      expect(months[11].getMonth(), 12);
      expect(months[11].getYear(), 2099);
    });

    test('eachWeekOfInterval can end on the last supported week', () {
      final weeks = eachWeekOfInterval(
        NepaliInterval(
          NepaliDate.fromBs(2099, 12, 1),
          NepaliDate.fromBs(2099, 12, 30),
        ),
      );
      expect(weeks.length, greaterThan(0));
      for (final w in weeks) {
        expect(w.getDay(), 0);
      }
    });

    test('eachWeekOfInterval can start in the first supported week', () {
      final weeks = eachWeekOfInterval(
        NepaliInterval(
          NepaliDate.fromBs(1975, 1, 1),
          NepaliDate.fromBs(1975, 1, 8),
        ),
      );
      expect(weeks.length, 1);
      expect(weeks.first.toString(), '1975-01-02');
    });

    test('eachWeekOfInterval yields nothing when no week-start exists', () {
      final weeks = eachWeekOfInterval(
        NepaliInterval(
          NepaliDate.fromBs(1975, 1, 1),
          NepaliDate.fromBs(1975, 1, 1),
        ),
      );
      expect(weeks, isEmpty);
    });

    test('eachBsMonthInAdRange can reach the last supported month', () {
      final months = eachBsMonthInAdRange(
        const AdDate(2043, 1, 1),
        const AdDate(2043, 4, 13),
      );
      expect(months.length, 4);
    });

    test('eachYearOfInterval can end on the last supported year', () {
      final years = eachYearOfInterval(
        NepaliInterval(
          NepaliDate.fromBs(2098, 5, 3),
          NepaliDate.fromBs(2099, 5, 3),
        ),
      );
      expect(years.length, 2);
      expect(years.last.toString(), '2099-01-01');
    });
  });
}
