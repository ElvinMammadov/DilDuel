import 'package:flutter_dic/core/analytics/analytics_service.dart';

/// One analytics call recorded by [FakeAnalyticsService].
typedef LoggedEvent = ({String name, Map<String, Object>? parameters});

/// Records analytics calls so tests can assert on them.
class FakeAnalyticsService implements AnalyticsService {
  final List<LoggedEvent> events = <LoggedEvent>[];
  final Map<String, String?> userProperties = <String, String?>{};
  final List<bool> consentChanges = <bool>[];

  /// Names of the events logged so far, in order.
  List<String> get eventNames =>
      events.map((LoggedEvent event) => event.name).toList();

  @override
  Future<void> logEvent(String name, {Map<String, Object>? parameters}) async {
    events.add((name: name, parameters: parameters));
  }

  @override
  Future<void> setUserProperty(String name, String? value) async {
    userProperties[name] = value;
  }

  @override
  Future<void> setMeasurementConsent({required bool granted}) async {
    consentChanges.add(granted);
  }
}
