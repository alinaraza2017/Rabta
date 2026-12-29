// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mou.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Mou _$MouFromJson(Map<String, dynamic> json) => _Mou(
  id: json['id'] as String,
  partnerId: json['partnerId'] as String,
  partnerName: json['partnerName'] as String,
  partnerType: $enumDecode(_$PartnerTypeEnumMap, json['partnerType']),
  organisation: json['organisation'] as String,
  startDate: const EpochConverter().fromJson(json['startDate'] as num),
  endDate: const EpochConverter().fromJson(json['endDate'] as num),
  createdAt: const EpochConverter().fromJson(json['createdAt'] as num),
  eventId: json['eventId'] as String?,
  eventTitle: json['eventTitle'] as String? ?? '',
  deliverables:
      (json['deliverables'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  ourObligations:
      (json['ourObligations'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  partnerObligations:
      (json['partnerObligations'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  terms:
      (json['terms'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  status:
      $enumDecodeNullable(_$MouStatusEnumMap, json['status']) ??
      MouStatus.draft,
  signedAt: _$JsonConverterFromJson<num, DateTime>(
    json['signedAt'],
    const EpochConverter().fromJson,
  ),
);

Map<String, dynamic> _$MouToJson(_Mou instance) => <String, dynamic>{
  'id': instance.id,
  'partnerId': instance.partnerId,
  'partnerName': instance.partnerName,
  'partnerType': _$PartnerTypeEnumMap[instance.partnerType]!,
  'organisation': instance.organisation,
  'startDate': const EpochConverter().toJson(instance.startDate),
  'endDate': const EpochConverter().toJson(instance.endDate),
  'createdAt': const EpochConverter().toJson(instance.createdAt),
  'eventId': instance.eventId,
  'eventTitle': instance.eventTitle,
  'deliverables': instance.deliverables,
  'ourObligations': instance.ourObligations,
  'partnerObligations': instance.partnerObligations,
  'terms': instance.terms,
  'status': _$MouStatusEnumMap[instance.status]!,
  'signedAt': _$JsonConverterToJson<num, DateTime>(
    instance.signedAt,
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

const _$MouStatusEnumMap = {
  MouStatus.draft: 'draft',
  MouStatus.sent: 'sent',
  MouStatus.signed: 'signed',
};

Value? _$JsonConverterFromJson<Json, Value>(
  Object? json,
  Value? Function(Json json) fromJson,
) => json == null ? null : fromJson(json as Json);

Json? _$JsonConverterToJson<Json, Value>(
  Value? value,
  Json? Function(Value value) toJson,
) => value == null ? null : toJson(value);
