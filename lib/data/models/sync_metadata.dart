import 'package:hive/hive.dart';
import 'package:json_annotation/json_annotation.dart';

part 'sync_metadata.g.dart';

/// Per-record sync metadata used by the offline-first auto-sync engine.
///
/// Each entry tracks whether a local record has been uploaded to Firestore,
/// whether it has been deleted locally, and when the last successful sync
/// occurred. Records are keyed as `{collection}:{docId}`.
@HiveType(typeId: 17)
@JsonSerializable()
class SyncMetadata extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String collection;

  @HiveField(2)
  String docId;

  /// Last time the local record was modified (UTC).
  @HiveField(3)
  DateTime localModifiedAt;

  /// When the local record was deleted, if applicable (UTC).
  @HiveField(4)
  DateTime? localDeletedAt;

  /// True if the local record has changes that have not been uploaded.
  @HiveField(5)
  bool pendingUpload;

  /// True if the local record was deleted and the deletion was not uploaded.
  @HiveField(6)
  bool pendingDelete;

  /// Time this record was last known to be in sync with Firestore (UTC).
  @HiveField(7)
  DateTime? syncedAt;

  SyncMetadata({
    required this.id,
    required this.collection,
    required this.docId,
    required this.localModifiedAt,
    this.localDeletedAt,
    this.pendingUpload = true,
    this.pendingDelete = false,
    this.syncedAt,
  });

  SyncMetadata copyWith({
    String? id,
    String? collection,
    String? docId,
    DateTime? localModifiedAt,
    DateTime? localDeletedAt,
    bool? pendingUpload,
    bool? pendingDelete,
    DateTime? syncedAt,
  }) {
    return SyncMetadata(
      id: id ?? this.id,
      collection: collection ?? this.collection,
      docId: docId ?? this.docId,
      localModifiedAt: localModifiedAt ?? this.localModifiedAt,
      localDeletedAt: localDeletedAt ?? this.localDeletedAt,
      pendingUpload: pendingUpload ?? this.pendingUpload,
      pendingDelete: pendingDelete ?? this.pendingDelete,
      syncedAt: syncedAt ?? this.syncedAt,
    );
  }

  factory SyncMetadata.fromJson(Map<String, dynamic> json) =>
      _$SyncMetadataFromJson(json);

  Map<String, dynamic> toJson() => _$SyncMetadataToJson(this);
}
