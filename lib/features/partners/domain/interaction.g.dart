// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'interaction.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Interaction _$InteractionFromJson(Map<String, dynamic> json) => _Interaction(
  id: json['id'] as String,
  partnerId: json['partnerId'] as String,
  partnerName: json['partnerName'] as String,
  channel: $enumDecode(_$ChannelEnumMap, json['channel']),
  date: const EpochConverter().fromJson(json['date'] as num),
  direction:
      $enumDecodeNullable(_$DirectionEnumMap, json['direction']) ??
      Direction.outbound,
  note: json['note'] as String? ?? '',
);

Map<String, dynamic> _$InteractionToJson(_Interaction instance) =>
    <String, dynamic>{
      'id': instance.id,
      'partnerId': instance.partnerId,
      'partnerName': instance.partnerName,
      'channel': _$ChannelEnumMap[instance.channel]!,
      'date': const EpochConverter().toJson(instance.date),
      'direction': _$DirectionEnumMap[instance.direction]!,
      'note': instance.note,
    };

const _$ChannelEnumMap = {
  Channel.whatsapp: 'whatsapp',
  Channel.email: 'email',
  Channel.instagram: 'instagram',
  Channel.call: 'call',
  Channel.meeting: 'meeting',
};

const _$DirectionEnumMap = {
  Direction.outbound: 'outbound',
  Direction.inbound: 'inbound',
};
