import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/services/ai/ai_service.dart';
import '../../../core/services/clock.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/ai_draft_sheet.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/partner_card.dart';
import '../../../core/widgets/stage_chip.dart';
import '../../../core/widgets/state_views.dart';
import '../../messaging/presentation/ai_providers.dart';
import '../../messaging/presentation/message_draft.dart';
import '../../partners/domain/partner.dart';
import '../../partners/presentation/partner_providers.dart';
import '../domain/follow_up_agent.dart';
import 'follow_up_agent_controller.dart';
import 'follow_up_notifier.dart';

class FollowUpsScreen extends ConsumerWidget {
  const FollowUpsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final agent = ref.watch(followUpAgentControllerProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text("Today's follow-ups"),
        actions: [
          if (agent.value != null)
            IconButton(
              tooltip: 'Run the agent again',
              icon: const Icon(Icons.refresh),
              onPressed: () => ref
                  .read(followUpAgentControllerProvider.notifier)
                  .run(refresh: true),
            ),
        ],
      ),
      body: AsyncView<List<Partner>>(
        value: ref.watch(partnersProvider),
        onRetry: () => ref.invalidate(partnersProvider),
        data: (_) {
          final due = ref.watch(followUpNotifierProvider);
          if (due.isEmpty) {
            return const EmptyState(
              icon: Icons.task_alt,
              title: 'All caught up',
              message:
                  'Nobody needs a follow-up today. Log interactions to '
                  'schedule the next ones.',
            );
          }
          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: _Body(due: due, agent: agent),
            ),
          );
        },
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.due, required this.agent});

  final List<Partner> due;
  final AsyncValue<AgentDrafts?> agent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(clockProvider)();
    final drafts = agent.value;
    final byId = {for (final p in due) p.id: p};
    // Approved partners are no longer due, so their drafts disappear.
    final open = [
      for (final s in drafts?.value ?? const <FollowUpSuggestion>[])
        if (byId.containsKey(s.partner.id)) s,
    ];
    final drafted = {for (final s in open) s.partner.id};
    final rest = [
      for (final p in due)
        if (!drafted.contains(p.id)) p,
    ];
    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: 1 + open.length + rest.length,
      itemBuilder: (_, i) {
        if (i == 0) {
          return _AgentPanel(dueCount: due.length, agent: agent);
        }
        final child = i <= open.length
            ? _SuggestionCard(
                suggestion: open[i - 1],
                partner: byId[open[i - 1].partner.id]!,
                fromCache: drafts!.fromCache,
              )
            : PartnerCard(
                partner: rest[i - 1 - open.length],
                now: now,
                onTap: () =>
                    context.push('/partners/${rest[i - 1 - open.length].id}'),
              );
        return Padding(
          padding: const EdgeInsets.only(top: AppSpacing.sm),
          child: child,
        );
      },
    );
  }
}

class _AgentPanel extends ConsumerWidget {
  const _AgentPanel({required this.dueCount, required this.agent});

  final int dueCount;
  final AsyncValue<AgentDrafts?> agent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void run() => ref.read(followUpAgentControllerProvider.notifier).run();
    final error = agent.error;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AiBadge(label: 'Follow-up agent'),
            const SizedBox(height: 12),
            Text(
              dueCount == 1
                  ? '1 partner needs a follow-up'
                  : '$dueCount partners need a follow-up',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              agent.value == null
                  ? 'The agent checks who is due, reads your history and '
                        'events, and drafts a message for each partner.'
                  : 'Review each draft. Nothing is sent until you approve it.',
              style: TextStyle(color: context.colors.textSecondary),
            ),
            if (agent.isLoading) ...[
              const SizedBox(height: 16),
              const LinearProgressIndicator(),
              const SizedBox(height: 8),
              Text(
                'Reading partners and history...',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ] else if (error != null)
              ErrorView(error: error, onRetry: run)
            else if (agent.value == null) ...[
              const SizedBox(height: 16),
              AppButton(
                key: const Key('run_agent'),
                label: 'Draft follow-ups',
                icon: Icons.auto_awesome,
                expand: true,
                onPressed: run,
              ),
            ],
            if (error is PlanLimitException)
              AppButton(
                label: 'See plans',
                expand: true,
                onPressed: () => context.push('/plans'),
              ),
          ],
        ),
      ),
    );
  }
}

class _SuggestionCard extends ConsumerWidget {
  const _SuggestionCard({
    required this.suggestion,
    required this.partner,
    required this.fromCache,
  });

  final FollowUpSuggestion suggestion;
  final Partner partner;
  final bool fromCache;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final (label, color) = switch (suggestion.priority) {
      Priority.high => ('High priority', c.error),
      Priority.medium => ('Medium priority', c.warning),
      Priority.low => ('Low priority', c.textSecondary),
    };
    return Card(
      child: InkWell(
        key: Key('suggestion_${partner.id}'),
        onTap: () => showMessageDraft(
          context,
          ref,
          partner: partner,
          draft: AiOutput(suggestion.message, fromCache: fromCache),
          subject: 'Following up',
          onRegenerate: (current) =>
              ref.read(rewriteFollowUpProvider)(partner, current),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                partner.name,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  TintedChip(label: label, color: color),
                  StageChip(stage: partner.stage),
                  if (fromCache) const AiBadge(label: 'cached'),
                ],
              ),
              const SizedBox(height: 8),
              Text(suggestion.reason, style: TextStyle(color: c.textSecondary)),
              const SizedBox(height: 8),
              Text(
                suggestion.message,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Text(
                'Tap to review',
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(color: c.ai),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
