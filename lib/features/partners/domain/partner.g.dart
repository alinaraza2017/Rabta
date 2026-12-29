// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'partner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Partner _$PartnerFromJson(Map<String, dynamic> json) => _Partner(
  id: json['id'] as String,
  name: json['name'] as String,
  type: $enumDecode(
    _$PartnerTypeEnumMap,
    json['type'],
    unknownValue: PartnerType.other,
  ),
  createdAt: const EpochConverter().fromJson(json['createdAt'] as num),
  contactPerson: json['contactPerson'] as String? ?? '',
  phone: json['phone'] as String? ?? '',
  email: json['email'] as String? ?? '',
  instagramUrl: json['instagramUrl'] as String? ?? '',
  linkedinUrl: json['linkedinUrl'] as String? ?? '',
  city: json['city'] as String? ?? '',
  tags:
      (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  notes: json['notes'] as String? ?? '',
  stage:
      $enumDecodeNullable(
        _$StageIdEnumMap,
        json['stage'],
        unknownValue: StageId.toContact,
      ) ??
      StageId.toContact,
  lastContactAt: _$JsonConverterFromJson<num, DateTime>(
    json['lastContactAt'],
    const EpochConverter().fromJson,
  ),
  lastReplyAt: _$JsonConverterFromJson<num, DateTime>(
    json['lastReplyAt'],
    const EpochConverter().fromJson,
  ),
  nextFollowUpAt: _$JsonConverterFromJson<num, DateTime>(
    json['nextFollowUpAt'],
    const EpochConverter().fromJson,
  ),
);

Map<String, dynamic> _$PartnerToJson(_Partner instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'type': _$PartnerTypeEnumMap[instance.type]!,
  'createdAt': const EpochConverter().toJson(instance.createdAt),
  'contactPerson': instance.contactPerson,
  'phone': instance.phone,
  'email': instance.email,
  'instagramUrl': instance.instagramUrl,
  'linkedinUrl': instance.linkedinUrl,
  'city': instance.city,
  'tags': instance.tags,
  'notes': instance.notes,
  'stage': _$StageIdEnumMap[instance.stage]!,
  'lastContactAt': _$JsonConverterToJson<num, DateTime>(
    instance.lastContactAt,
    const EpochConverter().toJson,
  ),
  'lastReplyAt': _$JsonConverterToJson<num, DateTime>(
    instance.lastReplyAt,
    const EpochConverter().toJson,
  ),
  'nextFollowUpAt': _$JsonConverterToJson<num, DateTime>(
    instance.nextFollowUpAt,
    const EpochConverter().toJson,
  ),
};

const _$PartnerTypeEnumMap = {
  PartnerType.university: 'university',
  PartnerType.foodBrand: 'foodBrand',
  PartnerType.techCompany: 'techCompany',
  PartnerType.society: 'society',
  PartnerType.other: 'other',
};

const _$StageIdEnumMap = {
  StageId.toContact: 'toContact',
  StageId.contacted: 'contacted',
  StageId.replied: 'replied',
  StageId.negotiating: 'negotiating',
  StageId.mouSigned: 'mouSigned',
  StageId.delivered: 'delivered',
  StageId.lost: 'lost',
};

Value? _$JsonConverterFromJson<Json, Value>(
  Object? json,
  Value? Function(Json json) fromJson,
) => json == null ? null : fromJson(json as Json);

Json? _$JsonConverterToJson<Json, Value>(
  Value? value,
  Json? Function(Value value) toJson,
) => value == null ? null : toJson(value);
