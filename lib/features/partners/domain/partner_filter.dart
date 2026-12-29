import '../../pipeline/domain/stage_id.dart';
import 'partner.dart';

/// Search text plus optional type, stage and city filters.
class PartnerFilter {
  const PartnerFilter({this.query = '', this.type, this.stage, this.city});

  final String query;
  final PartnerType? type;
  final StageId? stage;
  final String? city;

  bool get isActive =>
      query.trim().isNotEmpty || type != null || stage != null || city != null;

  PartnerFilter copyWith({
    String? query,
    PartnerType? Function()? type,
    StageId? Function()? stage,
    String? Function()? city,
  }) => PartnerFilter(
    query: query ?? this.query,
    type: type == null ? this.type : type(),
    stage: stage == null ? this.stage : stage(),
    city: city == null ? this.city : city(),
  );

  List<Partner> apply(List<Partner> partners) {
    final q = query.trim().toLowerCase();
    return [
      for (final p in partners)
        if ((type == null || p.type == type) &&
            (stage == null || p.stage == stage) &&
            (city == null || p.city == city) &&
            (q.isEmpty || _matches(p, q)))
          p,
    ];
  }

  static bool _matches(Partner p, String q) =>
      p.name.toLowerCase().contains(q) ||
      p.contactPerson.toLowerCase().contains(q) ||
      p.city.toLowerCase().contains(q) ||
      p.tags.any((t) => t.toLowerCase().contains(q));
}
