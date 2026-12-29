import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/utils/json_converters.dart';

part 'interaction.freezed.dart';
part 'interaction.g.dart';

enum Channel {
  whatsapp('WhatsApp'),
  email('Email'),
  instagram('Instagram'),
  call('Call'),
  meeting('Meeting');

  const Channel(this.label);
  final String label;
}

enum Direction {
  outbound('We contacted them'),
  inbound('They replied');

  const Direction(this.label);
  final String label;
}

@freezed
abstract class Interaction with _$Interaction {
  @EpochConverter()
  const factory Interaction({
    required String id,
    required String partnerId,
    required String partnerName,
    required Channel channel,
    required DateTime date,
    @Default(Direction.outbound) Direction direction,
    @Default('') String note,
  }) = _Interaction;

  factory Interaction.fromJson(Map<String, dynamic> json) =>
      _$InteractionFromJson(json);
}
