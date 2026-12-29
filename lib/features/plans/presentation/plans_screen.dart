import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/stage_chip.dart';
import '../../../core/widgets/state_views.dart';
import '../../auth/domain/user_profile.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../messaging/presentation/ai_providers.dart';
import '../../partners/presentation/partner_providers.dart';
import '../domain/plan.dart';
import '../domain/plan_usecases.dart';

final changePlanProvider = Provider(
  (ref) => ChangePlan(ref.watch(profileRepositoryProvider)),
);

class PlansScreen extends ConsumerWidget {
  const PlansScreen({super.key});

  Future<void> _choose(
    BuildContext context,
    WidgetRef ref,
    UserProfile profile,
    Plan plan,
  ) async {
    final free = plan.priceRs == 0;
    final sure = await ConfirmDialog.show(
      context,
      title: 'Switch to ${plan.name}?',
      message: free
          ? 'The Free limits apply from now on.'
          : 'This is a simulated payment of ${_price(plan)}. '
                'You will not be charged.',
      confirmLabel: free ? 'Switch' : 'Pay (simulated)',
    );
    if (!sure || !context.mounted) return;
    final result = await ref.read(changePlanProvider)(
      profile,
      plan.id,
      partnerCount: ref.read(partnersProvider).value?.length ?? 0,
    );
    if (context.mounted) {
      context.report(result, success: 'You are now on ${plan.name}');
    }
  }

  static String _price(Plan p) => p.priceRs == 0
      ? 'Rs 0'
      : 'Rs ${NumberFormat.decimalPattern().format(p.priceRs)}/month';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final partners = ref.watch(partnersProvider).value?.length ?? 0;
    final drafts = ref.watch(aiUsageProvider).value ?? 0;
    return Scaffold(
      appBar: AppBar(title: const Text('Plans')),
      body: AsyncView<UserProfile>(
        value: ref.watch(profileProvider),
        onRetry: () => ref.invalidate(profileProvider),
        data: (profile) {
          final current = Plan.of(profile.plan);
          return PageBody(
            children: [
              SectionCard(
                title: 'Your usage',
                child: Column(
                  children: [
                    _Usage('Partners', partners, current.maxPartners),
                    const SizedBox(height: 12),
                    _Usage('AI drafts this month', drafts, current.maxAiDrafts),
                  ],
                ),
              ),
              for (final plan in Plan.all)
                _PlanCard(
                  plan: plan,
                  price: _price(plan),
                  current: plan.id == current.id,
                  onChoose: () => _choose(context, ref, profile, plan),
                ),
              const MutedText(
                'Payments are simulated in this version. Shared workspaces '
                'for Team are part of the business model and not built yet.',
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Usage extends StatelessWidget {
  const _Usage(this.label, this.used, this.max);
  final String label;
  final int used;
  final int? max;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Expanded(child: Text(label)),
          Text(max == null ? '$used · unlimited' : '$used of $max'),
        ],
      ),
      if (max != null) ...[
        const SizedBox(height: 6),
        LinearProgressIndicator(
          value: (used / max!).clamp(0, 1).toDouble(),
          color: used >= max! ? context.colors.error : null,
          backgroundColor: context.colors.border,
        ),
      ],
    ],
  );
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.plan,
    required this.price,
    required this.current,
    required this.onChoose,
  });

  final Plan plan;
  final String price;
  final bool current;
  final VoidCallback onChoose;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radius),
          side: BorderSide(
            color: current ? c.accent : c.border,
            width: current ? 2 : 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(child: Text(plan.name, style: text.titleLarge)),
                  if (current) TintedChip(label: 'Current', color: c.accent),
                ],
              ),
              Text(price, style: text.titleMedium?.copyWith(color: c.primary)),
              const SizedBox(height: 12),
              for (final f in plan.features)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      Icon(Icons.check, size: 18, color: c.success),
                      const SizedBox(width: 8),
                      Expanded(child: Text(f)),
                    ],
                  ),
                ),
              if (!current) ...[
                const SizedBox(height: 8),
                AppButton(
                  key: Key('choose_${plan.id.name}'),
                  label: 'Choose ${plan.name}',
                  variant: plan.priceRs == 0
                      ? AppButtonVariant.secondary
                      : AppButtonVariant.primary,
                  onPressed: onChoose,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
