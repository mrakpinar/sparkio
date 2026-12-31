import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import '../app_strings.dart';
import 'task_repository.dart';

class LocaleService {
  LocaleService._();

  static final LocaleService instance = LocaleService._();

  static const String _prefsKey = 'app_locale_code';
  static const Set<String> _supportedCodes = {'en', 'tr', 'es', 'de'};

  final ValueNotifier<Locale?> locale = ValueNotifier<Locale?>(null);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    locale.value = _localeFromCode(prefs.getString(_prefsKey));
  }

  Future<void> setLocale(Locale? value) async {
    final prefs = await SharedPreferences.getInstance();
    if (value == null) {
      await prefs.remove(_prefsKey);
      locale.value = null;
      unawaited(syncPushLanguage());
      return;
    }

    final normalized = value.languageCode.toLowerCase();
    if (!_supportedCodes.contains(normalized)) return;
    await prefs.setString(_prefsKey, normalized);
    locale.value = Locale(normalized);
    unawaited(syncPushLanguage());
  }

  String get effectiveLanguageCode {
    return (locale.value?.languageCode ?? ui.PlatformDispatcher.instance.locale.languageCode)
        .toLowerCase();
  }

  /// Translates [key] outside the widget tree and fills in `{placeholders}`.
  String tr(String key, [Map<String, Object> values = const {}]) {
    var text = AppLocalizations.lookup(effectiveLanguageCode, key);
    values.forEach((name, value) {
      text = text.replaceAll('{$name}', '$value');
    });
    return text;
  }

  Locale? _localeFromCode(String? code) {
    if (code == null || code.trim().isEmpty) return null;
    final normalized = code.toLowerCase();
    if (!_supportedCodes.contains(normalized)) return null;
    return Locale(normalized);
  }

  Future<void>? _pushSync;

  /// Best effort: needs the network, so it never throws or blocks the UI.
  /// Calls run one after another, so the newest setting always wins.
  Future<void> syncPushLanguage() {
    final previous = _pushSync ?? Future<void>.value();
    return _pushSync = previous.then((_) async {
      try {
        await _syncPushTopics().timeout(const Duration(seconds: 30));
      } catch (error) {
        debugPrint('FCM: topic sync failed: $error');
      }
    });
  }

  Future<void> _syncPushTopics() async {
    final messaging = FirebaseMessaging.instance;
    await messaging.subscribeToTopic('sparkio_v2');

    // The server sends the daily push to the language topics. Someone who
    // turned reminders off must not receive it.
    final remindersOn = await TaskRepository().getReminderEnabled();
    final code = effectiveLanguageCode;
    final matchedCode = !remindersOn
        ? null
        : (_supportedCodes.contains(code) ? code : 'en');

    for (final supported in _supportedCodes) {
      final topic = 'sparkio_lang_$supported';
      if (supported == matchedCode) {
        await messaging.subscribeToTopic(topic);
      } else {
        await messaging.unsubscribeFromTopic(topic);
      }
    }
  }
}
