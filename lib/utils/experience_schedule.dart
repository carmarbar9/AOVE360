class ExperienceTimeSlotOption {
  const ExperienceTimeSlotOption({
    required this.start,
    required this.end,
    required this.isAvailable,
  });

  final DateTime start;
  final DateTime end;
  final bool isAvailable;
}

class ExperienceSchedule {
  static const int slotStepMinutes = 15;

  static const List<({int startHour, int endHour})> visitingWindows = [
    (startHour: 9, endHour: 13),
    (startHour: 16, endHour: 20),
  ];

  static DateTime? firstSelectableDate({
    required DateTime firstDate,
    required DateTime lastDate,
    required int durationMinutes,
    required List<DateTime> existingDates,
    DateTime? now,
  }) {
    var date = firstDate;
    while (!date.isAfter(lastDate)) {
      if (timeSlotsForDate(
        date: date,
        durationMinutes: durationMinutes,
        existingDates: existingDates,
        now: now,
      ).any((slot) => slot.isAvailable)) {
        return date;
      }
      date = date.add(const Duration(days: 1));
    }

    return null;
  }

  static List<ExperienceTimeSlotOption> timeSlotsForDate({
    required DateTime date,
    required int durationMinutes,
    required List<DateTime> existingDates,
    DateTime? now,
  }) {
    final referenceNow = now ?? DateTime.now();
    final blockedRanges = _blockedRangesForDate(
      date: date,
      durationMinutes: durationMinutes,
      existingDates: existingDates,
    );
    final slots = <ExperienceTimeSlotOption>[];

    for (final window in visitingWindows) {
      final windowStart = DateTime(
        date.year,
        date.month,
        date.day,
        window.startHour,
      );
      final windowEnd = DateTime(
        date.year,
        date.month,
        date.day,
        window.endHour,
      );
      final windowMinutes = windowEnd.difference(windowStart).inMinutes;

      for (
        var minutes = 0;
        minutes < windowMinutes;
        minutes += slotStepMinutes
      ) {
        final start = windowStart.add(Duration(minutes: minutes));
        final end = start.add(Duration(minutes: durationMinutes));
        if (end.isAfter(windowEnd)) continue;

        final isPast = !start.isAfter(referenceNow);
        final overlaps = blockedRanges.any(
          (range) => rangesOverlap(start, end, range.start, range.end),
        );
        slots.add(
          ExperienceTimeSlotOption(
            start: start,
            end: end,
            isAvailable: !isPast && !overlaps,
          ),
        );
      }
    }

    return slots;
  }

  static bool hasOverlappingDates({
    required List<DateTime> dates,
    required int durationMinutes,
  }) {
    final normalizedDates = normalizeDates(dates);
    for (var index = 0; index < normalizedDates.length; index++) {
      final currentStart = normalizedDates[index];
      final currentEnd = currentStart.add(Duration(minutes: durationMinutes));
      for (
        var nextIndex = index + 1;
        nextIndex < normalizedDates.length;
        nextIndex++
      ) {
        final nextStart = normalizedDates[nextIndex];
        final nextEnd = nextStart.add(Duration(minutes: durationMinutes));
        if (rangesOverlap(currentStart, currentEnd, nextStart, nextEnd)) {
          return true;
        }
      }
    }

    return false;
  }

  static List<DateTime> normalizeDates(List<DateTime> dates) {
    final unique = <String, DateTime>{};
    for (final date in dates) {
      final normalized = DateTime(
        date.year,
        date.month,
        date.day,
        date.hour,
        date.minute,
      );
      unique[normalized.toIso8601String()] = normalized;
    }

    return unique.values.toList(growable: false)..sort();
  }

  static bool rangesOverlap(
    DateTime firstStart,
    DateTime firstEnd,
    DateTime secondStart,
    DateTime secondEnd,
  ) {
    return firstStart.isBefore(secondEnd) && secondStart.isBefore(firstEnd);
  }

  static List<_TimeRange> _blockedRangesForDate({
    required DateTime date,
    required int durationMinutes,
    required List<DateTime> existingDates,
  }) {
    final ranges = <_TimeRange>[];

    for (final existingDate in existingDates) {
      final start = DateTime(
        existingDate.year,
        existingDate.month,
        existingDate.day,
        existingDate.hour,
        existingDate.minute,
      );
      final end = start.add(Duration(minutes: durationMinutes));
      final overlapsVisitingHours = visitingWindows.any((window) {
        final windowStart = DateTime(
          date.year,
          date.month,
          date.day,
          window.startHour,
        );
        final windowEnd = DateTime(
          date.year,
          date.month,
          date.day,
          window.endHour,
        );
        return rangesOverlap(start, end, windowStart, windowEnd);
      });
      if (!overlapsVisitingHours) continue;

      ranges.add(_TimeRange(start: start, end: end));
    }

    return ranges;
  }
}

class _TimeRange {
  const _TimeRange({required this.start, required this.end});

  final DateTime start;
  final DateTime end;
}
