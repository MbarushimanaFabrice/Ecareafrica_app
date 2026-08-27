import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'auth_service.dart';

/// Central HTTP client for all chat service API calls.
class ApiService {
  ApiService._();

  static late Dio _dio;
  static String _baseUrl = '';

  /// Bare client used only for the token-refresh call, so the refresh request
  /// never re-enters the auth/401 interceptors and recurses.
  static late Dio _refreshDio;

  /// In-flight refresh, shared by every request that 401s while it runs.
  static Future<bool>? _refreshInFlight;

  /// Invoked when the refresh token is itself rejected — the host app should
  /// tear down the session and return the user to the login screen.
  static void Function()? onSessionExpired;

  /// [baseUrl] may be the server root or the public `/api/` URL. The backend
  /// currently serves application routes under `/api/v1`, so `/api/` is
  /// normalized to `/api/v1` and callers do not need to repeat that prefix.
  static void configure({required String baseUrl}) {
    var root = baseUrl.replaceAll(RegExp(r'/+$'), '');
    if (root.endsWith('/api')) {
      root = '$root/v1';
    } else if (!root.endsWith('/api/v1')) {
      root = '$root/api/v1';
    }
    _baseUrl = root;
    final options = BaseOptions(
      baseUrl: root,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 30),
      headers: {'Content-Type': 'application/json'},
    );
    _dio = Dio(options);
    _refreshDio = Dio(options);

    // Auth interceptor — injects JWT on every request
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        final token = AuthService.instance.currentToken;
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (error, handler) async {
        debugPrint('[ApiService] Error: ${error.response?.statusCode} '
            '${error.requestOptions.path}');

        final isRetryable = error.response?.statusCode == 401 &&
            error.requestOptions.extra['__retried'] != true &&
            AuthService.instance.currentRefreshToken != null;

        if (!isRetryable) {
          handler.next(error);
          return;
        }

        final refreshed = await _refreshSession();
        if (!refreshed) {
          handler.next(error);
          return;
        }

        try {
          final retried = await _dio.fetch(error.requestOptions
            ..extra['__retried'] = true
            ..headers['Authorization'] =
                'Bearer ${AuthService.instance.currentToken}');
          handler.resolve(retried);
        } on DioException catch (e) {
          handler.next(e);
        }
      },
    ));
  }

  /// Refreshes the access token, collapsing concurrent callers onto a single
  /// network round-trip. The backend rotates the refresh token, so BOTH tokens
  /// must be persisted from the response.
  static Future<bool> _refreshSession() {
    return _refreshInFlight ??= _performRefresh().whenComplete(() {
      _refreshInFlight = null;
    });
  }

  static Future<bool> _performRefresh() async {
    final refreshToken = AuthService.instance.currentRefreshToken;
    if (refreshToken == null) return false;

    try {
      final res = await _refreshDio
          .post('/app/auth/refresh', data: {'refreshToken': refreshToken});
      final data = res.data['data'] as Map<String, dynamic>;
      await AuthService.instance.setToken(data['accessToken'] as String);
      await AuthService.instance
          .setRefreshToken(data['refreshToken'] as String);
      return true;
    } on DioException catch (e) {
      debugPrint('[ApiService] Refresh failed: ${e.response?.statusCode}');
      if (e.response?.statusCode == 401 || e.response?.statusCode == 404) {
        await AuthService.instance.clearSession();
        onSessionExpired?.call();
      }
      return false;
    }
  }

  static Dio get client => _dio;
  static String get baseUrl => _baseUrl;

  // ── Threads ──────────────────────────────────────────────────────────────

  static Future<Response> getThreads() => _dio.get('/chat/threads');

  static Future<Response> createThread(Map<String, dynamic> body) =>
      _dio.post('/chat/threads', data: body);

  static Future<Response> getMessages(String threadId, {int page = 1}) =>
      _dio.get('/chat/threads/$threadId/messages',
          queryParameters: {'page': page, 'limit': 30});

  // ── Messages ─────────────────────────────────────────────────────────────

  static Future<Response> sendMessage(Map<String, dynamic> body) =>
      _dio.post('/chat/messages', data: body);

  static Future<Response> editMessage(String messageId, String content) =>
      _dio.put('/chat/messages/$messageId', data: {'content': content});

  static Future<Response> markSeen(String messageId) =>
      _dio.put('/chat/messages/$messageId/read');

  // ── Broadcast ─────────────────────────────────────────────────────────────

  static Future<Response> sendBroadcast(Map<String, dynamic> body) =>
      _dio.post('/chat/broadcast', data: body);

  static Future<Response> getBroadcast(String broadcastId) =>
      _dio.get('/chat/broadcast/$broadcastId');

  // ── Search ────────────────────────────────────────────────────────────────

  static Future<Response> globalSearch(String query) => _dio
      .get('/chat/search', queryParameters: {'q': query, 'scope': 'global'});

  static Future<Response> threadSearch(String threadId, String query) =>
      _dio.get('/chat/search',
          queryParameters: {'q': query, 'thread_id': threadId});

  static Future<Response> searchByRollNumber(String rollNumber) => _dio
      .get('/students/search', queryParameters: {'roll_number': rollNumber});

  // ── Status ────────────────────────────────────────────────────────────────

  static Future<Response> heartbeat() => _dio.put('/chat/status/heartbeat');

  static Future<Response> getUserStatus(String userId) =>
      _dio.get('/chat/status/$userId');

  // ── Mute ──────────────────────────────────────────────────────────────────

  static Future<Response> muteThread(String threadId, bool mute) =>
      _dio.put('/chat/threads/$threadId/mute', data: {'muted': mute});

  static Future<Response> muteAll(bool mute) =>
      _dio.put('/chat/settings/mute-all', data: {'muted': mute});

  // ── Children (parent) ─────────────────────────────────────────────────────

  static Future<Response> getChildren() => _dio.get('/chat/children');

  static Future<Response> getTeachersForChild(String studentId) =>
      _dio.get('/chat/teachers', queryParameters: {'student_id': studentId});

  // ── Student auth ──────────────────────────────────────────────────────────

  static Future<Response> requestStudentOtp(String studentId) =>
      _dio.post('/auth/student/request-otp', data: {'student_id': studentId});

  static Future<Response> verifyStudentOtp(String studentId, String otp) =>
      _dio.post('/auth/student/verify-otp',
          data: {'student_id': studentId, 'otp': otp});

  // ── Student teachers ──────────────────────────────────────────────────────

  static Future<Response> getStudentTeachers() =>
      _dio.get('/chat/student/teachers');

  // ── Unread count ──────────────────────────────────────────────────────────

  static Future<Response> getUnreadCount() => _dio.get('/chat/unread-count');

  // ── User context (all roles) ──────────────────────────────────────────────────

  /// Fetches the full resolved user context for the currently authenticated user.
  /// Called by the splash screen after login to hydrate the client-side auth state.
  static Future<Response> getMe() => _dio.get('/chat/me');

  // ── Device token ──────────────────────────────────────────────────────────

  static Future<Response> registerDeviceToken(
          String deviceToken, String platform) =>
      _dio.post('/chat/device-token',
          data: {'device_token': deviceToken, 'device_platform': platform});

  // ── App Authentication (Parent App) ───────────────────────────────────────

  /// Send OTP to the phone number registered during student registration.
  static Future<Response> parentSendOtp(String phone) =>
      _dio.post('/app/auth/send-otp', data: {'phone': phone});

  /// Verify OTP and get access + refresh tokens.
  static Future<Response> parentVerifyOtp(String phone, String otp) =>
      _dio.post('/app/auth/verify-otp', data: {'phone': phone, 'otp': otp});

  // ── Parent App APIs ───────────────────────────────────────────────────────

  static Future<Response> getParentProfile() => _dio.get('/app/parent/profile');

  static Future<Response> getParentChildren() =>
      _dio.get('/app/parent/children');

  static Future<Response> getChildAttendance(String studentId,
          {String? from, String? to}) =>
      _dio.get('/app/parent/children/$studentId/attendance', queryParameters: {
        if (from != null) 'from': from,
        if (to != null) 'to': to,
      });

  static Future<Response> getChildGrades(String studentId) =>
      _dio.get('/app/parent/children/$studentId/grades');

  static Future<Response> getChildTimetable(String studentId) =>
      _dio.get('/app/parent/children/$studentId/timetable');

  /// Published report cards for a child — only terms where the school has
  /// published results are included.
  static Future<Response> getChildReports(String studentId) =>
      _dio.get('/app/parent/children/$studentId/reports');

  static Future<Response> requestChildLeave(
          String studentId, Map<String, dynamic> data) =>
      _dio.post('/app/parent/children/$studentId/leave', data: data);

  static Future<Response> getChildLeaves(String studentId) =>
      _dio.get('/app/parent/children/$studentId/leave');

  /// Only a still-pending request can be withdrawn — the backend 400s once an
  /// admin has approved or rejected it.
  static Future<Response> cancelChildLeave(String studentId, String leaveId) =>
      _dio.patch('/app/parent/children/$studentId/leave/$leaveId/cancel');

  static Future<Response> getChildFeeSummary(String studentId) =>
      _dio.get('/app/parent/children/$studentId/fees');

  static Future<Response> getChildInvoices(String studentId) =>
      _dio.get('/app/parent/children/$studentId/invoices');

  static Future<Response> getChildInvoiceById(
          String studentId, String invoiceId) =>
      _dio.get('/app/parent/children/$studentId/invoices/$invoiceId');

  static Future<Response> getChildTransactions(String studentId) =>
      _dio.get('/app/parent/children/$studentId/transactions');

  /// The endpoint pages at 20 by default; the screen renders one flat list, so
  /// ask for a page big enough to cover realistic history.
  static Future<Response> getParentNotifications({int limit = 100}) =>
      _dio.get('/app/parent/notifications',
          queryParameters: {'page': 1, 'limit': limit});

  static Future<Response> markNotificationRead(String notificationId) =>
      _dio.patch('/app/parent/notifications/$notificationId/read');

  static Future<Response> getUnreadNotificationCount() =>
      _dio.get('/app/parent/notifications/unread-count');

  // ── Authentication (Teacher) ──────────────────────────────────────────────

  // Teacher: phone + password → OTP
  static Future<Response> login(String phone, String password) =>
      _dio.post('/auth/login', data: {'phone': phone, 'password': password});

  // Parent: phone only → OTP (no password required)
  static Future<Response> parentRequestOtp(String phone) =>
      _dio.post('/auth/parent/request-otp', data: {'phone': phone});

  // Shared OTP verify for both teacher and parent
  static Future<Response> verifyOtp(String phone, String otp) =>
      _dio.post('/auth/verify-otp', data: {'phone': phone, 'otp': otp});
}
