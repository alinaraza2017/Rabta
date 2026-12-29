import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/dev/demo_seeder.dart';
import '../../core/errors/app_exception.dart';
import '../../core/errors/result.dart';
import '../../core/services/clock.dart';
import '../../core/services/firebase_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/theme_mode_controller.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/feedback.dart';
import '../../core/widgets/layout.dart';
import '../auth/presentation/auth_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _logOut(BuildContext context, WidgetRef ref) async {
    final sure = await ConfirmDialog.show(
      context,
      title: 'Log out?',
      message: 'Your data stays in your account.',
      confirmLabel: 'Log out',
    );
    if (!sure || !context.mounted) return;
    final result = await ref.read(logOutProvider)();
    if (context.mounted) context.report(result);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeModeProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: PageBody(
        children: [
          SectionCard(
            title: 'Appearance',
            child: SegmentedButton<ThemeMode>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: ThemeMode.system, label: Text('System')),
                ButtonSegment(value: ThemeMode.light, label: Text('Light')),
                ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
              ],
              selected: {mode},
              onSelectionChanged: (s) =>
                  ref.read(themeModeProvider.notifier).set(s.first),
            ),
          ),
          const SectionCard(
            title: 'Language',
            child: MutedText(
              'The app is in English. Pitches can be written in English or '
              'Urdu: choose the language in the pitch writer.',
            ),
          ),
          if (kDebugMode) const DeveloperSection(),
          SectionCard(
            title: 'Account',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppButton.secondary(
                  key: const Key('log_out'),
                  label: 'Log out',
                  icon: Icons.logout,
                  onPressed: () => _logOut(context, ref),
                ),
                const SizedBox(height: 8),
                TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: context.colors.error,
                  ),
                  onPressed: () => showAppSheet<void>(
                    context,
                    (_) => const _DeleteAccountSheet(),
                  ),
                  child: const Text('Delete account'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DeleteAccountSheet extends ConsumerStatefulWidget {
  const _DeleteAccountSheet();

  @override
  ConsumerState<_DeleteAccountSheet> createState() =>
      _DeleteAccountSheetState();
}

class _DeleteAccountSheetState extends ConsumerState<_DeleteAccountSheet> {
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final result = _password.text.isEmpty
        ? const Failure<void>(ValidationException('Enter your password.'))
        : await ref.read(deleteAccountProvider)(
            ref.read(uidProvider),
            _password.text,
          );
    if (!mounted) return;
    if (result.errorOrNull case final error?) {
      setState(() {
        _busy = false;
        _error = error.message;
      });
      return;
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => SheetBody(
    title: 'Delete account',
    children: [
      const Text(
        'This permanently deletes your partners, history, events, MOUs, '
        'files and login. There is no undo.',
      ),
      const SizedBox(height: 16),
      AppTextField(
        label: 'Confirm with your password',
        controller: _password,
        obscure: true,
      ),
      InlineError(_error),
      FilledButton(
        style: FilledButton.styleFrom(backgroundColor: context.colors.error),
        onPressed: _busy ? null : _delete,
        child: Text(_busy ? 'Deleting...' : 'Delete everything'),
      ),
    ],
  );
}

/// Debug builds only: fills the account with invented data.
class DeveloperSection extends ConsumerStatefulWidget {
  const DeveloperSection({super.key});

  @override
  ConsumerState<DeveloperSection> createState() => _DeveloperSectionState();
}

class _DeveloperSectionState extends ConsumerState<DeveloperSection> {
  bool _busy = false;

  Future<void> _run(
    String success,
    Future<void> Function(DemoSeeder seeder) action,
  ) async {
    setState(() => _busy = true);
    final seeder = DemoSeeder(
      ref.read(firestoreProvider),
      ref.read(uidProvider),
      ref.read(clockProvider),
    );
    final result = await Result.guard(() => action(seeder));
    if (!mounted) return;
    setState(() => _busy = false);
    context.report(result, success: success);
  }

  Future<void> _clear() async {
    final sure = await ConfirmDialog.show(
      context,
      title: 'Clear demo data?',
      message: 'Only seeded items are removed. Your own data stays.',
      confirmLabel: 'Clear',
    );
    if (sure) await _run('Demo data cleared', (s) => s.clear());
  }

  @override
  Widget build(BuildContext context) => SectionCard(
    title: 'Developer',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_busy) const LinearProgressIndicator(),
        AppButton.text(
          label: 'Seed demo data',
          onPressed: _busy
              ? null
              : () => _run('Demo data added', (s) => s.seed()),
        ),
        AppButton.text(
          label: 'Seed 2,000 partners (performance)',
          onPressed: _busy
              ? null
              : () => _run('2,000 partners added', (s) => s.seedLarge()),
        ),
        AppButton.text(
          label: 'Clear demo data',
          onPressed: _busy ? null : _clear,
        ),
      ],
    ),
  );
}
