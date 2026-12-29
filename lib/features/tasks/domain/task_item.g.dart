// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TaskItem _$TaskItemFromJson(Map<String, dynamic> json) => _TaskItem(
  id: json['id'] as String,
  title: json['title'] as String,
  createdAt: const EpochConverter().fromJson(json['createdAt'] as num),
  dueDate: _$JsonConverterFromJson<num, DateTime>(
    json['dueDate'],
    const EpochConverter().fromJson,
  ),
  partnerId: json['partnerId'] as String?,
  eventId: json['eventId'] as String?,
  done: json['done'] as bool? ?? false,
);

Map<String, dynamic> _$TaskItemToJson(_TaskItem instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'createdAt': const EpochConverter().toJson(instance.createdAt),
  'dueDate': _$JsonConverterToJson<num, DateTime>(
    instance.dueDate,
    const EpochConverter().toJson,
  ),
  'partnerId': instance.partnerId,
  'eventId': instance.eventId,
  'done': instance.done,
};

Value? _$JsonConverterFromJson<Json, Value>(
  Object? json,
  Value? Function(Json json) fromJson,
) => json == null ? null : fromJson(json as Json);

Json? _$JsonConverterToJson<Json, Value>(
  Value? value,
  Json? Function(Value value) toJson,
) => value == null ? null : toJson(value);
