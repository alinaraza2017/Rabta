import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/errors/result.dart';
import '../../../core/services/ai/ai_service.dart';
import '../../../core/widgets/ai_draft_sheet.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/layout.dart';
import '../../events/domain/event.dart';
import '../../events/presentation/event_providers.dart';
import '../../partners/domain/partner.dart';
import '../../partners/presentation/partner_picker.dart';
import '../../plans/presentation/upgrade_dialog.dart';
import '../domain/messaging_usecases.dart';
import 'ai_providers.dart';
import 'message_draft.dart';

class PitchScreen extends ConsumerStatefulWidget {
  const PitchScreen({super.key, this.partnerId});
  final String? partnerId;

  @override
  ConsumerState<PitchScreen> createState() => _PitchScreenState();
}

class _PitchScreenState extends ConsumerState<PitchScreen> {
  Partner? _partner;
  Event? _event;
  Tone _tone = Tone.formal;
  MessageLanguage _language = MessageLanguage.english;
  bool _busy = false;

  Future<void> _generate() async {
    final partner = _partner;
    if (partner == null) {
      context.showError(const ValidationException('Choose a partner first.'));
      return;
    }
    final write = ref.read(writePitchProvider);
    Future<Result<AiOutput<String>>> run({bool refresh = false}) => write(
      partner: partner,
      event: _event,
      tone: _tone,
      language: _language,
      refresh: refresh,
    );

    setState(() => _busy = true);
    final result = await run();
    if (!mounted) return;
    setState(() => _busy = false);
    switch (result) {
      case Success(:final value):
        await showMessageDraft(
          context,
          ref,
          partner: partner,
          draft: value,
          subject: _event == null
              ? 'Collaboration proposal'
              : 'Collaboration: ${_event!.title}',
          onRegenerate: (_) => run(refresh: true),
        );
      case Failure(error: final PlanLimitException e):
        await showUpgradeDialog(context, e.message);
      case Failure(:final error):
        context.showError(error, onRetry: _generate);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Pitch writer')),
    body: PageBody(
      children: [
        const Align(
          alignment: Alignment.centerLeft,
          child: AiBadge(label: 'Written by AI, approved by you'),
        ),
        const SizedBox(height: 16),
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
        AppDropdown<Tone>(
          label: 'Tone',
          value: _tone,
          items: Tone.values,
          labelOf: (t) => t.label,
          onChanged: (t) => _tone = t ?? _tone,
        ),
        AppDropdown<MessageLanguage>(
          label: 'Language',
          value: _language,
          items: MessageLanguage.values,
          labelOf: (l) => l.label,
          onChanged: (l) => _language = l ?? _language,
        ),
        AppButton(
          key: const Key('generate_pitch'),
          label: 'Write pitch',
          icon: Icons.auto_awesome,
          loading: _busy,
          onPressed: _generate,
        ),
      ],
    ),
  );
}
