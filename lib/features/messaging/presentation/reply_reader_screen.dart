import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/file_types.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/errors/result.dart';
import '../../../core/services/clock.dart';
import '../../../core/services/file_picking.dart';
import '../../../core/utils/dates.dart';
import '../../../core/widgets/ai_draft_sheet.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/layout.dart';
import '../../partners/domain/interaction.dart';
import '../../partners/domain/partner.dart';
import '../../partners/presentation/partner_picker.dart';
import '../../pipeline/domain/pipeline_stage.dart';
import '../../pipeline/domain/stage_id.dart';
import '../../plans/presentation/upgrade_dialog.dart';
import '../domain/messaging_usecases.dart';
import 'ai_providers.dart';

class ReplyReaderScreen extends ConsumerStatefulWidget {
  const ReplyReaderScreen({super.key, this.partnerId});
  final String? partnerId;

  @override
  ConsumerState<ReplyReaderScreen> createState() => _ReplyReaderScreenState();
}

class _ReplyReaderScreenState extends ConsumerState<ReplyReaderScreen> {
  final _reply = TextEditingController();
  Partner? _partner;
  PickedFile? _screenshot;
  bool _busy = false;

  @override
  void dispose() {
    _reply.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final result = await Result.guard(ref.read(filePickingProvider).screenshot);
    if (!mounted) return;
    if (!context.report(result)) return;
    if (result.valueOrNull case final file?) setState(() => _screenshot = file);
  }

  Future<void> _read() async {
    final partner = _partner;
    if (partner == null) {
      context.showError(const ValidationException('Choose a partner first.'));
      return;
    }
    final shot = _screenshot;
    setState(() => _busy = true);
    final result = await ref.read(readReplyProvider)(
      partner: partner,
      text: _reply.text,
      image: shot == null
          ? null
          : (bytes: shot.bytes, mimeType: contentTypeOf(shot.name)),
    );
    if (!mounted) return;
    setState(() => _busy = false);
    switch (result) {
      case Success(:final value):
        final saved = await showAppSheet<bool>(
          context,
          (_) => _InsightSheet(
            partner: partner,
            insight: value.value,
            fromCache: value.fromCache,
          ),
        );
        if ((saved ?? false) && mounted) {
          context.showSuccess('${partner.name} updated');
          context.pop();
        }
      case Failure(error: final PlanLimitException e):
        await showUpgradeDialog(context, e.message);
      case Failure(:final error):
        context.showError(error, onRetry: _read);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Reply reader')),
    body: PageBody(
      children: [
        const MutedText(
          'Paste what a partner wrote, or choose a screenshot. AI suggests the '
          'stage and next step, and you confirm.',
        ),
        const SizedBox(height: 16),
        PartnerPicker(
          initialId: widget.partnerId,
          onChanged: (p) => _partner = p,
        ),
        AppTextField(
          key: const Key('reply_text'),
          label: 'Their reply',
          controller: _reply,
          maxLines: 6,
          maxLength: 5000,
        ),
        if (_screenshot case final shot?)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Stack(
              alignment: Alignment.topRight,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.memory(
                    shot.bytes,
                    height: 200,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    cacheHeight: 600,
                  ),
                ),
                IconButton.filled(
                  tooltip: 'Remove screenshot',
                  icon: const Icon(Icons.close),
                  onPressed: () => setState(() => _screenshot = null),
                ),
              ],
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: AppButton.secondary(
              label: 'Choose screenshot',
              icon: Icons.image_outlined,
              onPressed: _pick,
            ),
          ),
        AppButton(
          key: const Key('read_reply'),
          label: 'Read reply',
          icon: Icons.auto_awesome,
          loading: _busy,
          onPressed: _read,
        ),
      ],
    ),
  );
}

class _InsightSheet extends ConsumerStatefulWidget {
  const _InsightSheet({
    required this.partner,
    required this.insight,
    required this.fromCache,
  });

  final Partner partner;
  final ReplyInsight insight;
  final bool fromCache;

  @override
  ConsumerState<_InsightSheet> createState() => _InsightSheetState();
}

class _InsightSheetState extends ConsumerState<_InsightSheet> {
  late final _summary = TextEditingController(text: widget.insight.summary);
  late final _step = TextEditingController(text: widget.insight.nextStep);
  late final _stages = [
    widget.partner.stage,
    ...PipelineStage.of(widget.partner.stage).allowedNext,
  ];
  // The suggestion is only preselected when the pipeline allows that move.
  late StageId _stage = _stages.contains(widget.insight.suggestedStage)
      ? widget.insight.suggestedStage
      : widget.partner.stage;
  late DateTime? _date = widget.insight.nextStepDate;
  Channel _channel = Channel.whatsapp;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _summary.dispose();
    _step.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    setState(() => _busy = true);
    final result = await ref.read(applyReplyProvider)(
      partnerId: widget.partner.id,
      channel: _channel,
      stage: _stage,
      summary: _summary.text,
      nextStep: _step.text,
      nextStepDate: _date,
    );
    if (!mounted) return;
    if (result.errorOrNull case final error?) {
      setState(() {
        _busy = false;
        _error = error.message;
      });
      return;
    }
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final now = ref.watch(clockProvider)();
    return SheetBody(
      title: 'What the reply says',
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: AiBadge(
            label: widget.fromCache
                ? 'AI suggestion · cached'
                : 'AI suggestion',
          ),
        ),
        const SizedBox(height: 16),
        AppTextField(label: 'Summary', controller: _summary, maxLines: 3),
        AppDropdown<StageId>(
          label: 'Stage',
          value: _stage,
          items: _stages,
          labelOf: (s) => PipelineStage.of(s).label,
          onChanged: (s) => _stage = s ?? _stage,
        ),
        AppDropdown<Channel>(
          label: 'Channel',
          value: _channel,
          items: Channel.values,
          labelOf: (c) => c.label,
          onChanged: (c) => _channel = c ?? _channel,
        ),
        AppTextField(
          label: 'Next step (creates a task)',
          controller: _step,
          maxLength: 200,
        ),
        DateField(
          label: 'Next step date',
          value: _date,
          text: _date == null ? '' : Dates.day(_date!),
          first: Dates.dateOnly(now),
          last: DateTime(now.year + 2),
          clearable: true,
          onChanged: (d) => setState(() => _date = d),
        ),
        InlineError(_error),
        AppButton(
          key: const Key('confirm_reply'),
          label: 'Confirm and update',
          loading: _busy,
          onPressed: _confirm,
        ),
      ],
    );
  }
}
