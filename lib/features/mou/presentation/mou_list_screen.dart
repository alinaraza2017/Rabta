import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/dates.dart';
import '../../../core/widgets/stage_chip.dart';
import '../../../core/widgets/state_views.dart';
import '../domain/mou.dart';
import 'mou_providers.dart';

class MouStatusChip extends StatelessWidget {
  const MouStatusChip({super.key, required this.status});
  final MouStatus status;

  @override
  Widget build(BuildContext context) => TintedChip(
    label: status.label,
    color: switch (status) {
      MouStatus.draft => context.colors.textSecondary,
      MouStatus.sent => context.colors.warning,
      MouStatus.signed => context.colors.success,
    },
  );
}

class MouListScreen extends ConsumerWidget {
  const MouListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('MOUs')),
    floatingActionButton: FloatingActionButton.extended(
      heroTag: 'add_mou',
      icon: const Icon(Icons.add),
      label: const Text('MOU'),
      onPressed: () => context.push('/mous/new'),
    ),
    body: AsyncView<List<Mou>>(
      value: ref.watch(mousProvider),
      onRetry: () => ref.invalidate(mousProvider),
      data: (mous) => mous.isEmpty
          ? EmptyState(
              icon: Icons.description_outlined,
              title: 'No MOUs yet',
              message: 'Turn an agreed collaboration into a clear document.',
              actionLabel: 'Create an MOU',
              onAction: () => context.push('/mous/new'),
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              itemCount: mous.length,
              itemBuilder: (_, i) {
                final m = mous[i];
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Card(
                    child: ListTile(
                      title: Text(
                        m.partnerName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      subtitle: Text(
                        [
                          if (m.eventTitle.isNotEmpty) m.eventTitle,
                          Dates.day(m.createdAt),
                        ].join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: MouStatusChip(status: m.status),
                      onTap: () => context.push('/mous/${m.id}'),
                    ),
                  ),
                );
              },
            ),
    ),
  );
}
