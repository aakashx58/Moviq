import 'package:material_ui/material_ui.dart';

/// A single notification shown on the notifications page.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.time,
    this.icon = Icons.notifications_none_rounded,
  });

  final String id;
  final String title;
  final String message;
  final String time;
  final IconData icon;
}
