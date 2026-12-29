// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_profile.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UserProfile _$UserProfileFromJson(Map<String, dynamic> json) => _UserProfile(
  uid: json['uid'] as String,
  email: json['email'] as String,
  name: json['name'] as String? ?? '',
  organisation: json['organisation'] as String? ?? '',
  niche: json['niche'] as String? ?? '',
  city: json['city'] as String? ?? '',
  plan:
      $enumDecodeNullable(
        _$PlanIdEnumMap,
        json['plan'],
        unknownValue: PlanId.free,
      ) ??
      PlanId.free,
);

Map<String, dynamic> _$UserProfileToJson(_UserProfile instance) =>
    <String, dynamic>{
      'uid': instance.uid,
      'email': instance.email,
      'name': instance.name,
      'organisation': instance.organisation,
      'niche': instance.niche,
      'city': instance.city,
      'plan': _$PlanIdEnumMap[instance.plan]!,
    };

const _$PlanIdEnumMap = {
  PlanId.free: 'free',
  PlanId.pro: 'pro',
  PlanId.team: 'team',
};
