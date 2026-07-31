import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/local/database_service.dart';
import '../../data/local/sync_metadata_service.dart';
import '../services/cloud_backup_service.dart';
import 'auth_provider.dart';

/// Current state of the offline / auto-sync subsystem.
class OfflineSyncState {
  final bool isOnline;
  final bool isSyncing;
  final DateTime? lastSyncAt;
  final int pendingCount;

  const OfflineSyncState({
    this.isOnline = true,
    this.isSyncing = false,
    this.lastSyncAt,
    this.pendingCount = 0,
  });

  OfflineSyncState copyWith({
    bool? isOnline,
    bool? isSyncing,
    DateTime? lastSyncAt,
    int? pendingCount,
  }) {
    return OfflineSyncState(
      isOnline: isOnline ?? this.isOnline,
      isSyncing: isSyncing ?? this.isSyncing,
      lastSyncAt: lastSyncAt ?? this.lastSyncAt,
      pendingCount: pendingCount ?? this.pendingCount,
    );
  }
}

/// Monitors connectivity and triggers a two-way sync with Firestore whenever
/// the device comes back online or when [syncNow] is called.
final offlineSyncProvider =
    StateNotifierProvider<OfflineSyncNotifier, OfflineSyncState>((ref) {
  return OfflineSyncNotifier(ref);
});

class OfflineSyncNotifier extends StateNotifier<OfflineSyncState> {
  final Ref _ref;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

  OfflineSyncNotifier(this._ref) : super(const OfflineSyncState()) {
    _init();
  }

  Future<void> _init() async {
    await DatabaseService().init();
    _updatePendingCount();

    final initialResults = await Connectivity().checkConnectivity();
    _handleConnectivityChange(initialResults);

    _connectivitySubscription =
        Connectivity().onConnectivityChanged.listen(_handleConnectivityChange);
  }

  void _handleConnectivityChange(List<ConnectivityResult> results) {
    final online = results.isNotEmpty &&
        results.any((result) => result != ConnectivityResult.none);
    final wasOnline = state.isOnline;
    state = state.copyWith(isOnline: online);

    if (online && !wasOnline && _ref.read(authProvider) != null) {
      syncNow();
    }
  }

  void _updatePendingCount() {
    state = state.copyWith(
      pendingCount: SyncMetadataService.instance.pendingCount,
    );
  }

  /// Triggers a two-way sync immediately if the user is signed in and the
  /// device is online.
  ///
  /// Returns the sync result, or `null` if no sync was performed.
  Future<SyncResult?> syncNow() async {
    if (state.isSyncing) return null;
    if (_ref.read(authProvider) == null) return null;

    final online = await CloudBackupService.instance.hasNetworkConnection();
    if (!online) {
      state = state.copyWith(isOnline: false);
      return null;
    }

    state = state.copyWith(isSyncing: true);
    try {
      final result = await CloudBackupService.instance.syncAll();
      _updatePendingCount();
      state = state.copyWith(
        isSyncing: false,
        isOnline: true,
        lastSyncAt: result.timestamp,
      );
      return result;
    } catch (e) {
      _updatePendingCount();
      state = state.copyWith(isSyncing: false);
      if (kDebugMode) {
        debugPrint('Offline sync failed: $e');
      }
      rethrow;
    }
  }

  /// Refreshes the pending record count from local metadata.
  void refreshPendingCount() => _updatePendingCount();

  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    super.dispose();
  }
}
