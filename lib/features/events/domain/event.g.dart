// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'event.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Event _$EventFromJson(Map<String, dynamic> json) => _Event(
  id: json['id'] as String,
  title: json['title'] as String,
  date: const EpochConverter().fromJson(json['date'] as num),
  venue: json['venue'] as String? ?? '',
  budget: (json['budget'] as num?)?.toDouble() ?? 0,
  description: json['description'] as String? ?? '',
  partnerIds:
      (json['partnerIds'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
);

Map<String, dynamic> _$EventToJson(_Event instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'date': const EpochConverter().toJson(instance.date),
  'venue': instance.venue,
  'budget': instance.budget,
  'description': instance.description,
  'partnerIds': instance.partnerIds,
};
