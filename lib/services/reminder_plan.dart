import 'package:intl/intl.dart';

import 'daily_energy.dart';
import 'streak_service.dart';

/// What the user chose for the daily reminder, and when it comes.
class ReminderSettings {
  const ReminderSettings({
    required this.enabled,
    required this.chosenMinutes,
    required this.learnedHour,
  });

  static const int defaultHour = 12;

  final bool enabled;

  /// Minutes after midnight the user picked, or null for automatic.
  final int? chosenMinutes;

  /// Null until there are enough completed tasks to learn from.
  final int? learnedHour;

  bool get automatic => chosenMinutes == null;
  int get automaticMinutes => (learnedHour ?? defaultHour) * 60;
  int get minutes => chosenMinutes ?? automaticMinutes;
}

class PlannedReminder {
  const PlannedReminder(this.at, this.message);

  final DateTime at;

  /// Key in the app's strings.
  final String message;

  @override
  String toString() => '$at $message';
}

class ReminderPlan {
  const ReminderPlan._();

  static const String streakMessage =
      "Your daily sparks are ready. Let's keep the streak!";
  static const String gentleMessage = 'One tiny step is enough today.';
  static const String startMessage =
      'Your sparks are ready. One tiny step is enough to start.';

  static const int _learnFrom = 10;
  static const int _earliest = 8;
  static const int _latest = 21;

  /// Two weeks of days, then once a week, so that someone who stopped opening
  /// the app is not reminded every day forever.
  static final List<int> dayOffsets = [
    for (var day = 0; day < 14; day++) day,
    for (var week = 1; week <= 8; week++) 13 + week * 7,
  ];

  /// The hour around which most tasks are completed, never at night.
  static int? learnHour(Map<int, int> completionsByHour) {
    final counts = List<int>.filled(24, 0);
    var total = 0;
    completionsByHour.forEach((hour, count) {
      // The small hours still belong to the evening before.
      final slot = hour < 4 ? _latest : hour.clamp(_earliest, _latest);
      counts[slot] += count;
      total += count;
    });
    if (total < _learnFrom) return null;
    // Neighbours count too: finishing at 19:55 or 20:05 is the same habit.
    int score(int hour) =>
        counts[hour - 1] + 2 * counts[hour] + counts[hour + 1];
    var best = _earliest;
    for (var hour = _earliest + 1; hour <= _latest; hour++) {
      if (score(hour) > score(best)) best = hour;
    }
    return best;
  }

  /// Every reminder is planned ahead because the app may stay closed. The plan
  /// is rebuilt whenever something it depends on changes.
  static List<PlannedReminder> build({
    required DateTime now,
    required int minutes,
    required int storedStreak,
    required DateTime? lastFinishedDay,
    required Map<String, int> moods,
  }) {
    final finishedToday =
        lastFinishedDay != null &&
        StreakService.calendarDaysBetween(lastFinishedDay, now) == 0;
    bool roughDay(DateTime day) =>
        isLowMood(moods[DateFormat('yyyy-MM-dd').format(day)]);

    final plan = <PlannedReminder>[];
    for (final offset in dayOffsets) {
      final day = StreakService.addCalendarDays(now, offset);
      final at = DateTime(day.year, day.month, day.day, 0, minutes);
      if (!at.isAfter(now) || (offset == 0 && finishedToday)) continue;
      final String message;
      if (roughDay(day) || roughDay(StreakService.addCalendarDays(day, -1))) {
        message = gentleMessage;
      } else if (StreakService.visibleStreak(
            storedStreak: storedStreak,
            today: day,
            lastCompletedDate: lastFinishedDay,
          ) >
          0) {
        message = streakMessage;
      } else {
        message = startMessage;
      }
      plan.add(PlannedReminder(at, message));
    }
    return plan;
  }
}
