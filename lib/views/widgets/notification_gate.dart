import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/notification_router.dart';
import '../../services/notification_service.dart';

/// Placed on Home: asks for notification permission, and opens a screen that
/// a notification was tapped for before the app was ready.
class NotificationGate extends StatefulWidget {
  const NotificationGate({super.key, required this.child});

  final Widget child;

  @override
  State<NotificationGate> createState() => _NotificationGateState();
}

class _NotificationGateState extends State<NotificationGate> {
  @override
  void initState() {
    super.initState();
    final router = context.read<NotificationRouter>();
    final notifications = context.read<NotificationService>();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await notifications.requestPermission();
      router.homeReady();
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
