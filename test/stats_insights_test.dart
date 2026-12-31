import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sparkio/app_strings.dart';
import 'package:sparkio/screens/stats_screen.dart';
import 'package:sparkio/widgets/spark_ui.dart';

const _today = 'Bugün geldin.';
const _yesterday = 'Dün geldin.';

Future<void> _pumpStats(WidgetTester tester, {required int winDaysAgo}) async {
  final now = DateTime.now();
  final win = DateTime(now.year, now.month, now.day - winDaysAgo);
  SharedPreferences.setMockInitialValues({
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
