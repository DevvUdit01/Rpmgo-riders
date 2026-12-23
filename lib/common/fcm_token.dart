import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

/// Returns the FCM token, or null if it cannot be had right now.
/// On iOS the push token comes after Apple hands over the APNS token. That
/// never happens on a simulator, and can lag on a real phone, so wait briefly
/// and then give up instead of throwing and breaking login.
Future<String?> safeFcmToken() async {
  try {
    if (Platform.isIOS) {
      String? apns;
      for (var i = 0; i < 5 && apns == null; i++) {
        apns = await FirebaseMessaging.instance.getAPNSToken();
        if (apns == null) await Future.delayed(const Duration(seconds: 1));
      }
      if (apns == null) {
        debugPrint('FCM: no APNS token (simulator or notifications blocked)');
        return null;
      }
    }
    return await FirebaseMessaging.instance.getToken();
  } catch (e) {
    debugPrint('FCM token error: $e');
    return null;
  }
}
