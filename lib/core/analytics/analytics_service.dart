import 'dart:developer';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:injectable/injectable.dart';

/// Event names sent to analytics. Standard Firebase names (`login`,
/// `sign_up`) are kept so they show up in the built-in reports.
abstract final class AnalyticsEvents {
  static const String quizStarted = 'quiz_started';
  static const String quizCompleted = 'quiz_completed';
  static const String listeningStarted = 'listening_started';
  static const String listeningCompleted = 'listening_completed';
  static const String trainingOpened = 'training_opened';
  static const String bookmarkAdded = 'bookmark_added';
  static const String wordSearched = 'word_searched';
  static const String login = 'login';
  static const String signUp = 'sign_up';
}

/// Parameter names attached to [AnalyticsEvents].
abstract final class AnalyticsParams {
  static const String dicType = 'dic_type';
  static const String deck = 'deck';
  static const String score = 'score';
  static const String totalQuestions = 'total_questions';
  static const String percentage = 'percentage';
  static const String method = 'method';
}

/// User property names. Values are coarse groups, never personal data.
abstract final class AnalyticsUserProperties {
  static const String authState = 'auth_state';
  static const String appLanguage = 'app_language';
}

/// Values for [AnalyticsUserProperties.authState].
abstract final class AuthStateValues {
  static const String guest = 'guest';
  static const String signedIn = 'signed_in';
}

/// Records what users do in the app.
///
/// Implementations must never throw: analytics failing must not break a
/// feature. Never put free text typed by the user (search queries, names,
/// emails) into an event or property.
abstract class AnalyticsService {
  /// Logs [name] with optional [parameters] (string or number values only).
  Future<void> logEvent(String name, {Map<String, Object>? parameters});

  /// Sets a user property, or clears it when [value] is `null`.
  Future<void> setUserProperty(String name, String? value);

  /// Tells analytics whether the user agreed to measurement.
  ///
  /// Until it is granted, the native default (denied, set in the Android
  /// manifest and Info.plist) applies, so nothing identifying is stored.
  Future<void> setMeasurementConsent({required bool granted});
}

/// [AnalyticsService] backed by Firebase Analytics.
@Environment(Environment.prod)
@LazySingleton(as: AnalyticsService)
class FirebaseAnalyticsService implements AnalyticsService {
  FirebaseAnalyticsService() : _analytics = FirebaseAnalytics.instance;

  final FirebaseAnalytics _analytics;

  @override
  Future<void> logEvent(String name, {Map<String, Object>? parameters}) =>
      _guard(
        'logEvent $name',
        () => _analytics.logEvent(name: name, parameters: parameters),
      );

  @override
  Future<void> setUserProperty(String name, String? value) => _guard(
    'setUserProperty $name',
    () => _analytics.setUserProperty(name: name, value: value),
  );

  @override
  Future<void> setMeasurementConsent({required bool granted}) => _guard(
    'setConsent',
    () => _analytics.setConsent(analyticsStorageConsentGranted: granted),
  );

  Future<void> _guard(String action, Future<void> Function() call) async {
    try {
      await call();
    } catch (e) {
      log('$action failed: $e', name: 'FirebaseAnalyticsService');
    }
  }
}

/// [AnalyticsService] for the dev build: prints events to the console and
/// sends nothing, so development runs never mix into the real numbers.
@Environment(Environment.dev)
@LazySingleton(as: AnalyticsService)
class ConsoleAnalyticsService implements AnalyticsService {
  @override
  Future<void> logEvent(String name, {Map<String, Object>? parameters}) async =>
      log('event $name ${parameters ?? ''}', name: 'Analytics');

  @override
  Future<void> setUserProperty(String name, String? value) async =>
      log('property $name=$value', name: 'Analytics');

  @override
  Future<void> setMeasurementConsent({required bool granted}) async =>
      log('consent granted=$granted', name: 'Analytics');
}
