import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Explains a reached plan limit and offers the Plans screen.
Future<void> showUpgradeDialog(BuildContext context, String message) async {
  final upgrade = await showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: const Text('Plan limit reached'),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialog, false),
          child: const Text('Not now'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialog, true),
          child: const Text('See plans'),
        ),
      ],
    ),
  );
  if ((upgrade ?? false) && context.mounted) await context.push('/plans');
}
