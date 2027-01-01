import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'screens/home_screen.dart';
import 'services/notification_service.dart';
import 'services/theme_service.dart';
import 'services/task_repository.dart';
import 'services/iap_service.dart';
import 'services/analytics_service.dart';
import 'services/locale_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'firebase_options.dart';
import 'screens/onboarding_screen.dart';
import 'app_strings.dart';
import 'theme/app_theme.dart';
import 'widgets/spark_ui.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // The system already displays messages that carry a `notification` payload.
  // Showing one here as well would duplicate it.
  if (message.notification != null) return;
  final title = message.data['title'];
  final body = message.data['body'];
  if (title is! String && body is! String) return;

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await LocaleService.instance.load();
  await NotificationService.instance.showRemoteNotification(
    title: title is String ? title : null,
    body: body is String ? body : null,
  );
}

/// A failing startup step must never keep the user on the splash screen.
Future<void> _guard(String step, Future<void> Function() run) async {
  try {
    await run();
  } catch (error, stack) {
    debugPrint('STARTUP: $step failed: $error\n$stack');
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  // Local work only before the first frame. Anything that needs the network or
  // asks the user something runs afterwards in _startBackgroundServices.
  await _guard('firebase', () async {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  });
  await _guard('locale', LocaleService.instance.load);
  await _guard('theme', () async {
    final xpProgress = await TaskRepository().getXpProgress();
    await ThemeService.instance.load(level: xpProgress.level);
  });
  await _guard('notifications', NotificationService.instance.init);
  runApp(const SparkioApp());
  unawaited(_startBackgroundServices());
}

Future<void> _startBackgroundServices() async {
  unawaited(
    _guard('purchases', () async {
      await IapService.instance.init();
      await IapService.instance.syncActiveSubscriptions();
    }),
  );
  await _guard('notifications start', () async {
    final sp = await SharedPreferences.getInstance();
    // New users are asked once onboarding is done, not on top of it.
    if (sp.getBool(_kOnboardingCompletedKey) ?? false) {
      await _startNotifications();
    }
  });
}

/// Asks for permission, so it runs only after onboarding.
Future<void> _startNotifications() async {
  await _guard(
    'notification permission',
    NotificationService.instance.requestPermissions,
  );
  await _guard('messaging', _setUpMessaging);
}

Future<void> _setUpMessaging() async {
  FirebaseMessaging.onMessage.listen((message) async {
    await NotificationService.instance.showRemoteNotification(
      title: message.notification?.title,
      body: message.notification?.body,
    );
  });
  final messaging = FirebaseMessaging.instance;
  await messaging.requestPermission(alert: true, badge: true, sound: true);
  await messaging.setAutoInitEnabled(true);
  await messaging.subscribeToTopic('sparkio_v2');
  await messaging.subscribeToTopic('all_users');
  // The server sends its daily push to these. It cannot know whether today is
  // already finished, so the reminders scheduled on the phone replace it.
  for (final code in const ['en', 'tr', 'es', 'de']) {
    await messaging.unsubscribeFromTopic('sparkio_lang_$code');
  }
  final token = await messaging.getToken();
  if (kDebugMode) {
    // ignore: avoid_print
    print('FCM: token=$token');
  }
}

class SparkioApp extends StatelessWidget {
  const SparkioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeService.instance.mode,
      builder: (context, mode, _) {
        return ValueListenableBuilder<Locale?>(
          valueListenable: LocaleService.instance.locale,
          builder: (context, locale, _) {
            return MaterialApp(
              title: 'SPARKIO',
              debugShowCheckedModeBanner: false,
              builder: (context, child) =>
                  AnnotatedRegion<SystemUiOverlayStyle>(
                    value:
                        (mode == ThemeMode.dark
                                ? SystemUiOverlayStyle.light
                                : SystemUiOverlayStyle.dark)
                            .copyWith(
                              statusBarColor: Colors.transparent,
                              systemNavigationBarColor: mode == ThemeMode.dark
                                  ? AppTheme.darkBackground
                                  : AppTheme.lightBackground,
                              systemNavigationBarIconBrightness:
                                  mode == ThemeMode.dark
                                  ? Brightness.light
                                  : Brightness.dark,
                            ),
                    child: child ?? const SizedBox.shrink(),
                  ),
              locale: locale,
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: mode == ThemeMode.dark
                  ? ThemeMode.dark
                  : ThemeMode.light,
              home: const _LaunchGate(),
            );
          },
        );
      },
    );
  }
}

const String _kOnboardingCompletedKey = 'onboarding_completed_v1';

class _LaunchGate extends StatefulWidget {
  const _LaunchGate();

  @override
  State<_LaunchGate> createState() => _LaunchGateState();
}

class _LaunchGateState extends State<_LaunchGate> {
  bool? _onboardingCompleted;

  @override
  void initState() {
    super.initState();
    _loadOnboardingState();
  }

  Future<void> _loadOnboardingState() async {
    final sp = await SharedPreferences.getInstance();
    final completed = sp.getBool(_kOnboardingCompletedKey) ?? false;
    if (!mounted) return;
    setState(() => _onboardingCompleted = completed);
  }

  Future<void> _completeOnboarding() async {
    final sp = await SharedPreferences.getInstance();
    try {
      final saved = await sp.setBool(_kOnboardingCompletedKey, true);
      if (!saved) throw StateError('Could not save onboarding completion');
    } catch (_) {
      // SharedPreferences updates its cache before the platform write finishes.
      // Clear a failed completion so a retry cannot read a cached success.
      try {
        await sp.remove(_kOnboardingCompletedKey);
      } catch (_) {
        // Keep the launch gate incomplete even if cleanup also fails.
      }
      rethrow;
    }
    unawaited(AnalyticsService.instance.logEvent('onboarding_completed'));
    unawaited(AnalyticsService.instance.logEvent('tutorial_complete'));
    if (!mounted) return;
    setState(() => _onboardingCompleted = true);
    unawaited(_startNotifications());
  }

  @override
  Widget build(BuildContext context) {
    final completed = _onboardingCompleted;
    if (completed == null) {
      // Preferences are already in memory, so this lasts about one frame.
      return const Scaffold(body: SparkBackground(child: SizedBox.expand()));
    }

    if (completed) {
      return const HomeScreen();
    }

    return OnboardingScreen(onFinished: _completeOnboarding);
  }
}
