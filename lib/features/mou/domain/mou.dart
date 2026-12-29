import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/utils/json_converters.dart';
import '../../partners/domain/partner.dart';

part 'mou.freezed.dart';
part 'mou.g.dart';

enum MouStatus {
  draft('Draft'),
  sent('Sent'),
  signed('Signed');

  const MouStatus(this.label);
  final String label;
}

@freezed
abstract class Mou with _$Mou {
  @EpochConverter()
  const factory Mou({
    required String id,
    required String partnerId,
    required String partnerName,
    required PartnerType partnerType,
    required String organisation,
    required DateTime startDate,
    required DateTime endDate,
    required DateTime createdAt,
    String? eventId,
    @Default('') String eventTitle,
    @Default(<String>[]) List<String> deliverables,
    @Default(<String>[]) List<String> ourObligations,
    @Default(<String>[]) List<String> partnerObligations,
    @Default(<String>[]) List<String> terms,
    @Default(MouStatus.draft) MouStatus status,
    DateTime? signedAt,
  }) = _Mou;

  factory Mou.fromJson(Map<String, dynamic> json) => _$MouFromJson(json);
}
