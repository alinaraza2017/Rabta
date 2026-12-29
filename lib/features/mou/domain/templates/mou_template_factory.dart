import '../../../partners/domain/partner.dart';
import 'mou_template.dart';
import 'partner_mous.dart';

/// Factory pattern: callers never choose a concrete template themselves.
abstract final class MouTemplateFactory {
  static MouTemplate create(PartnerType type) => switch (type) {
    PartnerType.university => const UniversityMou(),
    PartnerType.foodBrand => const FoodBrandMou(),
    PartnerType.techCompany => const TechCompanyMou(),
    PartnerType.society || PartnerType.other => const GeneralMou(),
  };
}
