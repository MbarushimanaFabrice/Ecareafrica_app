import 'package:flutter/material.dart';

import '../../models/app_models.dart';
import '../../services/app_notification_service.dart';
import '../../theme/app_theme.dart';

/// A lightweight in-app banner that appears above the current screen.
class AppNotificationOverlay extends StatelessWidget {
  final Widget child;

  const AppNotificationOverlay({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppNotificationService.instance,
      builder: (context, _) {
        final notification = AppNotificationService.instance.activePopup;

        return Stack(
          children: [
            child,
            if (notification != null)
              Positioned(
                top: MediaQuery.paddingOf(context).top + 10,
                left: 12,
                right: 12,
                child: _NotificationBanner(notification: notification),
              ),
          ],
        );
      },
    );
  }
}

class _NotificationBanner extends StatelessWidget {
  final ParentNotification notification;

  const _NotificationBanner({required this.notification});

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 12,
      borderRadius: BorderRadius.circular(16),
      color: AppColors.white,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: AppNotificationService.instance.dismissPopup,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primarySurface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.notifications_active_rounded,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      notification.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.primaryDark,
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      notification.body,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: AppNotificationService.instance.dismissPopup,
                icon: const Icon(Icons.close_rounded, size: 20),
                color: AppColors.textHint,
                tooltip: 'Dismiss',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
