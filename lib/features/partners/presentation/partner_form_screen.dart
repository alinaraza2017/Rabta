import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/services/clock.dart';
import '../../../core/utils/ids.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/state_views.dart';
import '../../plans/presentation/upgrade_dialog.dart';
import '../domain/partner.dart';
import 'partner_providers.dart';

class PartnerFormScreen extends ConsumerWidget {
  const PartnerFormScreen({super.key, this.partnerId});

  /// Null when creating.
  final String? partnerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(
      title: Text(partnerId == null ? 'New partner' : 'Edit partner'),
    ),
    body: partnerId == null
        ? const _PartnerForm()
        : AsyncView<Partner>(
            value: ref.watch(partnerProvider(partnerId!)),
            onRetry: () => ref.invalidate(partnersProvider),
            data: (p) => _PartnerForm(existing: p),
          ),
  );
}

class _PartnerForm extends ConsumerStatefulWidget {
  const _PartnerForm({this.existing});
  final Partner? existing;

  @override
  ConsumerState<_PartnerForm> createState() => _PartnerFormState();
}

class _PartnerFormState extends ConsumerState<_PartnerForm> {
  final _form = GlobalKey<FormState>();
  late final _name = _text((p) => p.name);
  late final _person = _text((p) => p.contactPerson);
  late final _phone = _text((p) => p.phone);
  late final _email = _text((p) => p.email);
  late final _instagram = _text((p) => p.instagramUrl);
  late final _linkedin = _text((p) => p.linkedinUrl);
  late final _city = _text((p) => p.city);
  late final _tags = _text((p) => p.tags.join(', '));
  late final _notes = _text((p) => p.notes);
  late PartnerType _type = widget.existing?.type ?? PartnerType.university;
  bool _busy = false;

  TextEditingController _text(String Function(Partner p) read) =>
      TextEditingController(
        text: widget.existing == null ? '' : read(widget.existing!),
      );

  @override
  void dispose() {
    for (final c in [
      _name,
      _person,
      _phone,
      _email,
      _instagram,
      _linkedin,
      _city,
      _tags,
      _notes,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final base =
        widget.existing ??
        Partner(
          id: newId(),
          name: '',
          type: _type,
          createdAt: ref.read(clockProvider)(),
        );
    final partner = base.copyWith(
      name: _name.text.trim(),
      type: _type,
      contactPerson: _person.text.trim(),
      phone: _phone.text.trim(),
      email: _email.text.trim(),
      instagramUrl: _instagram.text.trim(),
      linkedinUrl: _linkedin.text.trim(),
      city: _city.text.trim(),
      tags: [
        for (final t in _tags.text.split(','))
          if (t.trim().isNotEmpty) t.trim(),
      ],
      notes: _notes.text.trim(),
    );
    final result = widget.existing == null
        ? await ref.read(createPartnerProvider)(partner)
        : await ref.read(updatePartnerProvider)(partner);
    if (!mounted) return;
    setState(() => _busy = false);
    if (result.errorOrNull case final PlanLimitException e) {
      await showUpgradeDialog(context, e.message);
      return;
    }
    if (context.report(result, success: 'Partner saved')) context.pop();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: PageBody(
      children: [
        AppTextField(
          key: const Key('partner_name'),
          label: 'Partner name',
          controller: _name,
          validator: Validators.name,
        ),
        AppDropdown<PartnerType>(
          label: 'Type',
          value: _type,
          items: PartnerType.values,
          labelOf: (t) => t.label,
          onChanged: (t) => _type = t ?? _type,
        ),
        AppTextField(
          label: 'Contact person',
          controller: _person,
          maxLength: 80,
        ),
        AppTextField(
          key: const Key('partner_phone'),
          label: 'Phone / WhatsApp',
          hint: '03001234567',
          controller: _phone,
          keyboardType: TextInputType.phone,
          validator: Validators.optionalPhone,
        ),
        AppTextField(
          key: const Key('partner_email'),
          label: 'Email',
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          validator: Validators.optionalEmail,
        ),
        AppTextField(
          key: const Key('partner_city'),
          label: 'City',
          controller: _city,
          maxLength: 80,
        ),
        AppTextField(
          label: 'Instagram link',
          hint: 'https://instagram.com/...',
          controller: _instagram,
          keyboardType: TextInputType.url,
          validator: Validators.optionalUrl,
        ),
        AppTextField(
          label: 'LinkedIn link',
          hint: 'https://linkedin.com/...',
          controller: _linkedin,
          keyboardType: TextInputType.url,
          validator: Validators.optionalUrl,
        ),
        AppTextField(
          label: 'Tags',
          hint: 'Separate with commas',
          controller: _tags,
          maxLength: 200,
        ),
        AppTextField(
          label: 'Notes',
          controller: _notes,
          maxLines: 4,
          maxLength: 2000,
        ),
        AppButton(
          key: const Key('save_partner'),
          label: 'Save partner',
          loading: _busy,
          onPressed: _save,
        ),
      ],
    ),
  );
}
