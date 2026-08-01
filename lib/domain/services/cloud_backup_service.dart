import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/stubs/firebase_auth_stub.dart';

import '../../data/local/backup_dirty_tracker.dart';
import '../../data/local/database_service.dart';
import '../../data/local/sync_metadata_service.dart';
import '../../data/models/audit_log_model.dart';
import '../../data/models/category_model.dart';
import '../../data/models/company_model.dart';
import '../../data/models/credit_note_model.dart';
import '../../data/models/customer_model.dart';
import '../../data/models/debit_note_model.dart';
import '../../data/models/delivery_challan_model.dart';
import '../../data/models/expense_model.dart';
import '../../data/models/invoice_model.dart';
import '../../data/models/product_model.dart';
import '../../data/models/purchase_invoice_model.dart';
import '../../data/models/stock_adjustment_model.dart';

const int _schemaVersion = 1;
const int _batchSize = 400;

class BackupResult {
  final DateTime timestamp;
  final Map<String, int> counts;
  final bool settingsBackedUp;

  const BackupResult({
    required this.timestamp,
    required this.counts,
    required this.settingsBackedUp,
  });

  int get total => counts.values.fold(0, (a, b) => a + b);
}

class RestoreResult {
  final DateTime timestamp;
  final Map<String, int> counts;
  final bool settingsRestored;

  const RestoreResult({
    required this.timestamp,
    required this.counts,
    required this.settingsRestored,
  });

  int get total => counts.values.fold(0, (a, b) => a + b);
}

class SyncResult {
  final DateTime timestamp;
  final Map<String, int> uploaded;
  final Map<String, int> downloaded;
  final Map<String, int> deleted;
  final bool settingsSynced;

  const SyncResult({
    required this.timestamp,
    required this.uploaded,
    required this.downloaded,
    required this.deleted,
    required this.settingsSynced,
  });

  int get totalUploaded => uploaded.values.fold(0, (a, b) => a + b);
  int get totalDownloaded => downloaded.values.fold(0, (a, b) => a + b);
  int get totalDeleted => deleted.values.fold(0, (a, b) => a + b);
  int get totalChanges => totalUploaded + totalDownloaded + totalDeleted;
}

class _CollectionConfig<T> {
  final String name;
  final Box<T> Function(DatabaseService db) box;
  // Use a dynamic parameter so the stored function can be shared across
  // differently-typed collections without runtime cast failures.
  final Map<String, dynamic> Function(dynamic) toJson;
  final T Function(Map<String, dynamic>) fromJson;

  const _CollectionConfig({
    required this.name,
    required this.box,
    required this.toJson,
    required this.fromJson,
  });
}

/// Generic helper that calls [toJson] on any object. Kept top-level so its
/// parameter type is truly `dynamic`, avoiding contravariant function casts
/// when stored in [_CollectionConfig.toJson].
Map<String, dynamic> _modelToJson(dynamic model) => model.toJson();

class _CollectionSyncResult {
  final int uploaded;
  final int downloaded;
  final int deleted;

  const _CollectionSyncResult({
    this.uploaded = 0,
    this.downloaded = 0,
    this.deleted = 0,
  });
}

/// Backs up and restores local Hive data + SharedPreferences to Cloud Firestore.
///
/// Every document is stored under `users/{uid}/...` so data is scoped to the
/// signed-in Firebase user.
class CloudBackupService {
  CloudBackupService._();
  static final CloudBackupService instance = CloudBackupService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  static const _settingsKeys = <String, String>{
    'isDarkMode': 'bool',
    'app_locale': 'string',
    'apply_app_language_to_bills': 'bool',
    'dashboard_enabled_options': 'stringList',
    'subscription_tier': 'int',
    'subscription_duration': 'int',
    'subscription_start': 'int',
    'subscription_expiry': 'int',
    'app_security_pin': 'string',
    'app_pin_enabled': 'bool',
    'reminders_enabled': 'bool',
    'thermal_paper_width': 'int',
  };

  List<_CollectionConfig<dynamic>> _collections(DatabaseService db) => [
    _CollectionConfig<CompanyModel>(
      name: 'companies',
      box: (db) => db.companyBox,
      toJson: _modelToJson,
      fromJson: CompanyModel.fromJson,
    ),
    _CollectionConfig<CustomerModel>(
      name: 'customers',
      box: (db) => db.customerBox,
      toJson: _modelToJson,
      fromJson: CustomerModel.fromJson,
    ),
    _CollectionConfig<ProductModel>(
      name: 'products',
      box: (db) => db.productBox,
      toJson: _modelToJson,
      fromJson: ProductModel.fromJson,
    ),
    _CollectionConfig<InvoiceModel>(
      name: 'invoices',
      box: (db) => db.invoiceBox,
      toJson: _modelToJson,
      fromJson: InvoiceModel.fromJson,
    ),
    _CollectionConfig<PurchaseInvoiceModel>(
      name: 'purchaseInvoices',
      box: (db) => db.purchaseInvoiceBox,
      toJson: _modelToJson,
      fromJson: PurchaseInvoiceModel.fromJson,
    ),
    _CollectionConfig<ExpenseModel>(
      name: 'expenses',
      box: (db) => db.expenseBox,
      toJson: _modelToJson,
      fromJson: ExpenseModel.fromJson,
    ),
    _CollectionConfig<CategoryModel>(
      name: 'categories',
      box: (db) => db.categoryBox,
      toJson: _modelToJson,
      fromJson: CategoryModel.fromJson,
    ),
    _CollectionConfig<CreditNoteModel>(
      name: 'creditNotes',
      box: (db) => db.creditNoteBox,
      toJson: _modelToJson,
      fromJson: CreditNoteModel.fromJson,
    ),
    _CollectionConfig<DebitNoteModel>(
      name: 'debitNotes',
      box: (db) => db.debitNoteBox,
      toJson: _modelToJson,
      fromJson: DebitNoteModel.fromJson,
    ),
    _CollectionConfig<StockAdjustmentModel>(
      name: 'stockAdjustments',
      box: (db) => db.stockAdjustmentBox,
      toJson: _modelToJson,
      fromJson: StockAdjustmentModel.fromJson,
    ),
    _CollectionConfig<DeliveryChallanModel>(
      name: 'deliveryChallans',
      box: (db) => db.deliveryChallanBox,
      toJson: _modelToJson,
      fromJson: DeliveryChallanModel.fromJson,
    ),
    _CollectionConfig<AuditLogModel>(
      name: 'auditLogs',
      box: (db) => db.auditLogBox,
      toJson: _modelToJson,
      fromJson: AuditLogModel.fromJson,
    ),
  ];

  String? get _userId => _auth.currentUser?.uid;

  DocumentReference<Map<String, dynamic>> get _userDoc {
    final uid = _userId;
    if (uid == null) {
      throw Exception('User must be signed in to use cloud backup.');
    }
    return _firestore.collection('users').doc(uid);
  }

  DocumentReference<Map<String, dynamic>> get _metadataDoc =>
      _userDoc.collection('metadata').doc('lastBackup');

  DocumentReference<Map<String, dynamic>> get _settingsDoc =>
      _userDoc.collection('settings').doc('app');

  /// Returns `true` if the device currently has a network connection.
  Future<bool> hasNetworkConnection() async {
    final results = await Connectivity().checkConnectivity();
    return results.isNotEmpty &&
        results.any((result) => result != ConnectivityResult.none);
  }

  /// Uploads every local box and settings to Firestore.
  Future<BackupResult> backupAll() async {
    final db = DatabaseService();
    final counts = <String, int>{};

    SyncMetadataService.instance.pause();
    BackupDirtyTracker.instance.pause();
    try {
      for (final config in _collections(db)) {
        counts[config.name] = await _backupCollection(db, config);
        await _markCollectionSynced(db, config);
      }

      await _backupSettings();
      await _writeMetadata();
      BackupDirtyTracker.instance.clearAll();
    } finally {
      SyncMetadataService.instance.resume();
      BackupDirtyTracker.instance.resume();
    }

    return BackupResult(
      timestamp: DateTime.now().toUtc(),
      counts: counts,
      settingsBackedUp: true,
    );
  }

  /// Uploads only boxes marked dirty since the last backup.
  ///
  /// Settings are always included because they are small and change frequently.
  Future<BackupResult> backupDirty() async {
    final db = DatabaseService();
    final dirty = BackupDirtyTracker.instance.dirtyBoxes;
    final counts = <String, int>{};

    SyncMetadataService.instance.pause();
    BackupDirtyTracker.instance.pause();
    try {
      if (dirty.isEmpty) {
        await _backupSettings();
        await _writeMetadata();
        return BackupResult(
          timestamp: DateTime.now().toUtc(),
          counts: counts,
          settingsBackedUp: true,
        );
      }

      for (final config in _collections(db)) {
        if (dirty.contains(config.name)) {
          counts[config.name] = await _backupCollection(db, config);
          await _markCollectionSynced(db, config);
          BackupDirtyTracker.instance.clearBox(config.name);
        }
      }

      await _backupSettings();
      await _writeMetadata();
      BackupDirtyTracker.instance.clearSettings();

      return BackupResult(
        timestamp: DateTime.now().toUtc(),
        counts: counts,
        settingsBackedUp: true,
      );
    } finally {
      SyncMetadataService.instance.resume();
      BackupDirtyTracker.instance.resume();
    }
  }

  Future<int> _backupCollection(
    DatabaseService db,
    _CollectionConfig<dynamic> config,
  ) async {
    final box = config.box(db);
    final values = box.values.toList();
    final collection = _userDoc.collection(config.name);

    // Remove cloud documents that no longer exist locally so deletions are
    // propagated to the backup.
    final existing = await collection.get();
    final localIds = values
        .map((item) => (item as dynamic).id as String?)
        .where((id) => id != null && id.isNotEmpty)
        .cast<String>()
        .toSet();

    WriteBatch? deleteBatch;
    var deleteOps = 0;
    for (final doc in existing.docs) {
      if (localIds.contains(doc.id)) continue;
      deleteBatch ??= _firestore.batch();
      deleteBatch.delete(doc.reference);
      deleteOps++;
      if (deleteOps >= _batchSize) {
        await deleteBatch.commit();
        deleteBatch = null;
        deleteOps = 0;
      }
    }
    if (deleteBatch != null) await deleteBatch.commit();

    if (values.isEmpty) return 0;

    var count = 0;
    WriteBatch? batch;
    var batchOps = 0;

    final now = DateTime.now().toUtc();
    for (final item in values) {
      final id = (item as dynamic).id as String?;
      if (id == null || id.isEmpty) continue;

      batch ??= _firestore.batch();
      batch.set(
        collection.doc(id),
        _withSyncFields(config.toJson(item), now),
      );
      count++;
      batchOps++;

      if (batchOps >= _batchSize) {
        await batch.commit();
        batch = null;
        batchOps = 0;
      }
    }

    if (batch != null) await batch.commit();

    return count;
  }

  Future<void> _backupSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final data = <String, dynamic>{};

    for (final entry in _settingsKeys.entries) {
      final key = entry.key;
      final type = entry.value;
      switch (type) {
        case 'bool':
          final value = prefs.getBool(key);
          if (value != null) data[key] = value;
          break;
        case 'string':
          final value = prefs.getString(key);
          if (value != null) data[key] = value;
          break;
        case 'int':
          final value = prefs.getInt(key);
          if (value != null) data[key] = value;
          break;
        case 'stringList':
          final value = prefs.getStringList(key);
          if (value != null) data[key] = value;
          break;
      }
    }

    await _settingsDoc.set(data);
  }

  Future<void> _writeMetadata() async {
    await _metadataDoc.set({
      'schemaVersion': _schemaVersion,
      'backedUpAt': DateTime.now().toUtc().toIso8601String(),
    });
  }

  /// Downloads the user's data from Firestore and replaces local data.
  Future<RestoreResult> restoreAll() async {
    final db = DatabaseService();
    final counts = <String, int>{};

    final metadata = await _metadataDoc.get();
    if (!metadata.exists) {
      throw Exception('No cloud backup found for this account.');
    }
    final cloudSchema = (metadata.data()?['schemaVersion'] as int?) ?? 1;
    if (cloudSchema > _schemaVersion) {
      throw Exception(
        'Cloud backup was created with a newer app version. Please update the app before restoring.',
      );
    }
    final backedUpAt = _parseDateTime(metadata.data()?['backedUpAt']) ??
        DateTime.now().toUtc();

    SyncMetadataService.instance.pause();
    BackupDirtyTracker.instance.pause();
    try {
      await db.clearAllBoxes();

      for (final config in _collections(db)) {
        counts[config.name] = await _restoreCollection(db, config);
        await _markCollectionSynced(db, config, backedUpAt);
      }

      await _restoreSettings();
      BackupDirtyTracker.instance.clearAll();

      return RestoreResult(
        timestamp: DateTime.now().toUtc(),
        counts: counts,
        settingsRestored: true,
      );
    } finally {
      SyncMetadataService.instance.resume();
      BackupDirtyTracker.instance.resume();
    }
  }

  Future<int> _restoreCollection(
    DatabaseService db,
    _CollectionConfig<dynamic> config,
  ) async {
    final snapshot = await _userDoc.collection(config.name).get();
    if (snapshot.docs.isEmpty) return 0;

    final box = config.box(db);
    final entries = <String, dynamic>{};

    for (final doc in snapshot.docs) {
      try {
        entries[doc.id] = config.fromJson(doc.data());
      } catch (e) {
        debugPrint('Failed to restore ${config.name}/${doc.id}: $e');
      }
    }

    await box.putAll(entries.cast<String, dynamic>());
    return entries.length;
  }

  Future<void> _restoreSettings() async {
    final doc = await _settingsDoc.get();
    if (!doc.exists) return;

    final data = doc.data();
    if (data == null) return;

    final prefs = await SharedPreferences.getInstance();
    for (final entry in _settingsKeys.entries) {
      final key = entry.key;
      final type = entry.value;
      final value = data[key];

      if (value == null) {
        await prefs.remove(key);
        continue;
      }

      switch (type) {
        case 'bool':
          await prefs.setBool(key, value as bool);
          break;
        case 'string':
          await prefs.setString(key, value as String);
          break;
        case 'int':
          await prefs.setInt(key, (value as num).toInt());
          break;
        case 'stringList':
          await prefs.setStringList(key, (value as List).cast<String>());
          break;
      }
    }
  }

  /// Two-way sync with Firestore using per-record metadata and last-write-wins
  /// conflict resolution.
  ///
  /// Pending local uploads/deletes are pushed first. Then any cloud records
  /// that are newer than the local copy are downloaded. Cloud deletions are
  /// propagated when the local record was previously known to exist in the
  /// cloud.
  Future<SyncResult> syncAll() async {
    if (!await hasNetworkConnection()) {
      throw Exception('No internet connection.');
    }

    final db = DatabaseService();
    final uploaded = <String, int>{};
    final downloaded = <String, int>{};
    final deleted = <String, int>{};

    SyncMetadataService.instance.pause();
    BackupDirtyTracker.instance.pause();
    try {
      final syncTimestamp = DateTime.now().toUtc();
      for (final config in _collections(db)) {
        final result = await _syncCollection(db, config);
        uploaded[config.name] = result.uploaded;
        downloaded[config.name] = result.downloaded;
        deleted[config.name] = result.deleted;
        // Ensure every local record has a baseline sync timestamp so future
        // cloud changes/deletions can be detected reliably.
        await _markCollectionSynced(db, config, syncTimestamp);
      }

      await _backupSettings();
      await _writeMetadata();
      BackupDirtyTracker.instance.clearAll();
    } finally {
      SyncMetadataService.instance.resume();
      BackupDirtyTracker.instance.resume();
    }

    return SyncResult(
      timestamp: DateTime.now().toUtc(),
      uploaded: uploaded,
      downloaded: downloaded,
      deleted: deleted,
      settingsSynced: true,
    );
  }

  Future<_CollectionSyncResult> _syncCollection(
    DatabaseService db,
    _CollectionConfig<dynamic> config,
  ) async {
    final box = config.box(db);
    final collectionRef = _userDoc.collection(config.name);
    final now = DateTime.now().toUtc();

    var uploaded = 0;
    var downloaded = 0;
    var deleted = 0;

    // 1. Push local deletions first.
    final pendingDeletes = SyncMetadataService.instance.getPendingDeletes(config.name);
    WriteBatch? deleteBatch;
    var deleteOps = 0;
    for (final meta in pendingDeletes) {
      deleteBatch ??= _firestore.batch();
      deleteBatch.delete(collectionRef.doc(meta.docId));
      deleteOps++;
      if (deleteOps >= _batchSize) {
        await deleteBatch.commit();
        deleteBatch = null;
        deleteOps = 0;
      }
      await SyncMetadataService.instance.remove(config.name, meta.docId);
      deleted++;
    }
    if (deleteBatch != null) await deleteBatch.commit();

    // 2. Push pending uploads and resolve conflicts using last-write-wins.
    final pendingUploads = SyncMetadataService.instance.getPendingUploads(config.name);
    for (final meta in pendingUploads) {
      final local = box.get(meta.docId);
      if (local == null) {
        await SyncMetadataService.instance.remove(config.name, meta.docId);
        continue;
      }

      final docRef = collectionRef.doc(meta.docId);
      final cloudSnap = await docRef.get();

      if (!cloudSnap.exists) {
        await docRef.set(_withSyncFields(config.toJson(local), now));
        await SyncMetadataService.instance.markSynced(config.name, meta.docId, now);
        uploaded++;
        continue;
      }

      final cloudData = cloudSnap.data()!;
      final cloudModified = _parseDateTime(cloudData['_modifiedAt']) ??
          _parseDateTime(cloudData['_syncedAt']) ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);

      if (meta.localModifiedAt.isAfter(cloudModified)) {
        await docRef.set(_withSyncFields(config.toJson(local), now));
        await SyncMetadataService.instance.markSynced(config.name, meta.docId, now);
        uploaded++;
      } else {
        final cloudObj = config.fromJson(cloudData);
        await box.put(meta.docId, cloudObj);
        final cloudSynced = _parseDateTime(cloudData['_syncedAt']) ?? now;
        await SyncMetadataService.instance.markSynced(config.name, meta.docId, cloudSynced);
        downloaded++;
      }
    }

    // 3. Download new cloud records and records that changed on another device.
    final cloudSnapshot = await collectionRef.get();
    final cloudIds = <String>{};
    for (final doc in cloudSnapshot.docs) {
      final id = doc.id;
      cloudIds.add(id);
      final local = box.get(id);
      final meta = SyncMetadataService.instance.get(config.name, id);
      final cloudData = doc.data();
      final cloudModified = _parseDateTime(cloudData['_modifiedAt']) ??
          _parseDateTime(cloudData['_syncedAt']);

      if (local == null) {
        // Do not recreate a record that was just deleted locally.
        if (meta?.pendingDelete == true) continue;
        final cloudObj = config.fromJson(cloudData);
        await box.put(id, cloudObj);
        final cloudSynced = _parseDateTime(cloudData['_syncedAt']) ?? now;
        await SyncMetadataService.instance.markSynced(config.name, id, cloudSynced);
        downloaded++;
      } else if (meta != null &&
          !meta.pendingUpload &&
          !meta.pendingDelete &&
          cloudModified != null &&
          cloudModified.isAfter(meta.syncedAt ?? DateTime.fromMillisecondsSinceEpoch(0, isUtc: true))) {
        final cloudObj = config.fromJson(cloudData);
        await box.put(id, cloudObj);
        final cloudSynced = _parseDateTime(cloudData['_syncedAt']) ?? now;
        await SyncMetadataService.instance.markSynced(config.name, id, cloudSynced);
        downloaded++;
      }
    }

    // 4. Apply cloud deletions for records that were previously synced.
    for (final localKey in box.keys.cast<String>()) {
      if (cloudIds.contains(localKey)) continue;
      final meta = SyncMetadataService.instance.get(config.name, localKey);
      if (meta != null &&
          !meta.pendingUpload &&
          !meta.pendingDelete &&
          meta.syncedAt != null) {
        await box.delete(localKey);
        await SyncMetadataService.instance.remove(config.name, localKey);
        deleted++;
      }
    }

    return _CollectionSyncResult(
      uploaded: uploaded,
      downloaded: downloaded,
      deleted: deleted,
    );
  }

  Map<String, dynamic> _withSyncFields(
    Map<String, dynamic> data,
    DateTime timestamp,
  ) {
    final syncedAt = timestamp.toIso8601String();
    return <String, dynamic>{
      ...data,
      '_syncedAt': syncedAt,
      '_modifiedAt': syncedAt,
    };
  }

  Future<void> _markCollectionSynced(
    DatabaseService db,
    _CollectionConfig<dynamic> config, [
    DateTime? syncedAt,
  ]) async {
    final timestamp = (syncedAt ?? DateTime.now()).toUtc();
    final box = config.box(db);
    for (final key in box.keys.cast<String>()) {
      await SyncMetadataService.instance.markSynced(config.name, key, timestamp);
    }
  }

  DateTime? _parseDateTime(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value.toUtc();
    if (value is Timestamp) return value.toDate().toUtc();
    if (value is String) return DateTime.tryParse(value)?.toUtc();
    if (value is num) {
      return DateTime.fromMillisecondsSinceEpoch(value.toInt(), isUtc: true);
    }
    return null;
  }
}
