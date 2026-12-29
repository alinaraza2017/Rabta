import '../../../core/errors/app_exception.dart';

enum PlanId { free, pro, team }

/// What a subscription allows. Null limits mean unlimited.
class Plan {
  const Plan({
    required this.id,
    required this.name,
    required this.priceRs,
    required this.features,
    this.maxPartners,
    this.maxAiDrafts,
  });

  final PlanId id;
  final String name;
  final int priceRs;
  final List<String> features;
  final int? maxPartners;
  final int? maxAiDrafts;

  static const free = Plan(
    id: PlanId.free,
    name: 'Free',
    priceRs: 0,
    maxPartners: 25,
    maxAiDrafts: 20,
    features: ['Up to 25 partners', '20 AI drafts per month'],
  );
  static const pro = Plan(
    id: PlanId.pro,
    name: 'Pro',
    priceRs: 1500,
    features: ['Unlimited partners', 'Unlimited AI drafts', 'All AI features'],
  );
  static const team = Plan(
    id: PlanId.team,
    name: 'Team',
    priceRs: 4000,
    features: ['Everything in Pro', 'Up to 5 users', 'Shared workspace'],
  );
  static const all = [free, pro, team];

  static Plan of(PlanId id) => all.firstWhere((p) => p.id == id);

  /// AI drafts still available, or null when unlimited.
  int? remainingAiDrafts(int used) =>
      maxAiDrafts == null ? null : (maxAiDrafts! - used).clamp(0, maxAiDrafts!);

  void ensureCanAddPartners(int current, [int adding = 1]) {
    if (maxPartners != null && current + adding > maxPartners!) {
      throw PlanLimitException(
        'The $name plan allows $maxPartners partners. Upgrade to add more.',
      );
    }
  }

  void ensureCanUseAi(int used) {
    if (remainingAiDrafts(used) == 0) {
      throw PlanLimitException(
        'You have used all $maxAiDrafts AI drafts this month. '
        'Upgrade for unlimited drafts.',
      );
    }
  }
}
