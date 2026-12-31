import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sparkio/app_strings.dart';
import 'package:sparkio/screens/task_add_sheet.dart';

void main() {
  testWidgets('mood and category choices follow the app language', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('tr'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Scaffold(
          body: TaskAddSheet(
            canAddTask: true,
            addLimitLabel: '',
            initialCategory: 'mind',
            initialDifficulty: 'easy',
            initialDurationMinutes: 5,
            premiumActive: true,
            onAdd: (_, _, _, _) => throw UnimplementedError(),
            onGenerateAiMood: (_) => throw UnimplementedError(),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    // The mood and category choices appear once a title is typed.
    await tester.enterText(find.byType(TextField).first, 'Kitap oku');
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    for (final text in [
      'Nasıl hissediyorsun?',
      'Stresliyim',
      'Enerjim düşük',
      'Odaklanmam lazım',
      'ZİHİN',
      'VÜCUT',
      'GELİŞİM',
      'SAKİN',
      'SAĞLIK',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(find.text('How are you feeling?'), findsNothing);
  });
}
