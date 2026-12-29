import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/errors/result.dart';
import '../../../core/services/clock.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/ids.dart';
import '../../../core/widgets/ai_draft_sheet.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/layout.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../events/domain/event.dart';
import '../../events/presentation/event_providers.dart';
import '../../partners/domain/partner.dart';
import '../../partners/presentation/partner_picker.dart';
import '../../plans/presentation/upgrade_dialog.dart';
import '../domain/mou.dart';
import 'mou_providers.dart';

class MouFormScreen extends ConsumerStatefulWidget {
  const MouFormScreen({super.key, this.partnerId});
  final String? partnerId;

  @override
  ConsumerState<MouFormScreen> createState() => _MouFormScreenState();
}

class _MouFormScreenState extends ConsumerState<MouFormScreen> {
  final _deliverables = TextEditingController();
  final _ours = TextEditingController();
  final _theirs = TextEditingController();
  final _terms = TextEditingController();
  late DateTime _start = ref.read(clockProvider)();
  late DateTime _end = DateTime(_start.year, _start.month + 3, _start.day);
  Partner? _partner;
  Event? _event;
  bool? _fromCache;
  bool _drafting = false;
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_deliverables, _ours, _theirs, _terms]) {
      c.dispose();
    }
    super.dispose();
  }

  static List<String> _lines(TextEditingController c) => [
    for (final l in c.text.split('\n'))
      if (l.trim().isNotEmpty) l.trim(),
  ];

  Partner? _requirePartner() {
    if (_partner == null) {
      context.showError(const ValidationException('Choose a partner first.'));
    }
    return _partner;
  }

  Future<void> _draft() async {
    final partner = _requirePartner();
    if (partner == null) return;
    setState(() => _drafting = true);
    final result = await ref.read(draftMouTextProvider)(
      partner: partner,
      event: _event,
      deliverables: _lines(_deliverables),
      start: _start,
      end: _end,
      refresh: _fromCache != null,
    );
    if (!mounted) return;
    setState(() => _drafting = false);
    switch (result) {
      case Success(:final value):
        setState(() {
          _fromCache = value.fromCache;
          _ours.text = value.value.ourObligations.join('\n');
          _theirs.text = value.value.partnerObligations.join('\n');
          _terms.text = value.value.terms.join('\n');
        });
      case Failure(error: final PlanLimitException e):
        await showUpgradeDialog(context, e.message);
      case Failure(:final error):
        context.showError(error, onRetry: _draft);
    }
  }

  Future<void> _save() async {
    final partner = _requirePartner();
    if (partner == null) return;
    setState(() => _saving = true);
    final mou = Mou(
      id: newId(),
      partnerId: partner.id,
      partnerName: partner.name,
      partnerType: partner.type,
      organisation: ref.read(profileProvider).value?.organisation ?? '',
      startDate: _start,
      endDate: _end,
      createdAt: ref.read(clockProvider)(),
      eventId: _event?.id,
      eventTitle: _event?.title ?? '',
      deliverables: _lines(_deliverables),
      ourObligations: _lines(_ours),
      partnerObligations: _lines(_theirs),
      terms: _lines(_terms),
    );
    final result = await ref.read(saveMouProvider)(mou);
    if (!mounted) return;
    setState(() => _saving = false);
    if (context.report(result, success: 'MOU saved as draft')) {
      context.pushReplacement('/mous/${mou.id}');
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(profileProvider); // Keeps the organisation name loaded.
    final now = ref.watch(clockProvider)();
    final first = DateTime(now.year - 1);
    final last = DateTime(now.year + 5);
    return Scaffold(
      appBar: AppBar(title: const Text('New MOU')),
      body: PageBody(
        children: [
          PartnerPicker(
            initialId: widget.partnerId,
            onChanged: (p) => _partner = p,
          ),
          AppDropdown<Event>(
            label: 'Event (optional)',
            value: _event,
            items: ref.watch(eventsProvider).value ?? const [],
            labelOf: (e) => e.title,
            emptyLabel: 'No specific event',
            onChanged: (e) => _event = e,
          ),
          DateField(
            label: 'Start date',
            value: _start,
            text: Dates.day(_start),
            first: first,
            last: last,
            onChanged: (d) => setState(() => _start = d ?? _start),
          ),
          DateField(
            label: 'End date',
            value: _end,
            text: Dates.day(_end),
            first: first,
            last: last,
            onChanged: (d) => setState(() => _end = d ?? _end),
          ),
          AppTextField(
            key: const Key('mou_deliverables'),
            label: 'Deliverables, one per line',
            controller: _deliverables,
            maxLines: 4,
            maxLength: 2000,
          ),
          AppButton.secondary(
            key: const Key('draft_mou'),
            label: _fromCache == null ? 'Draft clauses with AI' : 'Regenerate',
            icon: Icons.auto_awesome,
            loading: _drafting,
            onPressed: _draft,
          ),
          const SizedBox(height: 24),
          if (_fromCache != null) ...[
            Align(
              alignment: Alignment.centerLeft,
              child: AiBadge(
                label: _fromCache!
                    ? 'AI draft · cached · edit before saving'
                    : 'AI draft · edit before saving',
              ),
            ),
            const SizedBox(height: 16),
          ],
          AppTextField(
            key: const Key('mou_ours'),
            label: 'Our obligations, one per line',
            controller: _ours,
            maxLines: 5,
            maxLength: 5000,
          ),
          AppTextField(
            key: const Key('mou_theirs'),
            label: 'Partner obligations, one per line',
            controller: _theirs,
            maxLines: 5,
            maxLength: 5000,
          ),
          AppTextField(
            label: 'Terms, one per line',
            controller: _terms,
            maxLines: 5,
            maxLength: 5000,
          ),
          AppButton(
            key: const Key('save_mou'),
            label: 'Save draft',
            loading: _saving,
            onPressed: _drafting ? null : _save,
          ),
        ],
      ),
    );
  }
}
