import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';

import '../errors/result.dart';
import '../services/ai/ai_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'app_button.dart';
import 'feedback.dart';
import 'layout.dart';

/// Plum label marking content written by AI.
class AiBadge extends StatelessWidget {
  const AiBadge({super.key, this.label = 'AI suggestion'});
  final String label;

  @override
  Widget build(BuildContext context) {
    final color = context.colors.ai;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.auto_awesome, size: 14, color: color),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}

typedef RegenerateDraft = Future<Result<AiOutput<String>>> Function(
  String current,
);

/// Shows an AI draft. Nothing leaves the app until the user taps Approve.
class AiDraftSheet extends StatefulWidget {
  const AiDraftSheet({
    super.key,
    required this.title,
    required this.draft,
    required this.onRegenerate,
    required this.onApprove,
    this.fromCache = false,
    this.approveLabel = 'Approve',
    this.options,
  });

  final String title;
  final String draft;
  final bool fromCache;
  final RegenerateDraft onRegenerate;
  final Future<Result<Object?>> Function(String text) onApprove;
  final String approveLabel;

  /// Extra controls above the buttons, e.g. the channel choice.
  final Widget? options;

  @override
  State<AiDraftSheet> createState() => _AiDraftSheetState();
}

class _AiDraftSheetState extends State<AiDraftSheet> {
  late final _text = TextEditingController(text: widget.draft);
  late bool _cached = widget.fromCache;
  bool _editing = false;
  bool _regenerating = false;
  bool _approving = false;
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _regenerate() async {
    setState(() {
      _regenerating = true;
      _error = null;
    });
    final result = await widget.onRegenerate(_text.text);
    if (!mounted) return;
    setState(() {
      _regenerating = false;
      switch (result) {
        case Success(:final value):
          _text.text = value.value;
          _cached = value.fromCache;
          _editing = false;
        case Failure(:final error):
          _error = error.message;
      }
    });
  }

  Future<void> _approve() async {
    setState(() {
      _approving = true;
      _error = null;
    });
    final result = await widget.onApprove(_text.text.trim());
    if (!mounted) return;
    if (result.errorOrNull case final error?) {
      setState(() {
        _approving = false;
        _error = error.message;
      });
      return;
    }
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final busy = _regenerating || _approving;
    final rtl = intl.Bidi.detectRtlDirectionality(_text.text);
    return SheetBody(
      title: widget.title,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: AiBadge(
            label: _cached ? 'AI suggestion · cached' : 'AI suggestion',
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('ai_draft_text'),
          controller: _text,
          readOnly: !_editing,
          minLines: 4,
          maxLines: 12,
          textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
          decoration: InputDecoration(
            fillColor: _editing ? null : context.colors.background,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Check names and facts before you approve.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
        ?widget.options,
        InlineError(_error),
        Row(
          children: [
            Expanded(
              child: AppButton.secondary(
                key: const Key('ai_edit'),
                label: _editing ? 'Done' : 'Edit',
                icon: _editing ? Icons.check : Icons.edit_outlined,
                onPressed: busy
                    ? null
                    : () => setState(() => _editing = !_editing),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: AppButton.secondary(
                key: const Key('ai_regenerate'),
                label: 'Regenerate',
                icon: Icons.refresh,
                loading: _regenerating,
                onPressed: busy ? null : _regenerate,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        AppButton(
          key: const Key('ai_approve'),
          label: widget.approveLabel,
          icon: Icons.check_circle_outline,
          loading: _approving,
          onPressed: busy ? null : _approve,
        ),
      ],
    );
  }
}
