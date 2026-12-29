import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/layout.dart';
import '../../../core/widgets/state_views.dart';
import '../../events/domain/event.dart';
import '../../events/presentation/event_providers.dart';
import '../../partners/domain/partner.dart';
import '../../partners/presentation/partner_providers.dart';
import '../domain/task_item.dart';
import 'task_providers.dart';
import 'task_widgets.dart';

class TasksScreen extends ConsumerWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final names = <String, String>{
      for (final p in ref.watch(partnersProvider).value ?? const <Partner>[])
        p.id: p.name,
      for (final e in ref.watch(eventsProvider).value ?? const <Event>[])
        e.id: e.title,
    };
    void add() => showAppSheet<void>(context, (_) => const TaskSheet());
    return Scaffold(
      appBar: AppBar(title: const Text('Tasks')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add_task',
        icon: const Icon(Icons.add),
        label: const Text('Task'),
        onPressed: add,
      ),
      body: AsyncView<List<TaskItem>>(
        value: ref.watch(tasksProvider),
        onRetry: () => ref.invalidate(tasksProvider),
        data: (tasks) => tasks.isEmpty
            ? EmptyState(
                icon: Icons.checklist,
                title: 'No tasks',
                message:
                    'Add one here, or let the reply reader create next steps.',
                actionLabel: 'Add a task',
                onAction: add,
              )
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                itemCount: tasks.length,
                itemBuilder: (_, i) => TaskTile(
                  task: tasks[i],
                  about: names[tasks[i].partnerId ?? tasks[i].eventId],
                ),
              ),
      ),
    );
  }
}
