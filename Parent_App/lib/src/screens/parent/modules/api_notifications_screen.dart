import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../models/app_models.dart';
import '../../../services/api_service.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/attendance/attendance_widgets.dart';

class ApiNotificationsScreen extends StatefulWidget {
  const ApiNotificationsScreen({super.key});

  @override
  State<ApiNotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<ApiNotificationsScreen> {
  List<ParentNotification> _notifications = [];
  bool _loading = true;
  String? _error;
  int _unreadCount = 0;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await ApiService.getParentNotifications();
      final data = res.data['data'] as List;
      _notifications = data
          .map((j) => ParentNotification.fromJson(j as Map<String, dynamic>))
          .toList();
      _unreadCount = _notifications.where((n) => !n.isRead).length;
    } catch (e) {
      _error = e.toString();
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _markRead(String id) async {
    try {
      await ApiService.markNotificationRead(id);
      setState(() {
        final idx = _notifications.indexWhere((n) => n.id == id);
        if (idx != -1) {
          _notifications[idx] = ParentNotification(
            id: _notifications[idx].id,
            title: _notifications[idx].title,
            body: _notifications[idx].body,
            type: _notifications[idx].type,
            studentId: _notifications[idx].studentId,
            isRead: true,
            metadata: _notifications[idx].metadata,
            createdAt: _notifications[idx].createdAt,
          );
          _unreadCount = _notifications.where((n) => !n.isRead).length;
        }
      });
    } catch (_) {}
  }

  void _markAllRead() async {
    for (final n in _notifications.where((n) => !n.isRead)) {
      await _markRead(n.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: AppColors.primaryDark,
        foregroundColor: Colors.white,
        actions: [
          if (_unreadCount > 0)
            TextButton(
              onPressed: _markAllRead,
              child: const Text('Mark all read',
                  style: TextStyle(color: Colors.white70, fontSize: 12)),
            ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 12),
            Text('Could not load notifications',
                style: TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadNotifications,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }
    if (_notifications.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.notifications_none_rounded,
                size: 80, color: AppColors.textSecondary.withValues(alpha: 0.3)),
            const SizedBox(height: 16),
            Text('No notifications yet',
                style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Text('Leave approvals and updates will appear here',
                style: TextStyle(
                    color: AppColors.textSecondary.withValues(alpha: 0.7),
                    fontSize: 13)),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadNotifications,
      child: Column(
        children: [
          if (_unreadCount > 0)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: AppColors.primarySurface,
              child: Text(
                '$_unreadCount unread notification${_unreadCount > 1 ? 's' : ''}',
                style: const TextStyle(
                    color: AppColors.primaryDark,
                    fontSize: 12,
                    fontWeight: FontWeight.w600),
              ),
            ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _notifications.length,
              itemBuilder: (_, i) => _buildNotificationCard(_notifications[i]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationCard(ParentNotification n) {
    final typeIcons = {
      'leave_approved': Icons.check_circle_outline,
      'leave_rejected': Icons.cancel_outlined,
      'payment_received': Icons.payments_outlined,
      'invoice_issued': Icons.receipt_long_outlined,
      'general': Icons.notifications_outlined,
    };
    final typeIcon = typeIcons[n.type] ?? Icons.notifications_outlined;
    final iconColor = n.type == 'leave_approved' || n.type == 'payment_received'
        ? Colors.green
        : n.type == 'leave_rejected'
            ? Colors.red
            : AppColors.primaryDark;

    return Dismissible(
      key: Key(n.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: AppColors.primaryDark,
        child: const Icon(Icons.check, color: Colors.white),
      ),
      onDismissed: (_) => _markRead(n.id),
      child: GestureDetector(
        onTap: n.isRead ? null : () => _markRead(n.id),
        child: AttendanceCard(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(typeIcon, color: iconColor, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            n.title,
                            style: TextStyle(
                              fontWeight:
                                  n.isRead ? FontWeight.w600 : FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        if (!n.isRead)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppColors.primaryDark,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(n.body,
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 13)),
                    const SizedBox(height: 6),
                    Text(_formatDate(n.createdAt),
                        style: TextStyle(
                            color: AppColors.textSecondary.withValues(alpha: 0.6),
                            fontSize: 11)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(String iso) {
    final dt = DateTime.tryParse(iso);
    if (dt == null) return iso;
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return DateFormat('dd MMM yyyy').format(dt);
  }
}
