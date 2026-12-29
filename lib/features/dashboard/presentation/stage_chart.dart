import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/stage_chip.dart';
import '../../pipeline/domain/pipeline_stage.dart';
import '../../pipeline/domain/stage_id.dart';

/// Horizontal bars in pipeline order. Each bar has the colour of its stage,
/// its name on the left and its value on the right.
class StageChart extends StatelessWidget {
  const StageChart({super.key, required this.perStage});
  final Map<StageId, int> perStage;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final max = perStage.values.fold(1, (a, b) => a > b ? a : b);
    AxisTitles titles(double size, String Function(PipelineStage s) label) =>
        AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: size,
            getTitlesWidget: (value, meta) => SideTitleWidget(
              meta: meta,
              child: Text(
                label(PipelineStage.all[value.toInt()]),
                style: text.bodySmall,
              ),
            ),
          ),
        );
    return Semantics(
      label: [
        for (final s in PipelineStage.all) '${s.label}: ${perStage[s.id]}',
      ].join(', '),
      excludeSemantics: true,
      child: SizedBox(
        height: 260,
        child: BarChart(
          BarChartData(
            rotationQuarterTurns: 1,
            maxY: max.toDouble(),
            alignment: BarChartAlignment.spaceBetween,
            borderData: FlBorderData(show: false),
            gridData: const FlGridData(show: false),
            barTouchData: const BarTouchData(enabled: false),
            titlesData: FlTitlesData(
              leftTitles: const AxisTitles(),
              rightTitles: const AxisTitles(),
              bottomTitles: titles(88, (s) => s.label),
              topTitles: titles(36, (s) => '${perStage[s.id]}'),
            ),
            barGroups: [
              for (final (i, s) in PipelineStage.all.indexed)
                BarChartGroupData(
                  x: i,
                  barRods: [
                    BarChartRodData(
                      toY: perStage[s.id]!.toDouble(),
                      width: 16,
                      color: stageColor(context, s.id),
                      borderRadius: BorderRadius.circular(4),
                      backDrawRodData: BackgroundBarChartRodData(
                        show: true,
                        toY: max.toDouble(),
                        color: context.colors.border.withValues(alpha: 0.4),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
