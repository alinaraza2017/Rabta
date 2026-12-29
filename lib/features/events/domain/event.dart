import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/utils/json_converters.dart';

part 'event.freezed.dart';
part 'event.g.dart';

@freezed
abstract class Event with _$Event {
  @EpochConverter()
  const factory Event({
    required String id,
    required String title,
    required DateTime date,
    @Default('') String venue,
    @Default(0) double budget,
    @Default('') String description,
    @Default(<String>[]) List<String> partnerIds,
  }) = _Event;

  factory Event.fromJson(Map<String, dynamic> json) => _$EventFromJson(json);
}
