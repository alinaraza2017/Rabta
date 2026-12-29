import 'package:freezed_annotation/freezed_annotation.dart';

import '../../plans/domain/plan.dart';

part 'user_profile.freezed.dart';
part 'user_profile.g.dart';

@freezed
abstract class UserProfile with _$UserProfile {
  const factory UserProfile({
    required String uid,
    required String email,
    @Default('') String name,
    @Default('') String organisation,
    @Default('') String niche,
    @Default('') String city,
    @JsonKey(unknownEnumValue: PlanId.free) @Default(PlanId.free) PlanId plan,
  }) = _UserProfile;

  factory UserProfile.fromJson(Map<String, dynamic> json) =>
      _$UserProfileFromJson(json);
}

/// The signed-in identity, independent of Firebase's `User`.
typedef AppUser = ({String uid, String email});
