import 'package:flutter/foundation.dart';
import '../models/sync_metadata.dart';
import 'package:hive/hive.dart';

/// Tracks per-record sync state for every local Hive box that is backed up to
/// Firestore.
///
/// The service is initialized with the `syncMetadata` Hive box by
/// [DatabaseService]. Callers should use [pause] / [resume] around bulk
/// operations (e.g. cloud restore) so that internal watcher events do not
/// create spurious pending entries.
class SyncMetadataService {
  SyncMetadataService._();
  static final SyncMetadataService instance = SyncMetadataService._();

  Box<SyncMetadata>? _box;
  bool _paused = false;

  bool get isPaused => _paused;

  void init(Box<SyncMetadata> box) {
    _box = box;
  }

  void pause() => _paused = true;

  void resume() => _paused = false;

  String _key(String collection, String docId) => '$collection:$docId';

  /// Records that a local record has been created or updated.
  Future<void> recordUpsert(
    String collection,
    String docId, {
    DateTime? modifiedAt,
  }) async {
    if (_paused || _box == null) return;

    final now = (modifiedAt ?? DateTime.now()).toUtc();
    final key = _key(collection, docId);
    final existing = _box!.get(key);

    if (existing != null) {
      existing.localModifiedAt = now;
      existing.pendingUpload = true;
      existing.pendingDelete = false;
      existing.localDeletedAt = null;
      await existing.save();
    } else {
      await _box!.put(
        key,
        SyncMetadata(
          id: key,
          collection: collection,
          docId: docId,
          localModifiedAt: now,
          pendingUpload: true,
        ),
      );
    }
  }

  /// Records that a local record has been deleted.
  Future<void> recordDelete(
    String collection,
    String docId, {
    DateTime? deletedAt,
  }) async {
    if (_paused || _box == null) return;

    final now = (deletedAt ?? DateTime.now()).toUtc();
    final key = _key(collection, docId);
    final existing = _box!.get(key);

    if (existing != null) {
      existing.pendingDelete = true;
      existing.pendingUpload = false;
      existing.localDeletedAt = now;
      existing.syncedAt = null;
      await existing.save();
    } else {
      await _box!.put(
        key,
        SyncMetadata(
          id: key,
          collection: collection,
          docId: docId,
          localModifiedAt: now,
          localDeletedAt: now,
          pendingUpload: false,
          pendingDelete: true,
        ),
      );
    }
  }

  /// Marks a record as successfully synced with Firestore.
  Future<void> markSynced(
    String collection,
    String docId,
    DateTime syncedAt,
  ) async {
    if (_box == null) return;

    final key = _key(collection, docId);
    final existing = _box!.get(key);

    if (existing != null) {
      existing.pendingUpload = false;
      existing.pendingDelete = false;
      existing.syncedAt = syncedAt.toUtc();
      existing.localDeletedAt = null;
      await existing.save();
    } else {
      await _box!.put(
        key,
        SyncMetadata(
          id: key,
          collection: collection,
          docId: docId,
          localModifiedAt: syncedAt.toUtc(),
          pendingUpload: false,
          pendingDelete: false,
          syncedAt: syncedAt.toUtc(),
        ),
      );
    }
  }

  /// Removes metadata for a record. Used after a cloud deletion has been
  /// applied or when a restored record has been superseded.
  Future<void> remove(String collection, String docId) async {
    if (_box == null) return;
    await _box!.delete(_key(collection, docId));
  }

  SyncMetadata? get(String collection, String docId) {
    if (_box == null) return null;
    return _box!.get(_key(collection, docId));
  }

  List<SyncMetadata> getPendingUploads(String collection) {
    if (_box == null) return [];
    return _box!.values
        .where(
          (m) => m.collection == collection && m.pendingUpload && !m.pendingDelete,
        )
        .toList();
  }

  List<SyncMetadata> getPendingDeletes(String collection) {
    if (_box == null) return [];
    return _box!.values
        .where(
          (m) => m.collection == collection && m.pendingDelete,
        )
        .toList();
  }

  int get pendingCount {
    if (_box == null) return 0;
    return _box!.values
        .where((m) => m.pendingUpload || m.pendingDelete)
        .length;
  }

  Stream<void> watch() {
    return _box?.watch().map((_) {}) ?? const Stream.empty();
  }

  Future<void> clear() async {
    if (_box == null) return;
    await _box!.clear();
  }

  Future<void> debugPrintPending() async {
    if (_box == null || kDebugMode == false) return;
    for (final entry in _box!.values.where((m) => m.pendingUpload || m.pendingDelete)) {
      debugPrint(
        'Pending ${entry.collection}/${entry.docId}: '
        'upload=${entry.pendingUpload} delete=${entry.pendingDelete}',
      );
    }
  }
}
