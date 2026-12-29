import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/services/clock.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/dates.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/stat_card.dart';
import '../../../core/widgets/state_views.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../events/domain/event.dart';
import '../../events/presentation/event_providers.dart';
import '../../events/presentation/events_screen.dart';
import '../../mou/domain/mou.dart';
import '../../mou/presentation/mou_providers.dart';
import '../../partners/domain/interaction.dart';
import '../../partners/domain/partner.dart';
import '../../partners/presentation/interaction_tile.dart';
import '../../partners/presentation/partner_providers.dart';
import '../domain/dashboard_stats.dart';
import 'stage_chart.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = ref.watch(profileProvider).value?.name.split(' ').first ?? '';
    final now = ref.watch(clockProvider)();
    return Scaffold(
      appBar: AppBar(
        title: Text(
          name.isEmpty ? 'Dashboard' : 'Salam, $name',
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: AsyncView<List<Partner>>(
        value: ref.watch(partnersProvider),
        onRetry: () => ref.invalidate(partnersProvider),
        data: (partners) {
          if (partners.isEmpty) {
            return EmptyState(
              icon: Icons.waving_hand_outlined,
              title: 'Welcome to Rabta',
              message:
                  'Add your first partner to start tracking outreach, '
                  'follow-ups and MOUs.',
              actionLabel: 'Add a partner',
              onAction: () => context.push('/partners/new'),
            );
          }
          final stats = DashboardStats.from(
            partners,
            ref.watch(mousProvider).value ?? const <Mou>[],
            now,
          );
          return PageBody(
            maxWidth: 1000,
            children: [
              _Stats(stats: stats),
              const SizedBox(height: AppSpacing.md),
              LayoutBuilder(
                builder: (_, constraints) {
                  final chart = SectionCard(
                    title: 'Partners per stage',
                    child: StageChart(perStage: stats.perStage),
                  );
                  const side = Column(
                    children: [_UpcomingEvents(), _RecentActivity()],
                  );
                  return constraints.maxWidth < 640
                      ? Column(children: [chart, side])
                      : Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: chart),
                            const SizedBox(width: AppSpacing.md),
                            const Expanded(child: side),
                          ],
                        );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Stats extends StatelessWidget {
  const _Stats({required this.stats});
  final DashboardStats stats;

  @override
  Widget build(BuildContext context) {
    final cards = [
      StatCard(
        label: 'Total partners',
        value: '${stats.totalPartners}',
        icon: Icons.handshake_outlined,
        onTap: () => context.go('/pipeline'),
      ),
      StatCard(
        label: 'Follow-ups due',
        value: '${stats.dueToday}',
        icon: Icons.notifications_outlined,
        onTap: () => context.go('/follow-ups'),
      ),
      StatCard(
        label: 'Reply rate',
        value: '${stats.replyRate}%',
        icon: Icons.mark_chat_read_outlined,
      ),
      StatCard(
        label: 'MOUs signed',
        value: '${stats.signedMous}',
        icon: Icons.verified_outlined,
        onTap: () => context.push('/mous'),
      ),
    ];
    return LayoutBuilder(
      builder: (_, constraints) {
        final columns = constraints.maxWidth < 640 ? 2 : 4;
        final width =
            (constraints.maxWidth - AppSpacing.sm * (columns - 1)) / columns;
        return Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [for (final c in cards) SizedBox(width: width, child: c)],
        );
      },
    );
  }
}

class _UpcomingEvents extends ConsumerWidget {
  const _UpcomingEvents();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(clockProvider)();
    return SectionCard(
      title: 'Upcoming events',
      child: AsyncView<List<Event>>(
        value: ref.watch(eventsProvider),
        onRetry: () => ref.invalidate(eventsProvider),
        loading: const LoadingSkeleton(items: 2, itemHeight: 56),
        data: (events) {
          final upcoming = events
              .where((e) => Dates.daysBetween(now, e.date) >= 0)
              .take(3)
              .toList();
          return upcoming.isEmpty
              ? const MutedText('No upcoming events.')
              : Column(
                  children: [
                    for (final e in upcoming)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: EventCard(event: e, now: now),
                      ),
                  ],
                );
        },
      ),
    );
  }
}

class _RecentActivity extends ConsumerWidget {
  const _RecentActivity();

  @override
  Widget build(BuildContext context, WidgetRef ref) => SectionCard(
    title: 'Recent activity',
    child: AsyncView<List<Interaction>>(
      value: ref.watch(recentInteractionsProvider),
      onRetry: () => ref.invalidate(recentInteractionsProvider),
      loading: const LoadingSkeleton(items: 2, itemHeight: 56),
      data: (items) => items.isEmpty
          ? const MutedText('Logged interactions appear here.')
          : Column(
              children: [
                for (final i in items.take(5))
                  InteractionTile(
                    interaction: i,
                    showPartner: true,
                    onTap: () => context.push('/partners/${i.partnerId}'),
                  ),
              ],
            ),
    ),
  );
}
