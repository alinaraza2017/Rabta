import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/state_views.dart';
import '../domain/user_profile.dart';
import 'auth_providers.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('Profile')),
    body: AsyncView<UserProfile>(
      value: ref.watch(profileProvider),
      onRetry: () => ref.invalidate(profileProvider),
      data: (p) => _ProfileForm(profile: p),
    ),
  );
}

class _ProfileForm extends ConsumerStatefulWidget {
  const _ProfileForm({required this.profile});
  final UserProfile profile;

  @override
  ConsumerState<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends ConsumerState<_ProfileForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.profile.name);
  late final _organisation = TextEditingController(
    text: widget.profile.organisation,
  );
  late final _niche = TextEditingController(text: widget.profile.niche);
  late final _city = TextEditingController(text: widget.profile.city);
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [_name, _organisation, _niche, _city]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final result = await ref.read(saveProfileProvider)(
      widget.profile.copyWith(
        name: _name.text.trim(),
        organisation: _organisation.text.trim(),
        niche: _niche.text.trim(),
        city: _city.text.trim(),
      ),
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (context.report(result, success: 'Profile saved')) context.pop();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: PageBody(
      children: [
        MutedText(widget.profile.email),
        const SizedBox(height: 16),
        AppTextField(
          label: 'Your name',
          controller: _name,
          validator: Validators.name,
        ),
        AppTextField(
          label: 'Organisation or community',
          controller: _organisation,
          validator: (v) => Validators.name(v, field: 'Organisation'),
        ),
        AppTextField(label: 'Niche', controller: _niche, maxLength: 80),
        AppTextField(label: 'City', controller: _city, maxLength: 80),
        AppButton(label: 'Save profile', loading: _busy, onPressed: _save),
      ],
    ),
  );
}
