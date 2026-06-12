import 'package:aove360/utils/experience_schedule.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_data.dart';

void main() {
  group('ExperienceSchedule', () {
    test('generates 15 minute slots inside morning and afternoon windows', () {
      final slots = ExperienceSchedule.timeSlotsForDate(
        date: dt(2026, 6, 1),
        durationMinutes: 60,
        existingDates: const [],
        now: dt(2026, 5, 31, 12),
      );

      expect(slots, hasLength(26));
      expect(slots.first.start, dt(2026, 6, 1, 9));
      expect(slots.first.end, dt(2026, 6, 1, 10));
      expect(slots.last.start, dt(2026, 6, 1, 19));
      expect(slots.last.end, dt(2026, 6, 1, 20));
      expect(slots.every((slot) => slot.isAvailable), isTrue);
    });

    test('marks past and overlapping slots unavailable', () {
      final slots = ExperienceSchedule.timeSlotsForDate(
        date: dt(2026, 6, 1),
        durationMinutes: 60,
        existingDates: [dt(2026, 6, 1, 10)],
        now: dt(2026, 6, 1, 9, 30),
      );

      bool availableAt(int hour, [int minute = 0]) {
        return slots
            .singleWhere(
              (slot) => slot.start.hour == hour && slot.start.minute == minute,
            )
            .isAvailable;
      }

      expect(availableAt(9), isFalse);
      expect(availableAt(9, 45), isFalse);
      expect(availableAt(10), isFalse);
      expect(availableAt(10, 45), isFalse);
      expect(availableAt(11), isTrue);
    });

    test('normalizes duplicates and detects range overlaps at boundaries', () {
      final normalized = ExperienceSchedule.normalizeDates([
        dt(2026, 6, 1, 10, 0),
        dt(2026, 6, 1, 10, 0),
        dt(2026, 6, 1, 11, 0),
      ]);

      expect(normalized, [dt(2026, 6, 1, 10), dt(2026, 6, 1, 11)]);
      expect(
        ExperienceSchedule.hasOverlappingDates(
          dates: normalized,
          durationMinutes: 60,
        ),
        isFalse,
      );
      expect(
        ExperienceSchedule.hasOverlappingDates(
          dates: [dt(2026, 6, 1, 10), dt(2026, 6, 1, 10, 45)],
          durationMinutes: 60,
        ),
        isTrue,
      );
    });

    test(
      'finds the first selectable date and returns null when all are full',
      () {
        final first = ExperienceSchedule.firstSelectableDate(
          firstDate: dt(2026, 6, 1),
          lastDate: dt(2026, 6, 2),
          durationMinutes: 240,
          existingDates: [dt(2026, 6, 1, 9), dt(2026, 6, 1, 16)],
          now: dt(2026, 5, 31),
        );

        expect(first, dt(2026, 6, 2));

        final none = ExperienceSchedule.firstSelectableDate(
          firstDate: dt(2026, 6, 1),
          lastDate: dt(2026, 6, 1),
          durationMinutes: 240,
          existingDates: [dt(2026, 6, 1, 9), dt(2026, 6, 1, 16)],
          now: dt(2026, 5, 31),
        );

        expect(none, isNull);
      },
    );
  });
}
