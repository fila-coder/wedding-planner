import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../constants/app_constants.dart';

/// Asks the backend to push a notification to another user's phone.
///
/// Best-effort only: the in-app notification record is the real
/// record. Any failure here (offline, backend down, no key set yet)
/// is silent and never blocks the calling flow. The backend checks
/// the caller's Firebase ID token, so only signed-in users can
/// trigger a push, and it reads the recipient's saved phone
/// addresses itself — the app never sees another user's address.
class PushSender {
  PushSender._();

  static Future<void> send({
    required String userId,
    required String type,
    required String title,
    required String body,
    String? relatedId,
    String? route,
  }) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null || user.uid == userId) return;
      final idToken = await user.getIdToken();
      if (idToken == null) return;
      await http
          .post(
            Uri.parse(AppConstants.pushApiUrl),
            headers: {
              'Authorization': 'Bearer $idToken',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'userId': userId,
              'type': type,
              'title': title,
              'body': body,
              'relatedId': relatedId ?? '',
              'route': route ?? '/notifications',
            }),
          )
          .timeout(const Duration(seconds: 10));
    } catch (e) {
      debugPrint('Push send skipped: $e');
    }
  }
}
