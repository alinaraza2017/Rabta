import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/stage_chip.dart';
import '../../partners/domain/partner.dart';
import '../../partners/presentation/partner_providers.dart';
import '../domain/pipeline_stage.dart';
import '../domain/stage_id.dart';

/// Offers only the transitions the partner's current state allows.
class StageMenu extends ConsumerWidget {
  const StageMenu({super.key, required this.partner, this.child});

  final Partner partner;
  final Widget? child;

  Future<void> _move(BuildContext context, WidgetRef ref, StageId to) async {
    if (to == StageId.lost) {
      final sure = await ConfirmDialog.show(
        context,
        title: 'Mark as lost?',
        message:
            '${partner.name} will stop getting follow-ups. '
            'You can reopen it later.',
        confirmLabel: 'Mark lost',
      );
      if (!sure) return;
    }
    final result = await ref.read(changeStageProvider)(partner.id, to);
    if (!context.mounted) return;
    context.report(
      result,
      success: '${partner.name} moved to ${PipelineStage.of(to).label}',
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => PopupMenuButton<StageId>(
    key: Key('stage_menu_${partner.id}'),
    tooltip: 'Change stage',
    onSelected: (to) => _move(context, ref, to),
    itemBuilder: (_) => [
      for (final next in PipelineStage.of(partner.stage).allowedNext)
        PopupMenuItem(
          key: Key('stage_${next.name}'),
          value: next,
          child: StageChip(stage: next),
        ),
    ],
    icon: child == null ? const Icon(Icons.swap_horiz, size: 20) : null,
    child: child,
  );
}
