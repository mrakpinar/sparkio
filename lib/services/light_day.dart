import 'dart:math';

/// A day on which one task is enough. It only lowers the goal: the task list
/// stays as it is, so going back to the normal plan loses nothing.
class LightDay {
  const LightDay._();

  static const int goal = 1;

  static bool _isLow(int? mood) => mood == 1 || mood == 2;

  /// Today's answer wins; yesterday's only counts until there is one.
  static bool shouldOffer({
    required int? todayMood,
    required int? yesterdayMood,
    required bool active,
    required bool declined,
    required int completedToday,
    required int pendingCount,
  }) {
    if (active || declined || completedToday > 0 || pendingCount <= goal) {
      return false;
    }
    return _isLow(todayMood ?? yesterdayMood);
  }

  /// How many of [taskCount] tasks complete the day.
  static int goalFor({required bool active, required int taskCount}) =>
      active ? min(goal, taskCount) : taskCount;
}
