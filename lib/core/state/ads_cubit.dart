import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dic/core/analytics/analytics_service.dart';
import 'package:flutter_dic/core/ads/ad_consent.dart';
import 'package:flutter_dic/core/state/ads_state.dart';
import 'package:injectable/injectable.dart';

/// Owns advertising consent and tells the UI where banners may appear.
///
/// The same consent choice also switches analytics measurement on or off, so
/// users in regions that require consent are only measured after agreeing.
@singleton
class AdsCubit extends Cubit<AdsState> {
  AdsCubit(this._consent, this._analytics) : super(const AdsState());

  final AdConsent _consent;
  final AnalyticsService _analytics;
  bool _started = false;

  /// Collects consent (showing the form if required) and starts the ads SDK
  /// if allowed. Later calls do nothing.
  Future<void> init() async {
    if (_started) return;
    _started = true;
    _apply(await _consent.gather());
  }

  /// Lets the user change their consent choice.
  Future<void> showPrivacyOptions() async =>
      _apply(await _consent.showPrivacyOptions());

  void setTrainingSessionActive({required bool active}) =>
      emit(state.copyWith(trainingSessionActive: active));

  void setQuizSectionOpen({required bool open}) =>
      emit(state.copyWith(quizSectionOpen: open));

  void setBookmarksSectionOpen({required bool open}) =>
      emit(state.copyWith(bookmarksSectionOpen: open));

  void _apply(AdConsentResult result) {
    unawaited(
      _analytics.setMeasurementConsent(granted: result.canRequestAds),
    );
    emit(
      state.copyWith(
        canRequestAds: result.canRequestAds,
        privacyOptionsRequired: result.privacyOptionsRequired,
      ),
    );
  }
}
