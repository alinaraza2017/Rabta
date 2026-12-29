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

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final result = await ref.read(logInProvider)(_email.text, _password.text);
    if (!mounted) return;
    setState(() => _busy = false);
    // On success the router redirects by itself.
    context.report(result);
  }

  @override
  Widget build(BuildContext context) => AuthScaffold(
    title: 'Welcome back',
    subtitle: 'Log in to manage your partnerships.',
    children: [
      Form(
        key: _form,
        child: Column(
          children: [
            AppTextField(
              key: const Key('login_email'),
              label: 'Email',
              controller: _email,
              icon: Icons.mail_outline,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              validator: Validators.email,
            ),
            AppTextField(
              key: const Key('login_password'),
              label: 'Password',
              controller: _password,
              icon: Icons.lock_outline,
              obscure: true,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              validator: (v) => Validators.required(v, field: 'Password'),
              onSubmitted: (_) => _submit(),
            ),
          ],
        ),
      ),
      Align(
        alignment: Alignment.centerRight,
        child: AppButton.text(
          label: 'Forgot password?',
          onPressed: () => context.push('/forgot-password'),
        ),
      ),
      const SizedBox(height: AppSpacing.sm),
      AppButton(
        key: const Key('login_submit'),
        label: 'Log in',
        loading: _busy,
        expand: true,
        onPressed: _submit,
      ),
      const SizedBox(height: AppSpacing.sm),
      AppButton.text(
        label: 'New here? Create an account',
        expand: true,
        onPressed: () => context.push('/signup'),
      ),
    ],
  );
}
