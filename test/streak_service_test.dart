import 'package:flutter_test/flutter_test.dart';
import 'package:sparkio/services/streak_service.dart';

void main() {
  group('StreakService.resolveNextStreak', () {
    test('does not update when last completion is today', () {
      final today = DateTime(2026, 2, 13, 10, 0);
      final result = StreakService.resolveNextStreak(
        currentStreak: 4,
        today: today,
        lastCompletedDate: DateTime(2026, 2, 13, 7, 20),
      );

      expect(result.shouldUpdate, isFalse);
      expect(result.nextStreak, 4);
    });

    test('increments when last completion is yesterday', () {
      final result = StreakService.resolveNextStreak(
        currentStreak: 4,
        today: DateTime(2026, 2, 13),
        lastCompletedDate: DateTime(2026, 2, 12),
      );

      expect(result.shouldUpdate, isTrue);
      expect(result.nextStreak, 5);
    });

    test('resets to 1 when there is a day gap', () {
      final result = StreakService.resolveNextStreak(
        currentStreak: 7,
        today: DateTime(2026, 2, 13),
        lastCompletedDate: DateTime(2026, 2, 10),
      );

      expect(result.shouldUpdate, isTrue);
      expect(result.nextStreak, 1);
    });
  });

  group('StreakService calendar days', () {
    test('counts calendar days regardless of the time of day', () {
      expect(
        StreakService.calendarDaysBetween(
          DateTime(2026, 3, 28, 23, 59),
          DateTime(2026, 3, 30, 0, 1),
        ),
        2,
      );
    });

    test('stays at one day across every date of a year', () {
      // Covers daylight saving changes on machines whose time zone has them.
      for (var i = 0; i < 365; i++) {
        final day = StreakService.addCalendarDays(DateTime(2026), i);
        final next = StreakService.addCalendarDays(day, 1);
        expect(StreakService.calendarDaysBetween(day, next), 1);
        expect(next.hour, 0);
      }
    });
  });

  group('StreakService.visibleStreak', () {
    int visible(DateTime? last) => StreakService.visibleStreak(
      storedStreak: 5,
      today: DateTime(2026, 2, 13, 9),
      lastCompletedDate: last,
    );

    test('shows the streak while it can still be continued', () {
      expect(visible(DateTime(2026, 2, 13)), 5);
      expect(visible(DateTime(2026, 2, 12)), 5);
      expect(visible(null), 5);
    });

    test('shows zero after a missed day', () {
      expect(visible(DateTime(2026, 2, 11)), 0);
    });
  });
}
