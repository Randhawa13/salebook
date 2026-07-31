import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/providers/auth_provider.dart';
import '../../domain/providers/offline_sync_provider.dart';

/// Periodically triggers a two-way cloud sync while the app is running, and
/// attempts one last sync when the app is sent to the background.
class BackupScheduler extends ConsumerStatefulWidget {
  final Widget child;
  final Duration interval;

  const BackupScheduler({
    super.key,
    required this.child,
    this.interval = const Duration(minutes: 15),
  });

  @override
  ConsumerState<BackupScheduler> createState() => _BackupSchedulerState();
}

class _BackupSchedulerState extends ConsumerState<BackupScheduler>
    with WidgetsBindingObserver {
  Timer? _timer;
  bool _isRunning = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startTimer();
  }

  @override
  void dispose() {
    _stopTimer();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      // Fire one last sync when the app goes to the background.
      _runSync();
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(widget.interval, (_) => _runSync());
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  Future<void> _runSync() async {
    final user = ref.read(authProvider);
    if (user == null) return;

    if (_isRunning) return;
    _isRunning = true;
    try {
      await ref.read(offlineSyncProvider.notifier).syncNow();
    } catch (e) {
      // Silent fail for automatic sync; the user can retry manually.
      debugPrint('Automatic cloud sync failed: $e');
    } finally {
      _isRunning = false;
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
