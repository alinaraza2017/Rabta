// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_document.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AppDocument _$AppDocumentFromJson(Map<String, dynamic> json) => _AppDocument(
  id: json['id'] as String,
  name: json['name'] as String,
  ownerType: $enumDecode(_$DocumentOwnerEnumMap, json['ownerType']),
  ownerId: json['ownerId'] as String,
  storagePath: json['storagePath'] as String,
  size: (json['size'] as num).toInt(),
  uploadedAt: const EpochConverter().fromJson(json['uploadedAt'] as num),
);

Map<String, dynamic> _$AppDocumentToJson(_AppDocument instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'ownerType': _$DocumentOwnerEnumMap[instance.ownerType]!,
      'ownerId': instance.ownerId,
      'storagePath': instance.storagePath,
      'size': instance.size,
      'uploadedAt': const EpochConverter().toJson(instance.uploadedAt),
    };

const _$DocumentOwnerEnumMap = {
  DocumentOwner.partner: 'partner',
  DocumentOwner.event: 'event',
  DocumentOwner.mou: 'mou',
};
