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

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final result = await ref.read(sendPasswordResetProvider)(_email.text);
    if (!mounted) return;
    setState(() => _busy = false);
    final sent = context.report(
      result,
      success: 'If that email has an account, a reset link is on its way.',
    );
    if (sent) context.go('/login');
  }

  @override
  Widget build(BuildContext context) => AuthScaffold(
    title: 'Reset password',
    subtitle: 'We will email you a link to choose a new password.',
    children: [
      Form(
        key: _form,
        child: AppTextField(
          label: 'Email',
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          validator: Validators.email,
          onSubmitted: (_) => _submit(),
        ),
      ),
      AppButton(
        label: 'Send reset link',
        loading: _busy,
        expand: true,
        onPressed: _submit,
      ),
      const SizedBox(height: AppSpacing.sm),
      AppButton.text(
        label: 'Back to login',
        expand: true,
        onPressed: () => context.go('/login'),
      ),
    ],
  );
}
