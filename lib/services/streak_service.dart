class StreakResolution {
  const StreakResolution({
    required this.nextStreak,
    required this.shouldUpdate,
  });

  final int nextStreak;
  final bool shouldUpdate;
}

class StreakService {
  /// Whole calendar days between two local dates. Computed in UTC because a
  /// local day is only 23 hours long when daylight saving time starts, which
  /// would make `difference().inDays` report one day too few.
  static int calendarDaysBetween(DateTime from, DateTime to) {
    return DateTime.utc(
      to.year,
      to.month,
      to.day,
    ).difference(DateTime.utc(from.year, from.month, from.day)).inDays;
  }

  /// Midnight [days] calendar days after [date].
  static DateTime addCalendarDays(DateTime date, int days) =>
      DateTime(date.year, date.month, date.day + days);

  /// The streak to display. The stored value is kept untouched after a missed
  /// day (streak recovery needs it), but it must not be shown as still active.
  static int visibleStreak({
    required int storedStreak,
    required DateTime today,
    DateTime? lastCompletedDate,
  }) {
    if (storedStreak <= 0) return 0;
    if (lastCompletedDate == null) return storedStreak;
    return calendarDaysBetween(lastCompletedDate, today) > 1 ? 0 : storedStreak;
  }

  static StreakResolution resolveNextStreak({
    required int currentStreak,
    required DateTime today,
    DateTime? lastCompletedDate,
  }) {
    if (lastCompletedDate != null) {
      final diffDays = calendarDaysBetween(lastCompletedDate, today);
      if (diffDays == 0) {
        return StreakResolution(nextStreak: currentStreak, shouldUpdate: false);
      }
      if (diffDays == 1 || diffDays < 0) {
        return StreakResolution(
          nextStreak: currentStreak + 1,
          shouldUpdate: true,
        );
      }
      return const StreakResolution(nextStreak: 1, shouldUpdate: true);
    }

    if (currentStreak > 0) {
      return StreakResolution(nextStreak: currentStreak + 1, shouldUpdate: true);
    }
    return const StreakResolution(nextStreak: 1, shouldUpdate: true);
  }
}
