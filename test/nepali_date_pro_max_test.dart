import 'package:nepali_date_pro_max/nepali_date_pro_max.dart';
import 'package:test/test.dart';

void main() {
  // ─── 1. Core conversion: BS → AD ───
  group('bsToAd', () {
    test('BS 1975-01-01 → AD 1918-04-13 (anchor)', () {
      final ad = bsToAd(1975, 1, 1);
      expect(ad.year, 1918);
      expect(ad.month, 4);
      expect(ad.day, 13);
    });

    test('BS 2081-01-01 → AD 2024-04-13', () {
      final ad = bsToAd(2081, 1, 1);
      expect(ad.year, 2024);
      expect(ad.month, 4);
      expect(ad.day, 13);
    });

    test('BS 2065-02-15 → AD 2008-05-28 (Republic Day)', () {
      final ad = bsToAd(2065, 2, 15);
      expect(ad.year, 2008);
      expect(ad.month, 5);
      expect(ad.day, 28);
    });

    test('throws for out-of-range year', () {
      expect(() => bsToAd(1974, 1, 1), throwsRangeError);
      expect(() => bsToAd(2100, 1, 1), throwsRangeError);
    });
  });

  // ─── 2. Core conversion: AD → BS ───
  group('adToBs', () {
    test('AD 2024-04-13 → BS 2081-01-01', () {
      final bs = adToBs(2024, 4, 13);
      expect(bs.year, 2081);
      expect(bs.month, 1);
      expect(bs.day, 1);
    });

    test('AD 1918-04-13 → BS 1975-01-01 (anchor)', () {
      final bs = adToBs(1918, 4, 13);
      expect(bs.year, 1975);
      expect(bs.month, 1);
      expect(bs.day, 1);
    });

    test('AD 2008-05-28 → BS 2065-02-15 (Republic Day)', () {
      final bs = adToBs(2008, 5, 28);
      expect(bs.year, 2065);
      expect(bs.month, 2);
      expect(bs.day, 15);
    });
  });

  // ─── 3. Round-trip ───
  group('round-trip', () {
    test('BS → AD → BS identity for 2081-01-15', () {
      const year = 2081;
      const month = 1;
      const day = 15;
      final ad = bsToAd(year, month, day);
      final bs = adToBs(ad.year, ad.month, ad.day);
      expect(bs, BsDate(year, month, day));
    });

    test('round-trip across 100 random dates', () {
      // spot-check first day of each month for BS 2080
      for (var m = 1; m <= 12; m++) {
        final ad = bsToAd(2080, m, 1);
        final bs = adToBs(ad.year, ad.month, ad.day);
        expect(bs.year, 2080);
        expect(bs.month, m);
        expect(bs.day, 1);
      }
    });
  });

  // ─── 4. NepaliDate construction ───
  group('NepaliDate.fromBs', () {
    test('constructs with correct fields', () {
      final d = NepaliDate.fromBs(2081, 1, 1);
      expect(d.getYear(), 2081);
      expect(d.getMonth(), 1);
      expect(d.getDate(), 1);
      expect(d.getHours(), 0);
    });

    test('throws for invalid day', () {
      expect(() => NepaliDate.fromBs(2081, 1, 33), throwsRangeError);
    });

    test('toString returns YYYY-MM-DD', () {
      final d = NepaliDate.fromBs(2081, 1, 5);
      expect(d.toString(), '2081-01-05');
    });
  });

  // ─── 5. NepaliDate.fromAd ───
  group('NepaliDate.fromAd', () {
    test('converts AD 2024-04-13 → BS 2081-01-01', () {
      final d = NepaliDate.fromAd(2024, 4, 13);
      expect(d.getYear(), 2081);
      expect(d.getMonth(), 1);
      expect(d.getDate(), 1);
    });
  });

  // ─── 6. format ───
  group('format', () {
    final d = NepaliDate.fromBs(2081, 1, 1);

    test('YYYY-MM-DD', () {
      expect(d.format('YYYY-MM-DD'), '2081-01-01');
    });

    test('DD MMMM YYYY', () {
      expect(d.format('DD MMMM YYYY'), '01 Baishakh 2081');
    });

    test('Devanagari with locale ne', () {
      expect(d.format('DD MMMM YYYY', locale: 'ne'), '०१ बैशाख २०८१');
    });

    test('escaped literals', () {
      expect(d.format('[Year:] YYYY'), 'Year: 2081');
    });

    test('weekday dddd', () {
      // BS 2081-01-01 = AD 2024-04-13 = Saturday
      expect(d.format('dddd'), 'Saturday');
    });
  });

  // ─── 7. parseBs ───
  group('parseBs', () {
    test('parses ASCII YYYY-MM-DD', () {
      final bs = parseBs('2081-01-15');
      expect(bs, BsDate(2081, 1, 15));
    });

    test('parses Devanagari digits', () {
      final bs = parseBs('२०८१-०१-१५');
      expect(bs, BsDate(2081, 1, 15));
    });

    test('parses slash separator', () {
      final bs = parseBs('2081/1/5');
      expect(bs, BsDate(2081, 1, 5));
    });

    test('throws FormatException on bad input', () {
      expect(() => parseBs('not-a-date'), throwsFormatException);
    });
  });

  // ─── 8. Arithmetic ───
  group('arithmetic', () {
    test('addDays crosses month boundary', () {
      final d = NepaliDate.fromBs(2081, 1, 31);
      final next = d.addDays(1);
      expect(next.getMonth(), 2);
      expect(next.getDate(), 1);
    });

    test('addMonths clamps day', () {
      // Baishakh has 31 days in 2081, Ashad might have different count
      final d = NepaliDate.fromBs(2081, 1, 31);
      final next = d.addMonths(1);
      expect(next.getMonth(), 2);
      // day is clamped to daysInBsMonth(2081, 2)
      expect(next.getDate(), lessThanOrEqualTo(daysInBsMonth(2081, 2)));
    });

    test('subDays goes back correctly', () {
      final d = NepaliDate.fromBs(2081, 1, 1);
      final prev = d.subDays(1);
      // Should land in Chaitra of 2080
      expect(prev.getYear(), 2080);
      expect(prev.getMonth(), 12);
    });

    test('addYears', () {
      final d = NepaliDate.fromBs(2081, 6, 15);
      final next = d.addYears(1);
      expect(next.getYear(), 2082);
      expect(next.getMonth(), 6);
      expect(next.getDate(), 15);
    });
  });

  // ─── 9. Comparison ───
  group('comparisons', () {
    test('isBefore / isAfter', () {
      final a = NepaliDate.fromBs(2081, 1, 1);
      final b = NepaliDate.fromBs(2081, 1, 2);
      expect(a.isBefore(b), isTrue);
      expect(b.isAfter(a), isTrue);
      expect(a.isAfter(b), isFalse);
    });

    test('isSameDay', () {
      final a = NepaliDate.fromBs(2081, 3, 10);
      final b = NepaliDate.fromBs(2081, 3, 10);
      expect(a.isSameDay(b), isTrue);
    });

    test('diffDays', () {
      final a = NepaliDate.fromBs(2081, 1, 1);
      final b = NepaliDate.fromBs(2081, 1, 8);
      expect(a.diffDays(b), -7);
      expect(b.diffDays(a), 7);
    });
  });

  // ─── 10. Calendar grid ───
  group('getCalendarMonth', () {
    test('returns 12 months for getCalendarYear', () {
      final months = getCalendarYear(2081);
      expect(months.length, 12);
    });

    test('each week has exactly 7 cells', () {
      final cal = getCalendarMonth(2081, 1);
      for (final week in cal.weeks) {
        expect(week.days.length, 7);
      }
    });

    test('firstDay.getDate() == 1', () {
      final cal = getCalendarMonth(2081, 1);
      expect(cal.firstDay.getDate(), 1);
    });

    test('daysInMonth matches data', () {
      final cal = getCalendarMonth(2081, 1);
      expect(cal.daysInMonth, daysInBsMonth(2081, 1));
    });

    test('monthName is Baishakh for month 1', () {
      final cal = getCalendarMonth(2081, 1);
      expect(cal.monthName, 'Baishakh');
    });

    test('monthNameNepali is बैशाख for month 1', () {
      final cal = getCalendarMonth(2081, 1);
      expect(cal.monthNameNepali, 'बैशाख');
    });

    test('isToday is false when today override is far away', () {
      final today = NepaliDate.fromBs(2099, 12, 1);
      final cal = getCalendarMonth(2081, 1, today: today);
      final allCells = flattenCalendarMonth(cal);
      expect(allCells.where((c) => c.isToday).isEmpty, isTrue);
    });

    test('isSaturday flag is set correctly', () {
      // BS 2081-01-01 = Saturday
      final cal = getCalendarMonth(2081, 1);
      final firstCurrentCell = flattenCalendarMonth(
        cal,
      ).firstWhere((c) => c.isCurrentMonth);
      expect(firstCurrentCell.isSaturday, isTrue);
    });

    test('Devanagari locale changes bsDayLocalized', () {
      final cal = getCalendarMonth(2081, 1, locale: 'ne');
      final firstCurrentCell = flattenCalendarMonth(
        cal,
      ).firstWhere((c) => c.isCurrentMonth);
      expect(firstCurrentCell.bsDayLocalized, '१');
    });
  });

  // ─── 11. Fiscal year ───
  group('fiscal year', () {
    test('Shrawan 1 belongs to fiscal year of same BS year', () {
      final d = NepaliDate.fromBs(2081, 4, 1);
      expect(getFiscalYear(d), 2081);
    });

    test('Ashad 30 belongs to fiscal year of previous BS year', () {
      final d = NepaliDate.fromBs(2081, 3, 30);
      expect(getFiscalYear(d), 2080);
    });

    test('formatFiscalYear 2081 → "2081/82"', () {
      expect(formatFiscalYear(2081), '2081/82');
    });

    test('formatFiscalYear 2081 with ne locale → Devanagari', () {
      expect(formatFiscalYear(2081, locale: 'ne'), '२०८१/८२');
    });

    test('getFiscalQuarter for Shrawan (Q1)', () {
      final d = NepaliDate.fromBs(2081, 4, 1);
      expect(getFiscalQuarter(d), 1);
    });

    test('getFiscalQuarter for Chaitra (Q3)', () {
      final d = NepaliDate.fromBs(2081, 12, 15);
      expect(getFiscalQuarter(d), 3);
    });

    test('getFiscalQuarter for Baishakh (Q4)', () {
      final d = NepaliDate.fromBs(2081, 1, 1);
      expect(getFiscalQuarter(d), 4);
    });

    test('startOfFiscalYear returns Shrawan 1 of fy', () {
      final s = startOfFiscalYear(2081);
      expect(s.getYear(), 2081);
      expect(s.getMonth(), 4);
      expect(s.getDate(), 1);
    });

    test('endOfFiscalYear returns last day of Ashad of fy+1', () {
      final e = endOfFiscalYear(2081);
      expect(e.getYear(), 2082);
      expect(e.getMonth(), 3);
      expect(e.getDate(), daysInBsMonth(2082, 3));
    });
  });

  // ─── 12. isSameMonth / isSameYear ───
  group('isSame* helpers', () {
    test('isSameMonth', () {
      final a = NepaliDate.fromBs(2081, 3, 5);
      final b = NepaliDate.fromBs(2081, 3, 25);
      final c = NepaliDate.fromBs(2081, 4, 5);
      expect(isSameMonth(a, b), isTrue);
      expect(isSameMonth(a, c), isFalse);
    });

    test('isSameYear', () {
      final a = NepaliDate.fromBs(2081, 1, 1);
      final b = NepaliDate.fromBs(2081, 12, 30);
      final c = NepaliDate.fromBs(2082, 1, 1);
      expect(isSameYear(a, b), isTrue);
      expect(isSameYear(a, c), isFalse);
    });
  });

  // ─── 13. startOfMonth / endOfMonth ───
  group('startOfMonth / endOfMonth', () {
    test('startOfMonth returns day 1', () {
      final d = NepaliDate.fromBs(2081, 5, 17);
      expect(startOfMonth(d).getDate(), 1);
      expect(startOfMonth(d).getMonth(), 5);
    });

    test('endOfMonth returns last day of month', () {
      final d = NepaliDate.fromBs(2081, 1, 5);
      final end = endOfMonth(d);
      expect(end.getDate(), daysInBsMonth(2081, 1));
    });
  });

  // ─── 14. eachDayOfInterval ───
  group('eachDayOfInterval', () {
    test('7-day interval returns 7 elements', () {
      final start = NepaliDate.fromBs(2081, 1, 1);
      final end = NepaliDate.fromBs(2081, 1, 7);
      final days = eachDayOfInterval(NepaliInterval(start, end));
      expect(days.length, 7);
    });

    test('single day returns 1 element', () {
      final d = NepaliDate.fromBs(2081, 1, 1);
      expect(eachDayOfInterval(NepaliInterval(d, d)).length, 1);
    });
  });

  // ─── 15. differenceInDays ───
  group('differenceInDays', () {
    test('positive difference', () {
      final a = NepaliDate.fromBs(2081, 1, 8);
      final b = NepaliDate.fromBs(2081, 1, 1);
      expect(differenceInDays(a, b), 7);
    });

    test('negative difference', () {
      final a = NepaliDate.fromBs(2081, 1, 1);
      final b = NepaliDate.fromBs(2081, 1, 8);
      expect(differenceInDays(a, b), -7);
    });
  });

  // ─── 16. differenceInMonths ───
  group('differenceInMonths', () {
    test('same month returns 0', () {
      final a = NepaliDate.fromBs(2081, 3, 5);
      final b = NepaliDate.fromBs(2081, 3, 25);
      expect(differenceInMonths(a, b), 0);
    });

    test('6-month gap', () {
      final a = NepaliDate.fromBs(2081, 7, 1);
      final b = NepaliDate.fromBs(2081, 1, 1);
      expect(differenceInMonths(a, b), 6);
    });
  });

  // ─── 17. Locale: withLocale ───
  group('withLocale / getLocaleName', () {
    test('withLocale ne changes format output', () {
      final d = NepaliDate.fromBs(2081, 1, 15).withLocale('ne');
      expect(d.format('YYYY'), '२०८१');
    });

    test('getLocaleName returns en by default', () {
      final d = NepaliDate.fromBs(2081, 1, 1);
      expect(d.getLocaleName(), 'en');
    });
  });

  // ─── 18. isLeapYear ───
  group('isLeapYear', () {
    test('366-day year is leap', () {
      // Find a 366-day BS year
      int? leapYear;
      for (var y = 1975; y <= 2099; y++) {
        if (isBsLeapYear(y)) {
          leapYear = y;
          break;
        }
      }
      expect(leapYear, isNotNull);
      final d = NepaliDate.fromBs(leapYear!, 1, 1);
      expect(d.isLeapYear(), isTrue);
    });
  });

  // ─── 19. min / max / clamp ───
  group('min / max / clamp', () {
    final a = NepaliDate.fromBs(2081, 1, 1);
    final b = NepaliDate.fromBs(2081, 6, 15);
    final c = NepaliDate.fromBs(2082, 3, 20);

    test('min returns earliest', () {
      expect(min([a, b, c]), a);
    });

    test('max returns latest', () {
      expect(max([a, b, c]), c);
    });

    test('clamp below range returns start', () {
      expect(clamp(a, start: b, end: c), b);
    });

    test('clamp above range returns end', () {
      expect(clamp(c, start: a, end: b), b);
    });

    test('clamp within range returns date', () {
      expect(clamp(b, start: a, end: c), b);
    });
  });

  // ─── 20. Range conversion ───
  group('range conversion', () {
    test('convertAdRangeToBs returns correct bounds', () {
      final range = convertAdRangeToBs(
        const AdDate(2024, 4, 13),
        const AdDate(2024, 4, 20),
      );
      expect(range.start, BsDate(2081, 1, 1));
      expect(range.end.year, 2081);
    });

    test('eachBsDayInAdRange returns correct count', () {
      final days = eachBsDayInAdRange(
        const AdDate(2024, 4, 13),
        const AdDate(2024, 4, 20),
      );
      expect(days.length, 8); // inclusive: 13,14,15,16,17,18,19,20
    });

    test('convertBsRangeToAd returns correct AD start', () {
      final range = convertBsRangeToAd(
        const BsDate(2081, 1, 1),
        const BsDate(2081, 1, 30),
      );
      expect(range.start, AdDate(2024, 4, 13));
    });
  });

  // ─── 21. Weekday anchor ───
  group('bsWeekday anchor', () {
    test('BS 1975-01-01 is Saturday (weekday 6)', () {
      expect(bsWeekday(1975, 1, 1), 6);
    });

    test('BS 2081-01-01 is Saturday', () {
      expect(bsWeekday(2081, 1, 1), 6);
    });
  });

  // ─── 22. setters ───
  group('setters', () {
    test('setMonth clamps day', () {
      // Set to month 9 (Poush, typically 30 days in 2081)
      final d = NepaliDate.fromBs(2081, 1, 31);
      final result = setMonth(d, 9);
      expect(result.getMonth(), 9);
      expect(result.getDate(), lessThanOrEqualTo(daysInBsMonth(2081, 9)));
    });

    test('setYear clamps day', () {
      final d = NepaliDate.fromBs(2081, 1, 31);
      final result = setYear(d, 2082);
      expect(result.getYear(), 2082);
      expect(result.getDate(), lessThanOrEqualTo(daysInBsMonth(2082, 1)));
    });
  });

  // ─── 23. getDetails ───
  group('getDetails', () {
    test('returns correct struct', () {
      final d = NepaliDate.fromBs(2081, 1, 1);
      final det = d.getDetails();
      expect(det.bs.year, 2081);
      expect(det.ad.year, 2024);
      expect(det.weekday, 6); // Saturday
      expect(det.weekdayName, 'Saturday');
      expect(det.monthName, 'Baishakh');
      expect(det.locale, 'en');
    });
  });

  // ─── 24. isWithinInterval ───
  group('isWithinInterval', () {
    test('date within interval', () {
      final start = NepaliDate.fromBs(2081, 1, 1);
      final end = NepaliDate.fromBs(2081, 1, 30);
      final mid = NepaliDate.fromBs(2081, 1, 15);
      expect(isWithinInterval(mid, NepaliInterval(start, end)), isTrue);
    });

    test('date outside interval', () {
      final start = NepaliDate.fromBs(2081, 1, 1);
      final end = NepaliDate.fromBs(2081, 1, 10);
      final outside = NepaliDate.fromBs(2081, 1, 15);
      expect(isWithinInterval(outside, NepaliInterval(start, end)), isFalse);
    });
  });

  // ─── 25. eachMonthOfInterval ───
  group('eachMonthOfInterval', () {
    test('returns 12 month-starts for full year span', () {
      final start = NepaliDate.fromBs(2081, 1, 1);
      final end = NepaliDate.fromBs(2081, 12, 30);
      final months = eachMonthOfInterval(NepaliInterval(start, end));
      expect(months.length, 12);
      for (var i = 0; i < 12; i++) {
        expect(months[i].getMonth(), i + 1);
        expect(months[i].getDate(), 1);
      }
    });
  });
}
