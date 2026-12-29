import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/utils/dates.dart';
import '../../../core/utils/json_converters.dart';
import '../../pipeline/domain/stage_id.dart';

part 'partner.freezed.dart';
part 'partner.g.dart';

enum PartnerType {
  university('University'),
  foodBrand('Food Brand'),
  techCompany('Tech Company'),
  society('Society'),
  other('Other');

  const PartnerType(this.label);
  final String label;
}

@freezed
abstract class Partner with _$Partner {
  @EpochConverter()
  const factory Partner({
    required String id,
    required String name,
    @JsonKey(unknownEnumValue: PartnerType.other) required PartnerType type,
    required DateTime createdAt,
    @Default('') String contactPerson,
    @Default('') String phone,
    @Default('') String email,
    @Default('') String instagramUrl,
    @Default('') String linkedinUrl,
    @Default('') String city,
    @Default(<String>[]) List<String> tags,
    @Default('') String notes,
    @JsonKey(unknownEnumValue: StageId.toContact)
    @Default(StageId.toContact)
    StageId stage,
    DateTime? lastContactAt,
    DateTime? lastReplyAt,
    DateTime? nextFollowUpAt,
  }) = _Partner;

  const Partner._();

  factory Partner.fromJson(Map<String, dynamic> json) =>
      _$PartnerFromJson(json);

  /// Due today or overdue.
  bool isDue(DateTime now) =>
      nextFollowUpAt != null && Dates.daysBetween(nextFollowUpAt!, now) >= 0;
}
