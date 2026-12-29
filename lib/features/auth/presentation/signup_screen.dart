import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/feedback.dart';
import 'auth_providers.dart';
import 'auth_scaffold.dart';

class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _organisation = TextEditingController();
  final _niche = TextEditingController();
  final _city = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [_name, _organisation, _niche, _city, _email, _password]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final result = await ref.read(signUpProvider)(
      email: _email.text,
      password: _password.text,
      name: _name.text,
      organisation: _organisation.text,
      niche: _niche.text,
      city: _city.text,
    );
    // The router may already have replaced this screen after sign-up.
    if (!mounted) return;
    setState(() => _busy = false);
    context.report(result);
  }

  @override
  Widget build(BuildContext context) => AuthScaffold(
    title: 'Create your account',
    subtitle: 'Start on the Free plan. No card needed.',
    children: [
      Form(
        key: _form,
        child: Column(
          children: [
            AppTextField(
              key: const Key('signup_name'),
              label: 'Your name',
              controller: _name,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.name],
              validator: Validators.name,
            ),
            AppTextField(
              key: const Key('signup_organisation'),
              label: 'Organisation or community',
              controller: _organisation,
              textInputAction: TextInputAction.next,
              validator: (v) => Validators.name(v, field: 'Organisation'),
            ),
            AppTextField(
              label: 'Niche',
              hint: 'e.g. Tech events',
              controller: _niche,
              maxLength: 80,
              textInputAction: TextInputAction.next,
            ),
            AppTextField(
              label: 'City',
              controller: _city,
              maxLength: 80,
              textInputAction: TextInputAction.next,
            ),
            AppTextField(
              key: const Key('signup_email'),
              label: 'Email',
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              validator: Validators.email,
            ),
            AppTextField(
              key: const Key('signup_password'),
              label: 'Password',
              controller: _password,
              obscure: true,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.newPassword],
              validator: Validators.password,
              onSubmitted: (_) => _submit(),
            ),
          ],
        ),
      ),
      AppButton(
        key: const Key('signup_submit'),
        label: 'Create account',
        loading: _busy,
        expand: true,
        onPressed: _submit,
      ),
      const SizedBox(height: AppSpacing.sm),
      AppButton.text(
        label: 'I already have an account',
        expand: true,
        onPressed: () => context.go('/login'),
      ),
    ],
  );
}
