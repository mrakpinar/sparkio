import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sparkio/models/task.dart';
import 'package:sparkio/services/daily_energy.dart';
import 'package:sparkio/services/task_completion_writer.dart';
import 'package:sparkio/services/task_repository.dart';

const _day = '2027-01-15';
const _tasks = ['a', 'b', 'c'];

bool _offer({
  int? today,
  int? yesterday,
  bool active = false,
  bool declined = false,
  int completed = 0,
  int pending = 3,
}) => LightDay.shouldOffer(
  todayMood: today,
  yesterdayMood: yesterday,
  active: active,
  declined: declined,
  completedToday: completed,
  pendingCount: pending,
);

Future<TaskCompletionCommit> _complete(
  String id, {
  required Set<String> done,
  required int? dailyGoal,
  required int streak,
}) async {
  final result = await TaskCompletionWriter(TaskRepository()).write(
    TaskCompletionRequest(
      task: Task(id: id, assignmentId: 'as_$id', title: id, category: 'mind'),
      dateKey: _day,
      startedAt: DateTime(2027, 1, 15, 10),
      todayTaskIds: _tasks,
      todayAssignmentIds: _tasks.map((task) => 'as_$task'),
      completed: {for (final task in done) task: true},
      xpReward: 5,
      categoryWeeklyTarget: 0,
      currentStreak: streak,
      allDoneAlreadyHandled: false,
      clearInlineTimer: false,
      dailyGoal: dailyGoal,
    ),
  );
  return result.commit!;
}

void main() {
  test('a low mood today or yesterday offers a light day', () {
    expect(_offer(today: 1), isTrue);
    expect(_offer(today: 2), isTrue);
    expect(_offer(yesterday: 1), isTrue);
    expect(_offer(), isFalse);
    expect(_offer(today: 3), isFalse);
    // Today's better answer replaces yesterday's.
    expect(_offer(today: 4, yesterday: 1), isFalse);
  });

  test('no offer once it is decided or would change nothing', () {
    expect(_offer(today: 1, active: true), isFalse);
    expect(_offer(today: 1, declined: true), isFalse);
    expect(_offer(today: 1, completed: 1), isFalse);
    expect(_offer(today: 1, pending: 1), isFalse);
  });

  test('the goal drops to one only on a light day', () {
    expect(LightDay.goalFor(active: false, taskCount: 4), 4);
    expect(LightDay.goalFor(active: true, taskCount: 4), 1);
    expect(LightDay.goalFor(active: true, taskCount: 0), 0);
  });

  group('streak', () {
    setUp(
      () => SharedPreferences.setMockInitialValues({
        'streak_count_v1': 6,
        'last_completed_date_v1': '2027-01-14',
      }),
    );

    test('one task keeps it on a light day, and counts only once', () async {
      final first = await _complete('a', done: {}, dailyGoal: 1, streak: 6);
      expect(first.allDoneHandled, isTrue);
      expect(first.streak, 7);

      final second = await _complete('b', done: {'a'}, dailyGoal: 1, streak: 7);
      expect(second.allDoneHandled, isFalse);
      expect(second.streak, isNull);
      expect(await TaskRepository().getStreakCount(), 7);

      // Finishing everything anyway is a full day, without a second increase.
      final last = await _complete(
        'c',
        done: {'a', 'b'},
        dailyGoal: 1,
        streak: 7,
      );
      expect(last.allDoneHandled, isTrue);
      expect(last.streak, isNull);
    });

    test('a normal day still needs every task', () async {
      final first = await _complete('a', done: {}, dailyGoal: null, streak: 6);
      expect(first.allDoneHandled, isFalse);
      expect(first.streak, isNull);
      final last = await _complete(
        'c',
        done: {'a', 'b'},
        dailyGoal: null,
        streak: 6,
      );
      expect(last.streak, 7);
    });
  });

  test('a good mood offers one extra task, once', () {
    bool offer(int? mood, {bool decided = false, bool light = false}) =>
        EnergyBoost.shouldOffer(
          todayMood: mood,
          decided: decided,
          lightDay: light,
          taskCount: 3,
        );
    expect(offer(4), isTrue);
    expect(offer(5), isTrue);
    expect(offer(3), isFalse);
    expect(offer(null), isFalse);
    expect(offer(5, decided: true), isFalse);
    expect(offer(5, light: true), isFalse);
  });

  test('the extra task does not raise what the streak needs', () async {
    expect(EnergyBoost.goalFor(taskCount: 4, hasBoost: true), 3);
    expect(EnergyBoost.goalFor(taskCount: 3, hasBoost: false), 3);
    SharedPreferences.setMockInitialValues({
      'streak_count_v1': 6,
      'last_completed_date_v1': '2027-01-14',
    });
    // Two planned tasks and one extra.
    final commit = await _complete('b', done: {'a'}, dailyGoal: 2, streak: 6);
    expect(commit.streak, 7);
  });

  test('the extra task choice belongs to its day', () async {
    SharedPreferences.setMockInitialValues({});
    final repo = TaskRepository();
    expect(await repo.getEnergyBoost(_day), isNull);
    await repo.saveEnergyBoost(_day);
    expect(await repo.getEnergyBoost(_day), '');
    await repo.saveEnergyBoost(_day, assignmentId: 'as_x');
    expect(await repo.getEnergyBoost(_day), 'as_x');
    expect(await repo.getEnergyBoost('2027-01-16'), isNull);
  });

  test('hard days count the ones the user still showed up on', () {
    HardDays recent(Map<String, int> completions) => HardDays.recent(
      moods: const {
        '2027-01-15': 1, // today
        '2027-01-14': 2,
        '2027-01-13': 1,
        '2027-01-12': 4,
        '2026-12-01': 1, // outside the window
      },
      completions: completions,
      today: DateTime(2027, 1, 15, 9),
    );
    // Today is still open, so it is not counted as missed.
    final open = recent({'2027-01-14': 1, '2027-01-12': 3});
    expect((open.total, open.showedUp), (2, 1));
    final done = recent({'2027-01-15': 1, '2027-01-14': 1});
    expect((done.total, done.showedUp), (3, 2));
  });

  test('going back to normal clears the light day and is remembered', () async {
    SharedPreferences.setMockInitialValues({});
    final repo = TaskRepository();
    await repo.setLightDayDate(_day);
    expect(await repo.getLightDayDate(), _day);
    await repo.declineLightDay(_day);
    expect(await repo.getLightDayDate(), isNull);
    expect(await repo.getLightDayDeclinedDate(), _day);
  });
}
