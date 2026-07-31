// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_metadata.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SyncMetadataAdapter extends TypeAdapter<SyncMetadata> {
  @override
  final int typeId = 17;

  @override
  SyncMetadata read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SyncMetadata(
      id: fields[0] as String,
      collection: fields[1] as String,
      docId: fields[2] as String,
      localModifiedAt: fields[3] as DateTime,
      localDeletedAt: fields[4] as DateTime?,
      pendingUpload: fields[5] as bool,
      pendingDelete: fields[6] as bool,
      syncedAt: fields[7] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, SyncMetadata obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.collection)
      ..writeByte(2)
      ..write(obj.docId)
      ..writeByte(3)
      ..write(obj.localModifiedAt)
      ..writeByte(4)
      ..write(obj.localDeletedAt)
      ..writeByte(5)
      ..write(obj.pendingUpload)
      ..writeByte(6)
      ..write(obj.pendingDelete)
      ..writeByte(7)
      ..write(obj.syncedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SyncMetadataAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SyncMetadata _$SyncMetadataFromJson(Map<String, dynamic> json) => SyncMetadata(
      id: json['id'] as String,
      collection: json['collection'] as String,
      docId: json['docId'] as String,
      localModifiedAt: DateTime.parse(json['localModifiedAt'] as String),
      localDeletedAt: json['localDeletedAt'] == null
          ? null
          : DateTime.parse(json['localDeletedAt'] as String),
      pendingUpload: json['pendingUpload'] as bool? ?? true,
      pendingDelete: json['pendingDelete'] as bool? ?? false,
      syncedAt: json['syncedAt'] == null
          ? null
          : DateTime.parse(json['syncedAt'] as String),
    );

Map<String, dynamic> _$SyncMetadataToJson(SyncMetadata instance) =>
    <String, dynamic>{
      'id': instance.id,
      'collection': instance.collection,
      'docId': instance.docId,
      'localModifiedAt': instance.localModifiedAt.toIso8601String(),
      'localDeletedAt': instance.localDeletedAt?.toIso8601String(),
      'pendingUpload': instance.pendingUpload,
      'pendingDelete': instance.pendingDelete,
      'syncedAt': instance.syncedAt?.toIso8601String(),
    };
