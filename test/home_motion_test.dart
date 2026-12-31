import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sparkio/app_strings.dart';
import 'package:sparkio/models/task.dart';
import 'package:sparkio/widgets/home_all_done_sliver.dart';
import 'package:sparkio/widgets/home_flow_mode_sliver.dart';
import 'package:sparkio/widgets/home_plan_preview_sliver.dart';

const _calm = Task(id: 'calm', title: 'Breathe slowly', category: 'calm');
const _body = Task(id: 'body', title: 'Stretch your arms', category: 'body');

Widget _app(List<Widget> slivers, {bool reduceMotion = false}) => MaterialApp(
  locale: const Locale('en'),
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
    child: child!,
  ),
  home: Scaffold(body: CustomScrollView(slivers: slivers)),
);

Widget _hero(Task task) => HomeFlowModeSliver(
  task: task,
  completedTodayCount: 0,
  dailyGoalCount: 3,
  latestWinTitle: null,
  weeklyDoneCount: 0,
  weeklyTargetCount: 3,
  timerRunning: false,
  timerPaused: false,
  timerFinished: false,
  timerRemaining: null,
  showMomentumPrompt: false,
  onPrimaryAction: () {},
  onPauseAction: () {},
  onEndAction: () {},
);

void main() {
  testWidgets('changing the task leaves only the new title', (tester) async {
    await tester.pumpWidget(_app([_hero(_calm)]));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpWidget(_app([_hero(_body)]));
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.takeException(), isNull);
    }
    expect(find.text(_calm.title), findsNothing);
    expect(find.text(_body.title), findsOneWidget);
  });

  testWidgets('reduced motion shows the final state without animating', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app([
        _hero(_calm),
        HomePlanPreviewSliver(laterTasks: const [_body], onTap: () {}),
        const HomeAllDoneSliver(streakCount: 3),
      ], reduceMotion: true),
    );
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
    for (final opacity in tester.widgetList<Opacity>(find.byType(Opacity))) {
      expect(opacity.opacity, 1);
    }
  });
}
