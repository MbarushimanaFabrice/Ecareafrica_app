import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../models/school_models.dart';
import '../../../services/school_seed_data.dart';
import '../../../theme/app_theme.dart';

/// Notifications module — categorized feed of announcements & alerts.
///
/// Used both as a bottom-nav tab (embedded, [embedded] = true renders a plain
/// app bar) and reachable from the dashboard hub.
class NotificationsScreen extends StatefulWidget {
  /// When true the screen renders with its own back button (pushed route).
  final bool showBack;

  const NotificationsScreen({super.key, this.showBack = false});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late List<AppNotification> _items;
  NotificationCategory? _filter;

  @override
  void initState() {
    super.initState();
    _items = List.of(SchoolSeedData.notifications);
  }

  void _markAllRead() {
    setState(() {
      _items = _items
          .map((n) => AppNotification(
                title: n.title,
                body: n.body,
                time: n.time,
                category: n.category,
                read: true,
              ))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final unread = _items.where((n) => !n.read).length;
    final filtered = _filter == null
        ? _items
        : _items.where((n) => n.category == _filter).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primaryDark,
        foregroundColor: AppColors.white,
        elevation: 0,
        automaticallyImplyLeading: widget.showBack,
        title: Row(
          children: [
            const Text('Notifications',
                style: TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w700)),
            if (unread > 0) ...[
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text('$unread',
                    style: const TextStyle(
                        color: AppColors.primaryDark,
                        fontSize: 12,
                        fontWeight: FontWeight.w700)),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: unread == 0 ? null : _markAllRead,
            child: Text(
              'Mark all read',
              style: TextStyle(
                color: unread == 0
                    ? AppColors.white.withValues(alpha: 0.4)
                    : AppColors.white,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          _filterBar(),
          Expanded(
            child: filtered.isEmpty
                ? const Center(
                    child: Text('No notifications',
                        style: TextStyle(color: AppColors.textSecondary)),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, i) => _NotificationTile(
                      item: filtered[i],
                      onTap: () => _markRead(filtered[i]),
                    )
                        .animate(delay: (i * 45).ms)
                        .fadeIn(duration: 260.ms)
                        .slideX(begin: 0.05, end: 0),
                  ),
          ),
        ],
      ),
    );
  }

  void _markRead(AppNotification item) {
    final idx = _items.indexOf(item);
    if (idx == -1 || item.read) return;
    setState(() {
      _items[idx] = AppNotification(
        title: item.title,
        body: item.body,
        time: item.time,
        category: item.category,
        read: true,
      );
    });
  }

  Widget _filterBar() {
    final cats = [null, ...NotificationCategory.values];
    return SizedBox(
      height: 46,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: cats.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final c = cats[i];
          final selected = _filter == c;
          final color = c?.color ?? AppColors.primary;
          return GestureDetector(
            onTap: () => setState(() => _filter = c),
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: selected ? color : AppColors.white,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                    color: selected ? color : AppColors.cardBorder),
              ),
              child: Center(
                child: Text(
                  c?.label ?? 'All',
                  style: TextStyle(
                    color: selected ? AppColors.white : AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final AppNotification item;
  final VoidCallback onTap;

  const _NotificationTile({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: item.read
                ? AppColors.white
                : item.category.color.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: item.read
                  ? AppColors.cardBorder
                  : item.category.color.withValues(alpha: 0.3),
            ),
            boxShadow: AppGradients.softShadow,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: item.category.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(item.category.icon,
                    color: item.category.color, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.title,
                            style: TextStyle(
                              color: AppColors.primaryDark,
                              fontSize: 14.5,
                              fontWeight: item.read
                                  ? FontWeight.w600
                                  : FontWeight.w800,
                            ),
                          ),
                        ),
                        if (!item.read)
                          Container(
                            width: 8,
                            height: 8,
                            margin: const EdgeInsets.only(left: 6, top: 4),
                            decoration: BoxDecoration(
                              color: item.category.color,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      item.body,
                      style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                          height: 1.35),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      timeago.format(item.time),
                      style: const TextStyle(
                          color: AppColors.textHint, fontSize: 11.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
