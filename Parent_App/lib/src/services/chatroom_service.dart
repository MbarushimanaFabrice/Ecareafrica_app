import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import '../screens/auth/teacher_parent_login_screen.dart';
import 'api_service.dart';
import 'notification_service.dart';

class ChatroomService {
  ChatroomService._();

  static bool _initialized = false;
  static bool _firebaseAvailable = false;

  /// Must be handed to the host [MaterialApp] so the package can bounce the
  /// user back to login when the refresh token is rejected mid-session.
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static bool get isFirebaseAvailable => _firebaseAvailable;

  static Future<void> initialize({
    required String apiBaseUrl,
    FirebaseOptions? firebaseOptions,
  }) async {
    if (_initialized) return;

    if (firebaseOptions != null) {
      await Firebase.initializeApp(
        name: 'netrack_chatroom',
        options: firebaseOptions,
      );
      _firebaseAvailable = true;
    }
    await NotificationService.instance.initialize(
      firebaseEnabled: _firebaseAvailable,
    );
    if (!_firebaseAvailable) {
      debugPrint(
        '[ChatroomService] Firebase skipped — API notifications remain enabled',
      );
    }

    ApiService.configure(baseUrl: apiBaseUrl);
    ApiService.onSessionExpired = _onSessionExpired;

    _initialized = true;
    debugPrint('[ChatroomService] Initialized — API: ${ApiService.baseUrl}');
  }

  static void _onSessionExpired() {
    // The session is already cleared by the refresh interceptor; all that's
    // left is to get the user off whatever authed screen they were on.
    navigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const TeacherParentLoginScreen()),
      (_) => false,
    );
  }

  static bool get isInitialized => _initialized;
}
