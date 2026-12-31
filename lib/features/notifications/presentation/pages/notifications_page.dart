import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_animations.dart';
import '../../../../core/constants/app_font_weights.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/moviq_app_bar.dart';
import '../../domain/entities/app_notification.dart';

/// Notifications screen. Shows the notification list, or an empty state when
/// there is nothing to show.
class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key, this.notifications});

  final List<AppNotification>? notifications;

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  Future<void> _refresh() async {
    await Future.delayed(AppAnimations.durationNormal);
    if (mounted) setState(() {});
  }

  /// Default fake notifications for demo purposes.
  static final List<AppNotification> _demoNotifications = [
    const AppNotification(
      id: '1',
      title: 'Shipment Delivered',
      message: 'Your package has been delivered to 123 Victoria Island, Lagos.',
      time: '2 min ago',
      icon: AppIcons.check,
    ),
    const AppNotification(
      id: '2',
      title: 'Shipment Out for Delivery',
      message: 'Your package is out for delivery. Expected arrival by 4:00 PM today.',
      time: '15 min ago',
      icon: AppIcons.localShipping,
    ),
    const AppNotification(
      id: '3',
      title: 'Driver Assigned',
      message: 'Samuel Adebayo has been assigned to pick up your package.',
      time: '1 hour ago',
      icon: AppIcons.person,
    ),
    const AppNotification(
      id: '4',
      title: 'Pickup Scheduled',
      message: 'Your pickup has been scheduled for tomorrow at 10:00 AM.',
      time: '3 hours ago',
      icon: AppIcons.event,
    ),
    const AppNotification(
      id: '5',
      title: 'Payment Received',
      message: 'Payment of ₦12,500 received for shipment #MVQ-7894.',
      time: 'Yesterday',
      icon: AppIcons.shoppingBag,
    ),
    const AppNotification(
      id: '6',
      title: 'Delivery Delayed',
      message: 'Your delivery has been delayed due to traffic. New ETA: 6:30 PM.',
      time: 'Yesterday',
      icon: AppIcons.errorOutline,
    ),
    const AppNotification(
      id: '7',
      title: 'New Promo Available',
      message: 'Get 20% off your next shipment with code MOVIQ20.',
      time: '2 days ago',
      icon: AppIcons.shoppingBagOutline,
    ),
    const AppNotification(
      id: '8',
      title: 'Driver Arrived',
      message: 'Driver is at the pickup location. Please hand over the package.',
      time: '3 days ago',
      icon: AppIcons.person,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.moviq;
    final notifications = widget.notifications ?? _demoNotifications;

    return Scaffold(
      appBar: const MoviqAppBar(title: 'Notifications'),
      body: notifications.isEmpty
          ? RefreshIndicator(
              onRefresh: _refresh,
              color: c.brand,
              displacement: 40,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: SizedBox(
                  height: MediaQuery.of(context).size.height -
                      kToolbarHeight -
                      MediaQuery.of(context).padding.top,
                  child: const EmptyState(
                    icon: AppIcons.notificationsOff,
                    title: 'No notifications',
                    message:
                        'You are all caught up. We will let you know when something '
                        'happens with your shipments.',
                  ),
                ),
              ),
            )
          : RefreshIndicator(
              onRefresh: _refresh,
              color: c.brand,
              displacement: 40,
              child: SafeArea(
                bottom: false,
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  itemCount: notifications.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) =>
                      _NotificationCard(notification: notifications[index]),
                ),
              ),
            ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({required this.notification});

  final AppNotification notification;

  @override
  Widget build(BuildContext context) {
    final c = context.moviq;

    return Material(
      color: c.surface,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: c.outline),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: c.brandSoft,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(notification.icon, size: 20, color: c.brand),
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
                          notification.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: 14,
                            fontWeight: AppFontWeights.semiBold,
                            color: c.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        notification.time,
                        style: TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 11,
                          fontWeight: AppFontWeights.medium,
                          color: c.textMuted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    notification.message,
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 12.5,
                      fontWeight: AppFontWeights.medium,
                      height: 1.45,
                      color: c.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
