import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../../features/home/data/notifications_api.dart';
import '../network/library_api.dart';
import 'push_registration.dart';

/// Android-only until a matching iOS Firebase app and APNs are configured.
class AndroidPush {
  AndroidPush._(this.messaging)
    : registration = PushRegistration(
        isSignedIn: () => LibraryApi.shared.signedIn,
        hasPermission: (request) async {
          final settings = request
              ? await messaging.requestPermission()
              : await messaging.getNotificationSettings();
          return settings.authorizationStatus ==
                  AuthorizationStatus.authorized ||
              settings.authorizationStatus == AuthorizationStatus.provisional;
        },
        setAutoInit: (value) => messaging
            .setAutoInitEnabled(value)
            .timeout(const Duration(seconds: 5)),
        // The Laravel API targets legacy FCM registration tokens, not FIDs.
        // Keep the token API until the backend migrates to installation IDs.
        getToken: () =>
            // ignore: deprecated_member_use
            messaging.getToken().timeout(const Duration(seconds: 8)),
        deleteToken: () =>
            // ignore: deprecated_member_use
            messaging.deleteToken().timeout(const Duration(seconds: 5)),
        sendToken: NotificationsApi(LibraryApi.shared).updateFcmToken,
      );

  static AndroidPush? shared;
  final FirebaseMessaging messaging;
  final PushRegistration registration;
  final refreshSignal = ValueNotifier<int>(0);

  static Future<void> initialize() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      await Firebase.initializeApp().timeout(const Duration(seconds: 5));
      shared = AndroidPush._(FirebaseMessaging.instance);
    } on Exception {
      // The app and its database notifications still work without FCM.
    }
  }

  // Legacy token refresh matches the existing backend token contract.
  // ignore: deprecated_member_use
  Stream<String> get tokenRefresh => messaging.onTokenRefresh;
  Stream<RemoteMessage> get foregroundMessages => FirebaseMessaging.onMessage;
  Stream<RemoteMessage> get openedMessages =>
      FirebaseMessaging.onMessageOpenedApp;
  Future<RemoteMessage?> initialMessage() => messaging.getInitialMessage();

  void refreshInbox() => refreshSignal.value++;
}
