import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/services/clock.dart';
import '../../../core/utils/dates.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/layout.dart';
import '../domain/interaction.dart';
import '../domain/partner.dart';
import 'partner_providers.dart';

class LogInteractionSheet extends ConsumerStatefulWidget {
  const LogInteractionSheet({super.key, required this.partner});
  final Partner partner;

  @override
  ConsumerState<LogInteractionSheet> createState() =>
      _LogInteractionSheetState();
}

class _LogInteractionSheetState extends ConsumerState<LogInteractionSheet> {
  final _note = TextEditingController();
  late DateTime _date = ref.read(clockProvider)();
  Channel _channel = Channel.whatsapp;
  Direction _direction = Direction.outbound;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    final result = await ref.read(logInteractionProvider)(
      partnerId: widget.partner.id,
      channel: _channel,
      direction: _direction,
      date: _date,
      note: _note.text,
    );
    if (!mounted) return;
    if (result.errorOrNull case final error?) {
      setState(() {
        _busy = false;
        _error = error.message;
      });
      return;
    }
    context.showSuccess('Interaction logged');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final now = ref.watch(clockProvider)();
    return SheetBody(
      title: 'Log interaction',
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final c in Channel.values)
              ChoiceChip(
                label: Text(c.label),
                selected: _channel == c,
                onSelected: (_) => setState(() => _channel = c),
              ),
          ],
        ),
        const SizedBox(height: 12),
        AppDropdown<Direction>(
          label: 'Direction',
          value: _direction,
          items: Direction.values,
          labelOf: (d) => d.label,
          onChanged: (d) => _direction = d ?? _direction,
        ),
        DateField(
          key: const Key('interaction_date'),
          label: 'Date',
          value: _date,
          text: Dates.day(_date),
          first: DateTime(now.year - 2),
          last: now,
          onChanged: (d) => setState(() => _date = d ?? _date),
        ),
        AppTextField(
          key: const Key('interaction_note'),
          label: 'Note',
          controller: _note,
          maxLines: 3,
          maxLength: 2000,
        ),
        InlineError(_error),
        AppButton(
          key: const Key('save_interaction'),
          label: 'Save',
          loading: _busy,
          onPressed: _save,
        ),
      ],
    );
  }
}
