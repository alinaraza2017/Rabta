import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/services/clock.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/ids.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/state_views.dart';
import '../domain/event.dart';
import 'event_providers.dart';

class EventFormScreen extends ConsumerWidget {
  const EventFormScreen({super.key, this.eventId});
  final String? eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: Text(eventId == null ? 'New event' : 'Edit event')),
    body: eventId == null
        ? const _EventForm()
        : AsyncView<Event>(
            value: ref.watch(eventProvider(eventId!)),
            onRetry: () => ref.invalidate(eventsProvider),
            data: (e) => _EventForm(existing: e),
          ),
  );
}

class _EventForm extends ConsumerStatefulWidget {
  const _EventForm({this.existing});
  final Event? existing;

  @override
  ConsumerState<_EventForm> createState() => _EventFormState();
}

class _EventFormState extends ConsumerState<_EventForm> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.existing?.title);
  late final _venue = TextEditingController(text: widget.existing?.venue);
  late final _budget = TextEditingController(
    text: switch (widget.existing?.budget) {
      null || 0 => '',
      final b => b.toStringAsFixed(b == b.roundToDouble() ? 0 : 2),
    },
  );
  late final _description = TextEditingController(
    text: widget.existing?.description,
  );
  late DateTime _date = widget.existing?.date ?? ref.read(clockProvider)();
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [_title, _venue, _budget, _description]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final base = widget.existing ?? Event(id: newId(), title: '', date: _date);
    final result = await ref.read(saveEventProvider)(
      base.copyWith(
        title: _title.text.trim(),
        date: _date,
        venue: _venue.text.trim(),
        budget: double.tryParse(_budget.text.replaceAll(',', '').trim()) ?? 0,
        description: _description.text.trim(),
      ),
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (context.report(result, success: 'Event saved')) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final now = ref.watch(clockProvider)();
    return Form(
      key: _form,
      child: PageBody(
        children: [
          AppTextField(
            key: const Key('event_title'),
            label: 'Title',
            controller: _title,
            validator: (v) => Validators.name(v, field: 'Title', max: 120),
          ),
          DateField(
            label: 'Date',
            value: _date,
            text: Dates.day(_date),
            first: DateTime(now.year - 2),
            last: DateTime(now.year + 2, 12, 31),
            onChanged: (d) => setState(() => _date = d ?? _date),
          ),
          AppTextField(label: 'Venue', controller: _venue, maxLength: 120),
          AppTextField(
            label: 'Budget (Rs)',
            controller: _budget,
            keyboardType: TextInputType.number,
            validator: Validators.optionalAmount,
          ),
          AppTextField(
            label: 'Description',
            controller: _description,
            maxLines: 4,
            maxLength: 2000,
          ),
          AppButton(
            key: const Key('save_event'),
            label: 'Save event',
            loading: _busy,
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}
