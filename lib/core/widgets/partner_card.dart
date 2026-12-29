import 'package:material_ui/material_ui.dart';

import '../../features/partners/domain/partner.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../utils/dates.dart';
import 'stage_chip.dart';

IconData partnerTypeIcon(PartnerType type) => switch (type) {
  PartnerType.university => Icons.school_outlined,
  PartnerType.foodBrand => Icons.restaurant_outlined,
  PartnerType.techCompany => Icons.memory_outlined,
  PartnerType.society => Icons.groups_outlined,
  PartnerType.other => Icons.handshake_outlined,
};

class PartnerCard extends StatelessWidget {
  const PartnerCard({
    super.key,
    required this.partner,
    required this.now,
    this.onTap,
    this.trailing,
    this.selected = false,
    this.showStage = true,
  });

  final Partner partner;
  final DateTime now;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool selected;
  final bool showStage;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final next = partner.nextFollowUpAt;
    final details = [
      partner.type.label,
      if (partner.city.isNotEmpty) partner.city,
    ].join(' · ');
    return Card(
      color: selected ? c.primaryContainer : null,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: c.primaryContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  partnerTypeIcon(partner.type),
                  size: 20,
                  color: c.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      partner.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleSmall,
                    ),
                    Text(
                      details,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall,
                    ),
                    if (showStage || next != null) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          if (showStage) StageChip(stage: partner.stage),
                          if (next != null)
                            TintedChip(
                              label: 'Follow up: ${Dates.relative(next, now)}',
                              color: Dates.daysBetween(next, now) > 0
                                  ? c.error
                                  : partner.isDue(now)
                                  ? c.warning
                                  : c.textSecondary,
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}
