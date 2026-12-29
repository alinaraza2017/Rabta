import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/services/clock.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/partner_card.dart';
import '../../../core/widgets/stage_chip.dart';
import '../../partners/domain/partner.dart';
import '../domain/pipeline_stage.dart';
import 'stage_menu.dart';

/// Kanban board: one lazily built column per stage.
class PipelineBoard extends StatelessWidget {
  const PipelineBoard({super.key, required this.partners});
  final List<Partner> partners;

  @override
  Widget build(BuildContext context) {
    final byStage = {for (final s in PipelineStage.all) s.id: <Partner>[]};
    for (final p in partners) {
      byStage[p.stage]!.add(p);
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth * 0.8).clamp(240.0, 300.0);
        return ListView.builder(
          key: const Key('pipeline_board'),
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.all(AppSpacing.sm),
          itemCount: PipelineStage.all.length,
          itemBuilder: (_, i) {
            final stage = PipelineStage.all[i];
            return SizedBox(
              width: width,
              child: _StageColumn(stage: stage, partners: byStage[stage.id]!),
            );
          },
        );
      },
    );
  }
}

class _StageColumn extends ConsumerWidget {
  const _StageColumn({required this.stage, required this.partners});

  final PipelineStage stage;
  final List<Partner> partners;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = stageColor(context, stage.id);
    final now = ref.watch(clockProvider)();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(AppSpacing.radius),
          border: Border.all(color: context.colors.border),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      stage.label,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                  Text(
                    '${partners.length}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Expanded(
              child: partners.isEmpty
                  ? Center(
                      child: Text(
                        'No partners here',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(8, 0, 8, 80),
                      itemCount: partners.length,
                      itemBuilder: (_, i) {
                        final p = partners[i];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: PartnerCard(
                            partner: p,
                            now: now,
                            showStage: false,
                            onTap: () => context.push('/partners/${p.id}'),
                            trailing: StageMenu(partner: p),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
