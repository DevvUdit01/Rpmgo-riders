import 'dart:io';

import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:flutter/foundation.dart';

/// iOS 14.5+: asks for App Tracking permission. The Meta SDK reads the answer
/// by itself and logs App Install / App Launch automatically, so nothing else
/// needs to be sent to it.
Future<void> requestTracking() async {
  if (!Platform.isIOS) return;
  try {
    final status = await AppTrackingTransparency.trackingAuthorizationStatus;
    if (status == TrackingStatus.notDetermined) {
      // The prompt is silently skipped if the app is not fully active yet.
      await Future.delayed(const Duration(milliseconds: 800));
      await AppTrackingTransparency.requestTrackingAuthorization();
    }
  } catch (e) {
    debugPrint('Tracking permission error: $e');
  }
}
