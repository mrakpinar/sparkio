import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sparkio/app_strings.dart';
import 'package:sparkio/screens/stats_screen.dart';
import 'package:sparkio/widgets/spark_ui.dart';

const _today = 'Bugün geldin.';
const _yesterday = 'Dün geldin.';

String _dayKey(int daysAgo) {
  final now = DateTime.now();
  return DateFormat(
    'yyyy-MM-dd',
  ).format(DateTime(now.year, now.month, now.day - daysAgo));
}

Future<void> _pumpStats(
  WidgetTester tester, {
  required int winDaysAgo,
  Map<int, int> moods = const {},
  Set<int> activeDays = const {},
}) async {
  final now = DateTime.now();
  final win = DateTime(now.year, now.month, now.day - winDaysAgo);
  SharedPreferences.setMockInitialValues({
    'daily_mood_history_v2': jsonEncode({
      for (final MapEntry(:key, :value) in moods.entries) _dayKey(key): value,
    }),
    'daily_completed_history_v1': jsonEncode({
      for (final day in activeDays) _dayKey(day): 1,
    }),
    'category_counts_v1': jsonEncode({'mind': 6, 'body': 3, 'calm': 1}),
    'last_completed_title_v1': 'Read ten pages',
    'last_completed_category_v1': 'mind',
    'last_completed_at_v1': win.toIso8601String().substring(0, 10),
  });
  tester.view.physicalSize = const Size(400, 4000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    const MaterialApp(
      locale: Locale('tr'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: StatsScreen(currentLevel: 1),
    ),
  );
  await tester.pump(const Duration(milliseconds: 50));
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  setUpAll(() => initializeDateFormatting());

  testWidgets('category bars show each share of all completed tasks', (
    tester,
  ) async {
    await _pumpStats(tester, winDaysAgo: 0);
    final values = tester
        .widgetList<SparkProgressBar>(find.byType(SparkProgressBar))
        .map((bar) => bar.value)
        .toList();
    expect(values, containsAllInOrder([0.6, 0.3, 0.1]));
  });

  testWidgets('hard days are shown only when the user showed up on one', (
    tester,
  ) async {
    const moods = {2: 1, 5: 2, 20: 1};
    await _pumpStats(tester, winDaysAgo: 0, moods: moods, activeDays: {2, 20});
    expect(
      find.text('Son 30 günde 3 zor gün yaşadın, 2 tanesinde yine geldin.'),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox());
    await _pumpStats(tester, winDaysAgo: 0, moods: moods, activeDays: {1});
    expect(find.textContaining('zor gün'), findsNothing);
  });

  for (final (daysAgo, shown) in [(0, _today), (1, _yesterday), (5, null)]) {
    testWidgets('recent win from $daysAgo days ago says ${shown ?? 'no day'}', (
      tester,
    ) async {
      await _pumpStats(tester, winDaysAgo: daysAgo);
      for (final text in [_today, _yesterday]) {
        expect(find.text(text), text == shown ? findsOneWidget : findsNothing);
      }
    });
  }
}
