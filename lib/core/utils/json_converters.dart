import 'package:json_annotation/json_annotation.dart';

/// Stores dates as epoch milliseconds: sortable and range-queryable in
/// Firestore while keeping the domain layer free of Firestore's `Timestamp`.
class EpochConverter implements JsonConverter<DateTime, num> {
  const EpochConverter();

  @override
  DateTime fromJson(num json) =>
      DateTime.fromMillisecondsSinceEpoch(json.toInt());

  @override
  num toJson(DateTime object) => object.millisecondsSinceEpoch;
}
