import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/services/clock.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/dates.dart';
import '../../../core/utils/ids.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/state_views.dart';
import '../domain/task_item.dart';
import 'task_providers.dart';

class TaskTile extends ConsumerWidget {
  const TaskTile({super.key, required this.task, this.about});

  final TaskItem task;

  /// Partner or event name shown next to the date.
  final String? about;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final sure = await ConfirmDialog.show(
      context,
      title: 'Delete task?',
      message: task.title,
    );
    if (!sure || !context.mounted) return;
    final result = await ref.read(deleteTaskProvider)(task.id);
    if (context.mounted) context.report(result, success: 'Task deleted');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(clockProvider)();
    final details = [
      if (task.dueDate != null) Dates.relative(task.dueDate!, now),
      ?about,
    ].join(' · ');
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Checkbox(
        value: task.done,
        onChanged: (done) async {
          final result = await ref.read(saveTaskProvider)(
            task.copyWith(done: done ?? false),
          );
          if (context.mounted) context.report(result);
        },
      ),
      title: Text(
        task.title,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          decoration: task.done ? TextDecoration.lineThrough : null,
          color: task.done ? context.colors.textSecondary : null,
        ),
      ),
      subtitle: details.isEmpty
          ? null
          : Text(
              details,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: task.isOverdue(now) ? context.colors.error : null,
              ),
            ),
      trailing: IconButton(
        tooltip: 'Delete task',
        icon: const Icon(Icons.close, size: 18),
        onPressed: () => _delete(context, ref),
      ),
    );
  }
}

class TaskSheet extends ConsumerStatefulWidget {
  const TaskSheet({super.key, this.partnerId, this.eventId});
  final String? partnerId;
  final String? eventId;

  @override
  ConsumerState<TaskSheet> createState() => _TaskSheetState();
}

class _TaskSheetState extends ConsumerState<TaskSheet> {
  final _title = TextEditingController();
  DateTime? _due;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    final result = await ref.read(saveTaskProvider)(
      TaskItem(
        id: newId(),
        title: _title.text.trim(),
        createdAt: ref.read(clockProvider)(),
        dueDate: _due,
        partnerId: widget.partnerId,
        eventId: widget.eventId,
      ),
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
  Widget build(BuildContext context) {
    final now = ref.watch(clockProvider)();
    return SheetBody(
      title: 'New task',
      children: [
        AppTextField(
          key: const Key('task_title'),
          label: 'Title',
          controller: _title,
          maxLength: 200,
        ),
        DateField(
          label: 'Due date (optional)',
          value: _due,
          text: _due == null ? '' : Dates.day(_due!),
          first: Dates.dateOnly(now),
          last: DateTime(now.year + 2),
          clearable: true,
          onChanged: (d) => setState(() => _due = d),
        ),
        InlineError(_error),
        AppButton(
          key: const Key('save_task'),
          label: 'Add task',
          loading: _busy,
          onPressed: _save,
        ),
      ],
    );
  }
}

/// Tasks belonging to one partner or event.
class TasksSection extends ConsumerWidget {
  const TasksSection({super.key, this.partnerId, this.eventId});
  final String? partnerId;
  final String? eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => SectionCard(
    title: 'Tasks',
    action: AppButton.text(
      label: 'Add',
      icon: Icons.add,
      onPressed: () => showAppSheet<void>(
        context,
        (_) => TaskSheet(partnerId: partnerId, eventId: eventId),
      ),
    ),
    child: AsyncView<List<TaskItem>>(
      value: ref.watch(tasksProvider),
      onRetry: () => ref.invalidate(tasksProvider),
      loading: const LoadingSkeleton(items: 1, itemHeight: 48),
      data: (all) {
        final tasks = [
          for (final t in all)
            if (partnerId != null
                ? t.partnerId == partnerId
                : t.eventId == eventId)
              t,
        ];
        return tasks.isEmpty
            ? const MutedText('No tasks yet.')
            : Column(children: [for (final t in tasks) TaskTile(task: t)]);
      },
    ),
  );
}
