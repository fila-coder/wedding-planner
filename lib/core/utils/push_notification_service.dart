import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../constants/app_constants.dart';

/// Phone notification-bar support (Firebase Cloud Messaging).
///
/// Android and iOS only; on web this does nothing. Each signed-in
/// phone saves its FCM address in users/{uid}.fcmTokens so the
/// backend sender can reach it. The address is removed on sign-out,
/// so the next person on the same phone never gets the previous
/// person's pushes. Dead addresses are pruned by the backend.
///
/// Tapping a notification opens the route the sender attached
/// (for example /payments). From the terminated state the route is
/// held in [pendingRoute] until the splash screen consumes it.
class PushNotificationService {
  PushNotificationService._();

  static final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();

  static void Function(String route)? _onRoute;
  static String? _pendingRoute;
  static StreamSubscription<User?>? _authSub;
  static StreamSubscription<String>? _tokenSub;
  static String? _uid;

  /// Route from a notification that launched the app, if any.
  /// Consumed once by the splash screen.
  static String? takePendingRoute() {
    final route = _pendingRoute;
    _pendingRoute = null;
    return route;
  }

  static Future<void> init({required void Function(String) onRoute}) async {
    if (kIsWeb) return;
    _onRoute = onRoute;
    try {
      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const iosInit = DarwinInitializationSettings();
      await _local.initialize(
        const InitializationSettings(android: androidInit, iOS: iosInit),
        onDidReceiveNotificationResponse: (response) {
          final route = response.payload;
          if (route != null && route.startsWith('/')) _onRoute?.call(route);
        },
      );

      final androidPlugin =
          _local
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >();
      await androidPlugin?.createNotificationChannel(
        const AndroidNotificationChannel(
          AppConstants.notificationChannelId,
          'Wedding updates',
          description: 'Booking, payment and RSVP updates',
          importance: Importance.high,
        ),
      );

      // App open in the foreground: FCM does not show a bar
      // notification by itself, so show one locally.
      FirebaseMessaging.onMessage.listen(_showForeground);

      // App in background, user taps the notification.
      FirebaseMessaging.onMessageOpenedApp.listen((message) {
        final route = message.data['route'];
        if (route is String && route.startsWith('/')) _onRoute?.call(route);
      });

      // App terminated, user taps the notification.
      final initial = await FirebaseMessaging.instance.getInitialMessage();
      final initialRoute = initial?.data['route'];
      if (initialRoute is String && initialRoute.startsWith('/')) {
        _pendingRoute = initialRoute;
      }

      _authSub = FirebaseAuth.instance.authStateChanges().listen((user) {
        _uid = user?.uid;
        if (user != null) {
          unawaited(_register(user.uid));
        }
      });
    } catch (e) {
      debugPrint('Push notifications unavailable: $e');
    }
  }

  /// Stops listening. The app never calls this in normal use; it
  /// exists so the subscriptions have an owner and a clean end.
  static Future<void> dispose() async {
    await _authSub?.cancel();
    await _tokenSub?.cancel();
    _authSub = null;
    _tokenSub = null;
  }

  static Future<void> _register(String uid) async {
    try {
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission(alert: true, badge: true, sound: true);
      final token = await messaging.getToken();
      if (token != null) await _saveToken(uid, token);
      await _tokenSub?.cancel();
      _tokenSub = messaging.onTokenRefresh.listen((token) {
        final current = _uid;
        if (current != null) unawaited(_saveToken(current, token));
      });
    } catch (e) {
      debugPrint('Push registration skipped: $e');
    }
  }

  static Future<void> _saveToken(String uid, String token) async {
    try {
      await FirebaseFirestore.instance.collection('users').doc(uid).update({
        'fcmTokens': FieldValue.arrayUnion([token]),
      });
    } catch (e) {
      // The user document may not exist yet (role not chosen).
      // Registration runs again on the next sign-in.
      debugPrint('Push token save skipped: $e');
    }
  }

  /// Removes this phone's address from the signed-in user's document.
  /// Must run BEFORE sign-out, while writes are still allowed.
  static Future<void> removeTokenForCurrentUser() async {
    if (kIsWeb) return;
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid ?? _uid;
      if (uid == null) return;
      final token = await FirebaseMessaging.instance.getToken();
      if (token == null) return;
      await FirebaseFirestore.instance.collection('users').doc(uid).update({
        'fcmTokens': FieldValue.arrayRemove([token]),
      });
    } catch (e) {
      debugPrint('Push token removal skipped: $e');
    }
  }

  static Future<void> _showForeground(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;
    final route = message.data['route'];
    try {
      await _local.show(
        notification.hashCode,
        notification.title,
        notification.body,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            AppConstants.notificationChannelId,
            'Wedding updates',
            channelDescription: 'Booking, payment and RSVP updates',
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
          ),
          iOS: DarwinNotificationDetails(),
        ),
        payload: route is String ? route : '/notifications',
      );
    } catch (e) {
      debugPrint('Foreground notification skipped: $e');
    }
  }
}
