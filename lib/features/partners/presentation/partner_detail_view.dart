import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/result.dart';
import '../../../core/services/clock.dart';
import '../../../core/services/external_launcher.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/dates.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/partner_card.dart';
import '../../../core/widgets/stage_chip.dart';
import '../../../core/widgets/state_views.dart';
import '../../events/domain/app_document.dart';
import '../../events/presentation/documents_section.dart';
import '../../pipeline/domain/pipeline_stage.dart';
import '../../pipeline/presentation/stage_menu.dart';
import '../../tasks/presentation/task_widgets.dart';
import '../domain/interaction.dart';
import '../domain/partner.dart';
import 'interaction_tile.dart';
import 'log_interaction_sheet.dart';
import 'partner_providers.dart';

class PartnerDetailScreen extends StatelessWidget {
  const PartnerDetailScreen({super.key, required this.partnerId});
  final String partnerId;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Partner')),
    body: PartnerDetailView(
      partnerId: partnerId,
      onDeleted: () => context.pop(),
    ),
  );
}

/// Partner profile, actions and timeline. Used full screen and in the tablet
/// two-pane layout.
class PartnerDetailView extends ConsumerWidget {
  const PartnerDetailView({
    super.key,
    required this.partnerId,
    required this.onDeleted,
  });

  final String partnerId;
  final VoidCallback onDeleted;

  Future<void> _delete(BuildContext context, WidgetRef ref, Partner p) async {
    final sure = await ConfirmDialog.show(
      context,
      title: 'Delete ${p.name}?',
      message: 'This also deletes its interaction history. No undo.',
    );
    if (!sure || !context.mounted) return;
    final result = await ref.read(deletePartnerProvider)(p.id);
    if (!context.mounted) return;
    if (context.report(result, success: '${p.name} deleted')) onDeleted();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => AsyncView<Partner>(
    value: ref.watch(partnerProvider(partnerId)),
    onRetry: () => ref.invalidate(partnersProvider),
    data: (p) => PageBody(
      children: [
        _Header(partner: p, onDelete: () => _delete(context, ref, p)),
        _QuickActions(partnerId: p.id),
        _Contact(partner: p),
        _Timeline(partnerId: p.id),
        TasksSection(partnerId: p.id),
        DocumentsSection(ownerType: DocumentOwner.partner, ownerId: p.id),
      ],
    ),
  );
}

class _Header extends ConsumerWidget {
  const _Header({required this.partner, required this.onDelete});

  final Partner partner;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final now = ref.watch(clockProvider)();
    final next = partner.nextFollowUpAt;
    final strategy = PipelineStage.of(partner.stage).followUpStrategy;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: c.primaryContainer,
                    child: Icon(
                      partnerTypeIcon(partner.type),
                      color: c.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(partner.name, style: text.titleLarge),
                        Text(
                          [
                            partner.type.label,
                            if (partner.city.isNotEmpty) partner.city,
                          ].join(' · '),
                          style: text.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<void Function()>(
                    tooltip: 'More',
                    onSelected: (action) => action(),
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: () =>
                            context.push('/partners/${partner.id}/edit'),
                        child: const Text('Edit'),
                      ),
                      PopupMenuItem(
                        value: onDelete,
                        child: Text('Delete', style: TextStyle(color: c.error)),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  StageMenu(
                    partner: partner,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        StageChip(stage: partner.stage),
                        const Icon(Icons.arrow_drop_down),
                      ],
                    ),
                  ),
                  for (final t in partner.tags)
                    TintedChip(label: t, color: c.accent),
                ],
              ),
              if (next != null) ...[
                const SizedBox(height: 12),
                Text(
                  'Next follow-up: ${Dates.relative(next, now)} '
                  '(${Dates.day(next)})',
                  style: text.titleSmall?.copyWith(
                    color: partner.isDue(now) ? c.warning : null,
                  ),
                ),
                if (strategy != null)
                  Text(strategy.name, style: text.bodySmall),
              ],
              if (partner.notes.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(partner.notes),
              ],
              const SizedBox(height: AppSpacing.md),
              AppButton(
                key: const Key('log_interaction'),
                label: 'Log interaction',
                icon: Icons.edit_note,
                expand: true,
                onPressed: () => showAppSheet<void>(
                  context,
                  (_) => LogInteractionSheet(partner: partner),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({required this.partnerId});
  final String partnerId;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.md),
    child: Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final (label, icon, path) in [
          ('Write pitch', Icons.auto_awesome, '/pitch'),
          ('Read reply', Icons.mark_chat_read_outlined, '/reply'),
          ('New MOU', Icons.description_outlined, '/mous/new'),
        ])
          ActionChip(
            avatar: Icon(icon, size: 16),
            label: Text(label),
            onPressed: () => context.push('$path?partner=$partnerId'),
          ),
      ],
    ),
  );
}

class _Contact extends ConsumerWidget {
  const _Contact({required this.partner});
  final Partner partner;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final launcher = ref.watch(externalLauncherProvider);
    Future<void> run(Future<void> Function() open) async {
      final result = await Result.guard(open);
      if (context.mounted) context.report(result);
    }

    Widget row(IconData icon, String value, [Future<void> Function()? open]) =>
        ListTile(
          contentPadding: EdgeInsets.zero,
          dense: true,
          leading: Icon(icon, color: context.colors.textSecondary),
          title: Text(value, maxLines: 1, overflow: TextOverflow.ellipsis),
          trailing: open == null
              ? null
              : const Icon(Icons.open_in_new, size: 16),
          onTap: open == null ? null : () => run(open),
        );

    final p = partner;
    final rows = [
      if (p.contactPerson.isNotEmpty)
        row(Icons.person_outline, p.contactPerson),
      if (p.phone.isNotEmpty)
        row(Icons.chat_outlined, p.phone, () => launcher.whatsApp(p.phone, '')),
      if (p.email.isNotEmpty)
        row(Icons.mail_outline, p.email, () => launcher.email(p.email)),
      if (p.instagramUrl.isNotEmpty)
        row(
          Icons.camera_alt_outlined,
          p.instagramUrl,
          () => launcher.open(Uri.parse(p.instagramUrl)),
        ),
      if (p.linkedinUrl.isNotEmpty)
        row(
          Icons.business_center_outlined,
          p.linkedinUrl,
          () => launcher.open(Uri.parse(p.linkedinUrl)),
        ),
    ];
    return SectionCard(
      title: 'Contact',
      child: rows.isEmpty
          ? const MutedText('No contact details yet.')
          : Column(children: rows),
    );
  }
}

/// Paged timeline: the Firestore query itself is limited to 30 per page.
class _Timeline extends ConsumerStatefulWidget {
  const _Timeline({required this.partnerId});
  final String partnerId;

  @override
  ConsumerState<_Timeline> createState() => _TimelineState();
}

class _TimelineState extends ConsumerState<_Timeline> {
  static const _pageSize = 30;
  int _limit = _pageSize;

  @override
  Widget build(BuildContext context) {
    final provider = interactionsProvider((
      partnerId: widget.partnerId,
      limit: _limit,
    ));
    return SectionCard(
      title: 'Timeline',
      child: AsyncView<List<Interaction>>(
        value: ref.watch(provider),
        onRetry: () => ref.invalidate(provider),
        loading: const LoadingSkeleton(items: 2, itemHeight: 48),
        data: (items) => items.isEmpty
            ? const MutedText('No interactions logged yet.')
            : Column(
                children: [
                  for (final i in items) InteractionTile(interaction: i),
                  if (items.length == _limit)
                    AppButton.text(
                      label: 'Load more',
                      onPressed: () => setState(() => _limit += _pageSize),
                    ),
                ],
              ),
      ),
    );
  }
}
