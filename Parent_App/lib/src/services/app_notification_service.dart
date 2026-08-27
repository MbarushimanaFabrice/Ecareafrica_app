import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/app_models.dart';
import 'api_service.dart';
import 'notification_service.dart';

/// Coordinates the notification inbox and the live in-app alert.
///
/// The server remains the source of truth. While the app is open we poll the
/// inbox so notifications created by grades, leave decisions, broadcasts, or
/// any other server action appear without requiring the user to revisit the
/// Alerts tab.
class AppNotificationService extends ChangeNotifier {
  AppNotificationService._();

  static final AppNotificationService instance = AppNotificationService._();

  static const _pollInterval = Duration(seconds: 20);

  Timer? _pollTimer;
  List<ParentNotification> _notifications = const [];
  ParentNotification? _activePopup;
  bool _hasLoaded = false;
  bool _loading = false;

  List<ParentNotification> get notifications => _notifications;
  ParentNotification? get activePopup => _activePopup;
  int get unreadCount => _notifications.where((item) => !item.isRead).length;
  bool get isLoading => _loading;

  Future<void> start() async {
    if (_pollTimer != null) return;

    await refresh(showNewAlerts: false);
    _pollTimer = Timer.periodic(_pollInterval, (_) => refresh());
  }

  void stop() {
    _pollTimer?.cancel();
    _pollTimer = null;
    _notifications = const [];
    _activePopup = null;
    _hasLoaded = false;
    notifyListeners();
  }

  Future<void> refresh({bool showNewAlerts = true}) async {
    if (_loading) return;
    _loading = true;

    try {
      final response = await ApiService.getParentNotifications();
      final raw = response.data['data'] as List? ?? const [];
      final next = raw
          .whereType<Map>()
          .map(
            (item) =>
                ParentNotification.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList();

      final previousIds = _notifications.map((item) => item.id).toSet();
      _notifications = next;

      if (_hasLoaded && showNewAlerts) {
        final newItems = next
            .where((item) => !previousIds.contains(item.id) && !item.isRead)
            .toList()
          ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

        for (final item in newItems) {
          _showPopup(item);
          await NotificationService.instance.showLocalNotification(item);
        }
      }

      _hasLoaded = true;
      notifyListeners();
    } catch (error) {
      debugPrint('[AppNotificationService] Refresh failed: $error');
    } finally {
      _loading = false;
    }
  }

  Future<void> markRead(String id) async {
    try {
      await ApiService.markNotificationRead(id);
      _notifications = _notifications.map((item) {
        if (item.id != id || item.isRead) return item;
        return item.copyWith(isRead: true);
      }).toList();
      notifyListeners();
    } catch (error) {
      debugPrint('[AppNotificationService] Mark read failed: $error');
    }
  }

  Future<void> markAllRead() async {
    final unread = _notifications.where((item) => !item.isRead).toList();
    for (final item in unread) {
      await markRead(item.id);
    }
  }

  /// Used for an action completed directly by the signed-in user. Server
  /// events are persisted and discovered by [refresh]; this gives immediate
  /// feedback for local actions while the server record is being written.
  void showActionAlert({
    required String title,
    required String body,
    String type = 'action_completed',
  }) {
    final item = ParentNotification(
      id: 'local-${DateTime.now().microsecondsSinceEpoch}',
      title: title,
      body: body,
      type: type,
      isRead: true,
      createdAt: DateTime.now().toIso8601String(),
    );
    _showPopup(item);
  }

  void dismissPopup() {
    _activePopup = null;
    notifyListeners();
  }

  void _showPopup(ParentNotification item) {
    _activePopup = item;
    notifyListeners();

    Future<void>.delayed(const Duration(seconds: 6), () {
      if (_activePopup?.id == item.id) {
        _activePopup = null;
        notifyListeners();
      }
    });
  }
}
