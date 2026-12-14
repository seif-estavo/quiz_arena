import 'dart:async';

import 'package:flutter/widgets.dart';

/// Something that can be uploaded once the phone is online.
typedef SyncTask = Future<void> Function(String uid);

/// Uploads queued changes when the app starts, when it returns to the screen,
/// after a game, and on a timer, so they go out once the connection is back.
class SyncCoordinator {
  SyncCoordinator({required this.currentUid, required this.tasks});

  /// Null for guests, who have nothing to upload yet.
  final String? Function() currentUid;
  final List<SyncTask> tasks;

  Future<void>? _running;
  Timer? _timer;
  AppLifecycleListener? _lifecycle;

  void start({Duration every = const Duration(seconds: 30)}) {
    _timer = Timer.periodic(every, (_) => sync());
    _lifecycle = AppLifecycleListener(onResume: sync);
    sync();
  }

  /// Calls made while a sync is running share it, so nothing is sent twice at
  /// the same time.
  Future<void> sync() => _running ??= _run().whenComplete(() {
    _running = null;
  });

  Future<void> _run() async {
    final uid = currentUid();
    if (uid == null) return;
    for (final task in tasks) {
      try {
        await task(uid);
      } catch (error) {
        // Left in the queue for the next attempt.
        debugPrint('Sync will retry: $error');
      }
    }
  }

  void dispose() {
    _timer?.cancel();
    _lifecycle?.dispose();
  }
}
