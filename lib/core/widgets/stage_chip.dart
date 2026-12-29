import 'package:material_ui/material_ui.dart';

import '../../features/pipeline/domain/pipeline_stage.dart';
import '../../features/pipeline/domain/stage_id.dart';
import '../theme/app_colors.dart';

/// Stage colour adjusted so it stays visible on dark surfaces.
Color stageColor(BuildContext context, StageId id) {
  final base = PipelineStage.of(id).color;
  return Theme.of(context).brightness == Brightness.dark
      ? Color.lerp(base, Colors.white, 0.35)!
      : base;
}

/// Small tinted label with a coloured dot.
class TintedChip extends StatelessWidget {
  const TintedChip({super.key, required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(color: context.colors.textPrimary),
          ),
        ),
      ],
    ),
  );
}

class StageChip extends StatelessWidget {
  const StageChip({super.key, required this.stage});
  final StageId stage;

  @override
  Widget build(BuildContext context) => TintedChip(
    label: PipelineStage.of(stage).label,
    color: stageColor(context, stage),
  );
}
