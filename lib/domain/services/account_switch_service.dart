import 'dart:developer';

import '../../data/local/backup_dirty_tracker.dart';
import '../../data/local/database_service.dart';
import '../../data/local/sync_metadata_service.dart';
import 'cloud_backup_service.dart';

/// Handles data isolation when switching Firebase accounts.
///
/// - On sign-out: clears all local Hive data so the next account does not see
///   the previous account's records.
/// - On sign-in: tries to restore the new account's cloud backup. If Firestore
///   is unreachable or no backup exists, the app starts fresh for that account.
class AccountSwitchService {
  AccountSwitchService._();
  static final AccountSwitchService instance = AccountSwitchService._();

  /// Clears all local account data. Call this before completing sign-out.
  Future<void> clearLocalAccountData() async {
    BackupDirtyTracker.instance.pause();
    SyncMetadataService.instance.pause();
    try {
      final db = DatabaseService();
      await db.clearAll();
      await SyncMetadataService.instance.clear();
      BackupDirtyTracker.instance.clearAll();
    } catch (e, s) {
      log('Failed to clear local account data: $e', stackTrace: s);
      rethrow;
    } finally {
      BackupDirtyTracker.instance.resume();
      SyncMetadataService.instance.resume();
    }
  }

  /// Restores the signed-in account's data from the cloud.
  ///
  /// If Firestore is unreachable or no backup exists, the app starts fresh
  /// (default company + categories will be seeded by [DatabaseService.init]).
  Future<void> restoreAccountData(String uid) async {
    try {
      BackupDirtyTracker.instance.pause();
      SyncMetadataService.instance.pause();

      final db = DatabaseService();
      await db.clearAll();
      await SyncMetadataService.instance.clear();
      BackupDirtyTracker.instance.clearAll();

      try {
        await CloudBackupService.instance.restoreAll();
        log('Cloud restore completed for uid=$uid');
      } catch (e) {
        log('Cloud restore failed for uid=$uid: $e');
        // No cloud backup or offline. Seed default categories and company
        // so the account has a usable starting state.
        final db = DatabaseService();
        await db.seedCategories();
        await db.createDefaultCompany();
      }
    } catch (e, s) {
      log('Failed to restore account data: $e', stackTrace: s);
    } finally {
      BackupDirtyTracker.instance.resume();
      SyncMetadataService.instance.resume();
    }
  }
}
