import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/layout.dart';
import '../auth/presentation/auth_providers.dart';
import '../plans/domain/plan.dart';

class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  static const _groups = [
    (
      'AI tools',
      [
        (Icons.auto_awesome, 'Pitch writer', '/pitch'),
        (Icons.mark_chat_read_outlined, 'Reply reader', '/reply'),
      ],
    ),
    (
      'Work',
      [
        (Icons.description_outlined, 'MOUs', '/mous'),
        (Icons.checklist, 'Tasks', '/tasks'),
        (Icons.upload_file_outlined, 'Import partners (CSV)', '/import'),
      ],
    ),
    (
      'Account',
      [
        (Icons.workspace_premium_outlined, 'Plans', '/plans'),
        (Icons.settings_outlined, 'Settings', '/settings'),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider).value;
    final c = context.colors;
    return Scaffold(
      appBar: AppBar(title: const Text('More')),
      body: PageBody(
        children: [
          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: c.primaryContainer,
                child: Icon(Icons.person_outline, color: c.primary),
              ),
              title: Text(
                profile == null || profile.name.isEmpty
                    ? 'Your profile'
                    : profile.name,
              ),
              subtitle: Text(
                [
                  if (profile != null && profile.organisation.isNotEmpty)
                    profile.organisation,
                  '${Plan.of(profile?.plan ?? PlanId.free).name} plan',
                ].join(' · '),
              ),
              onTap: () => context.push('/profile'),
            ),
          ),
          for (final (title, items) in _groups) ...[
            const SizedBox(height: AppSpacing.lg),
            Text(title, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: AppSpacing.sm),
            Card(
              child: Column(
                children: [
                  for (final (icon, label, path) in items)
                    ListTile(
                      leading: Icon(icon, color: c.primary),
                      title: Text(label),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push(path),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
