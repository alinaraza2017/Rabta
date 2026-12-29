import '../../mou/domain/mou.dart';
import '../../partners/domain/partner.dart';
import '../../pipeline/domain/stage_id.dart';

class DashboardStats {
  const DashboardStats({
    required this.totalPartners,
    required this.dueToday,
    required this.replyRate,
    required this.signedMous,
    required this.perStage,
  });

  factory DashboardStats.from(
    List<Partner> partners,
    List<Mou> mous,
    DateTime now,
  ) {
    final perStage = {for (final s in StageId.values) s: 0};
    var due = 0;
    var contacted = 0;
    var replied = 0;
    for (final p in partners) {
      perStage[p.stage] = perStage[p.stage]! + 1;
      if (p.isDue(now)) due++;
      if (p.lastContactAt != null) contacted++;
      if (p.lastReplyAt != null) replied++;
    }
    return DashboardStats(
      totalPartners: partners.length,
      dueToday: due,
      replyRate: contacted == 0
          ? 0
          : (replied / contacted * 100).round().clamp(0, 100),
      signedMous: mous.where((m) => m.status == MouStatus.signed).length,
      perStage: perStage,
    );
  }

  final int totalPartners;
  final int dueToday;

  /// Percentage of contacted partners who replied at least once.
  final int replyRate;
  final int signedMous;
  final Map<StageId, int> perStage;
}
