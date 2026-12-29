import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/services/clock.dart';
import '../../../core/utils/dates.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/partner_card.dart';
import '../../../core/widgets/state_views.dart';
import '../../partners/domain/partner.dart';
import '../../partners/domain/partner_filter.dart';
import '../../partners/presentation/partner_providers.dart';
import '../../tasks/presentation/task_widgets.dart';
import '../domain/app_document.dart';
import '../domain/event.dart';
import 'documents_section.dart';
import 'event_providers.dart';

class EventDetailScreen extends ConsumerWidget {
  const EventDetailScreen({super.key, required this.eventId});
  final String eventId;

  Future<void> _delete(BuildContext context, WidgetRef ref, Event e) async {
    final sure = await ConfirmDialog.show(
      context,
      title: 'Delete ${e.title}?',
      message: 'Its documents are deleted too. Partners stay.',
    );
    if (!sure || !context.mounted) return;
    final result = await ref.read(deleteEventProvider)(e.id);
    if (context.mounted && context.report(result, success: 'Event deleted')) {
      context.pop();
    }
  }

  Future<void> _link(BuildContext context, WidgetRef ref, Event e) async {
    final ids = await showAppSheet<Set<String>>(
      context,
      (_) => _LinkPartnersSheet(selected: e.partnerIds.toSet()),
    );
    if (ids == null || !context.mounted) return;
    final result = await ref.read(saveEventProvider)(
      e.copyWith(partnerIds: ids.toList()),
    );
    if (context.mounted) context.report(result, success: 'Partners updated');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(eventProvider(eventId));
    final now = ref.watch(clockProvider)();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Event'),
        actions: [
          if (value.value case final e?) ...[
            IconButton(
              tooltip: 'Edit event',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => context.push('/events/$eventId/edit'),
            ),
            IconButton(
              tooltip: 'Delete event',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _delete(context, ref, e),
            ),
          ],
        ],
      ),
      body: AsyncView<Event>(
        value: value,
        onRetry: () => ref.invalidate(eventsProvider),
        data: (e) {
          final linked = [
            for (final p
                in ref.watch(partnersProvider).value ?? const <Partner>[])
              if (e.partnerIds.contains(p.id)) p,
          ];
          return PageBody(
            children: [
              SectionCard(
                title: e.title,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${Dates.day(e.date)} (${Dates.relative(e.date, now)})',
                    ),
                    if (e.venue.isNotEmpty) Text(e.venue),
                    if (e.budget > 0)
                      Text(
                        'Budget: Rs ${NumberFormat.decimalPattern().format(e.budget)}',
                      ),
                    if (e.description.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      MutedText(e.description),
                    ],
                  ],
                ),
              ),
              SectionCard(
                title: 'Partners',
                action: AppButton.text(
                  key: const Key('link_partners'),
                  label: 'Link',
                  icon: Icons.link,
                  onPressed: () => _link(context, ref, e),
                ),
                child: linked.isEmpty
                    ? const MutedText('No partners linked yet.')
                    : Column(
                        children: [
                          for (final p in linked)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: PartnerCard(
                                partner: p,
                                now: now,
                                onTap: () => context.push('/partners/${p.id}'),
                              ),
                            ),
                        ],
                      ),
              ),
              TasksSection(eventId: e.id),
              DocumentsSection(ownerType: DocumentOwner.event, ownerId: e.id),
            ],
          );
        },
      ),
    );
  }
}

class _LinkPartnersSheet extends ConsumerStatefulWidget {
  const _LinkPartnersSheet({required this.selected});
  final Set<String> selected;

  @override
  ConsumerState<_LinkPartnersSheet> createState() => _LinkPartnersSheetState();
}

class _LinkPartnersSheetState extends ConsumerState<_LinkPartnersSheet> {
  late final _selected = {...widget.selected};
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final matches = PartnerFilter(query: _query)
        .apply(ref.watch(partnersProvider).value ?? const []);
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.75,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          children: [
            TextField(
              decoration: const InputDecoration(
                hintText: 'Search partners',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
            Expanded(
              child: matches.isEmpty
                  ? const EmptyState(
                      icon: Icons.search_off,
                      title: 'No partners found',
                    )
                  : ListView.builder(
                      itemCount: matches.length,
                      itemBuilder: (_, i) {
                        final p = matches[i];
                        return CheckboxListTile(
                          value: _selected.contains(p.id),
                          title: Text(
                            p.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          onChanged: (on) => setState(
                            () => on ?? false
                                ? _selected.add(p.id)
                                : _selected.remove(p.id),
                          ),
                        );
                      },
                    ),
            ),
            AppButton(
              label: 'Save (${_selected.length} linked)',
              expand: true,
              onPressed: () => Navigator.pop(context, _selected),
            ),
          ],
        ),
      ),
    );
  }
}
