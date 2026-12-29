import '../../../core/errors/app_exception.dart';
import '../../../core/errors/result.dart';
import '../../auth/domain/auth_repository.dart';
import '../../auth/domain/user_profile.dart';
import 'plan.dart';

/// Switches the plan. Payment is simulated: no money moves.
class ChangePlan {
  const ChangePlan(this._profiles);
  final ProfileRepository _profiles;

  Future<Result<void>> call(
    UserProfile profile,
    PlanId plan, {
    required int partnerCount,
  }) => Result.guard(() {
    final max = Plan.of(plan).maxPartners;
    if (max != null && partnerCount > max) {
      throw PlanLimitException(
        'You have $partnerCount partners. ${Plan.of(plan).name} allows $max, '
        'so remove some first.',
      );
    }
    return _profiles.save(profile.copyWith(plan: plan));
  });
}
