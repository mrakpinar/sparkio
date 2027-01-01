import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sparkio/app_strings.dart';
import 'package:sparkio/controllers/home_controller.dart';
import 'package:sparkio/services/ad_service.dart';
import 'package:sparkio/services/notification_service.dart';
import 'package:sparkio/services/premium_service.dart';
import 'package:sparkio/services/reminder_plan.dart';
import 'package:sparkio/services/task_engine.dart';
import 'package:sparkio/services/task_repository.dart';
import 'package:sparkio/widgets/reminder_sheet.dart';

class _Ads extends Fake implements AdService {}

class _Premium extends Fake implements PremiumService {}

class _Notifications extends Fake implements NotificationService {
  final scheduled = <List<PlannedReminder>>[];
  bool fail = false;

  @override
  Future<void> scheduleReminders(List<PlannedReminder> reminders) async {
    if (fail) throw StateError('No alarms');
    scheduled.add(reminders);
  }
}

final _morning = DateTime(2027, 1, 15, 9);

List<PlannedReminder> _plan({
  DateTime? now,
  int minutes = 20 * 60,
  int streak = 5,
  DateTime? finished,
  Map<String, int> moods = const {},
}) => ReminderPlan.build(
  now: now ?? _morning,
  minutes: minutes,
  storedStreak: streak,
  lastFinishedDay: finished ?? DateTime(2027, 1, 14),
  moods: moods,
);

void main() {
  test('learns the usual hour once there is enough to learn from', () {
    expect(ReminderPlan.learnHour({}), isNull);
    expect(ReminderPlan.learnHour({20: 9}), isNull);
    expect(ReminderPlan.learnHour({9: 3, 19: 2, 20: 5}), 20);
    // Spread around an hour beats a single higher hour.
    expect(ReminderPlan.learnHour({8: 5, 17: 4, 18: 4, 19: 4}), 18);
  });

  test('never learns an hour at night', () {
    expect(ReminderPlan.learnHour({1: 12}), 21);
    expect(ReminderPlan.learnHour({23: 12}), 21);
    expect(ReminderPlan.learnHour({5: 12}), 8);
  });

  test('reminds today only if the day is open and the time is ahead', () {
    expect(_plan().first.at, DateTime(2027, 1, 15, 20));
    expect(
      _plan(finished: DateTime(2027, 1, 15)).first.at,
      DateTime(2027, 1, 16, 20),
    );
    expect(
      _plan(now: DateTime(2027, 1, 15, 20)).first.at,
      DateTime(2027, 1, 16, 20),
    );
    expect(_plan(minutes: 9 * 60 + 30).first.at, DateTime(2027, 1, 15, 9, 30));
  });

  test('goes from daily to weekly when the app stays closed', () {
    final days = [
      for (final reminder in _plan())
        reminder.at.difference(DateTime(2027, 1, 15, 20)).inHours / 24,
    ];
    expect(days.take(16), [for (var d = 0; d < 14; d++) d, 20, 27]);
    expect(days, hasLength(22));
  });

  test('speaks of a streak only while there is one', () {
    // Last finished yesterday: today can still save the streak, tomorrow not.
    final plan = _plan();
    expect(plan[0].message, ReminderPlan.streakMessage);
    expect(plan[1].message, ReminderPlan.startMessage);
    expect(_plan(streak: 0).first.message, ReminderPlan.startMessage);
  });

  test('is gentle on a rough day and the day after', () {
    final today = _plan(moods: {'2027-01-15': 1});
    expect(today[0].message, ReminderPlan.gentleMessage);
    expect(today[1].message, ReminderPlan.gentleMessage);
    expect(today[2].message, ReminderPlan.startMessage);
    expect(
      _plan(moods: {'2027-01-14': 2}).first.message,
      ReminderPlan.gentleMessage,
    );
  });

  group('syncReminder', () {
    late _Notifications notifications;
    late TaskRepository repo;
    late HomeController controller;

    setUp(() {
      SharedPreferences.setMockInitialValues({
        'streak_count_v1': 5,
        'last_completed_date_v1': '2027-01-14',
        'completion_hour_counts_v1': jsonEncode({'19': 12}),
      });
      notifications = _Notifications();
      repo = TaskRepository();
      controller = HomeController(
        repo: repo,
        engine: TaskEngine(),
        premium: _Premium(),
        adService: _Ads(),
        notifications: notifications,
      );
    });

    test('drops today once the day is finished', () async {
      await controller.syncReminder(now: _morning);
      expect(notifications.scheduled.last.first.at, DateTime(2027, 1, 15, 19));
      // Nothing changed, so nothing is scheduled again.
      await controller.syncReminder(now: _morning);
      expect(notifications.scheduled, hasLength(1));

      await repo.setLastCompletedDate('2027-01-15');
      await controller.syncReminder(now: _morning);
      expect(notifications.scheduled.last.first.at, DateTime(2027, 1, 16, 19));
    });

    test('follows the chosen time, automatic and off', () async {
      await repo.setReminderMinutes(7 * 60 + 45);
      await controller.syncReminder(now: DateTime(2027, 1, 15, 6));
      expect(
        notifications.scheduled.last.first.at,
        DateTime(2027, 1, 15, 7, 45),
      );
      await repo.setReminderMinutes(null);
      expect((await controller.loadReminder()).minutes, 19 * 60);
      await repo.setReminderEnabled(false);
      await controller.syncReminder(now: _morning);
      expect(notifications.scheduled.last, isEmpty);
    });

    test('tries again after a failure', () async {
      notifications.fail = true;
      await controller.syncReminder(now: _morning);
      notifications.fail = false;
      await controller.syncReminder(now: _morning);
      expect(notifications.scheduled, hasLength(1));
    });
  });

  test('replaces the old reminders and works without exact alarms', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    final cancelled = <int>[];
    final scheduled = <Map<Object?, Object?>>[];
    const channel = MethodChannel('dexterous.com/flutter/local_notifications');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      final arguments = call.arguments;
      if (call.method == 'cancel') {
        cancelled.add((arguments as Map)['id'] as int);
      }
      if (call.method == 'zonedSchedule') {
        final details = (arguments as Map)['platformSpecifics'] as Map;
        if (details['scheduleMode'] == 'alarmClock') {
          throw PlatformException(code: 'exact_alarms_not_permitted');
        }
        scheduled.add(arguments.cast());
      }
      return call.method == 'initialize' ? true : null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    await NotificationService.instance.scheduleReminders(
      _plan().take(2).toList(),
    );
    // 1001 is also the repeating reminder of older versions.
    expect(cancelled, [for (var id = 1001; id <= 1022; id++) id]);
    expect([for (final call in scheduled) call['id']], [1001, 1002]);
    expect(scheduled.first['scheduledDateTime'], '2027-01-15T20:00:00');
    expect(scheduled.first['matchDateTimeComponents'], isNull);
  });

  testWidgets('the sheet returns the tapped choice', (tester) async {
    ReminderChoice? choice;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async =>
                choice = await showModalBottomSheet<ReminderChoice>(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => const ReminderSheet(
                    settings: ReminderSettings(
                      enabled: true,
                      chosenMinutes: null,
                      learnedHour: 20,
                    ),
                  ),
                ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.textContaining('8:00'), findsOneWidget);
    await tester.tap(find.text('Choose a time'));
    await tester.pumpAndSettle();
    expect(choice, ReminderChoice.chooseTime);
  });
}
