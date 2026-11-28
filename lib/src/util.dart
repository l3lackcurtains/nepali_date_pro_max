/// Aggregate utilities — `min`, `max`, `clamp`, `closestTo`, `closestIndexTo`.
library;

import 'nepali_date.dart';

/// Earliest of the given [NepaliDate]s. Returns null for an empty list.
NepaliDate? min(List<NepaliDate> dates) {
  if (dates.isEmpty) return null;
  var best = dates.first;
  for (var i = 1; i < dates.length; i++) {
    if (dates[i].isBefore(best)) best = dates[i];
  }
  return best;
}

/// Latest of the given [NepaliDate]s. Returns null for an empty list.
NepaliDate? max(List<NepaliDate> dates) {
  if (dates.isEmpty) return null;
  var best = dates.first;
  for (var i = 1; i < dates.length; i++) {
    if (dates[i].isAfter(best)) best = dates[i];
  }
  return best;
}

/// Clamp [date] to the inclusive `[start, end]` interval.
///
/// Returns [interval].start if `date < start`, [interval].end if `date > end`,
/// otherwise [date].
NepaliDate clamp(
  NepaliDate date, {
  required NepaliDate start,
  required NepaliDate end,
}) {
  if (start.isAfter(end)) {
    throw RangeError('clamp: interval start is after end');
  }
  if (date.isBefore(start)) return start;
  if (date.isAfter(end)) return end;
  return date;
}

/// Returns the date in [candidates] closest to [target]. Null if empty.
NepaliDate? closestTo(NepaliDate target, List<NepaliDate> candidates) {
  final idx = closestIndexTo(target, candidates);
  return idx == null ? null : candidates[idx];
}

/// Returns the index of the closest date in [candidates]. Null if empty.
int? closestIndexTo(NepaliDate target, List<NepaliDate> candidates) {
  if (candidates.isEmpty) return null;
  var bestIdx = 0;
  var bestDiff = target.diffDays(candidates.first).abs();
  for (var i = 1; i < candidates.length; i++) {
    final diff = target.diffDays(candidates[i]).abs();
    if (diff < bestDiff) {
      bestDiff = diff;
      bestIdx = i;
    }
  }
  return bestIdx;
}

/// True if [date] is a valid [NepaliDate] instance.
bool isValid(Object? date) => date is NepaliDate;
