import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/services/clock.dart';
import '../../../core/services/firebase_providers.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../events/presentation/event_providers.dart';
import '../../plans/domain/plan.dart';
import '../../tasks/presentation/task_providers.dart';
import '../data/firestore_partner_repository.dart';
import '../domain/csv_import.dart';
import '../domain/interaction.dart';
import '../domain/partner.dart';
import '../domain/partner_filter.dart';
import '../domain/partner_repository.dart';
import '../domain/partner_usecases.dart';

final partnerRepositoryProvider = Provider<PartnerRepository>(
  (ref) => FirestorePartnerRepository(
    ref.watch(firestoreProvider),
    ref.watch(uidProvider),
  ),
);

/// Reads the plan from the profile. A missing profile means Free.
final currentPlanProvider = Provider<CurrentPlan>((ref) {
  final profiles = ref.watch(profileRepositoryProvider);
  final uid = ref.watch(uidProvider);
  return () async => Plan.of((await profiles.get(uid))?.plan ?? PlanId.free);
});

/// Observer pattern: every screen showing partners reacts to this stream.
final partnersProvider = StreamProvider<List<Partner>>(
  (ref) => ref.watch(partnerRepositoryProvider).watchAll(),
);

final partnerProvider = Provider.autoDispose
    .family<AsyncValue<Partner>, String>(
      (ref, id) => ref
          .watch(partnersProvider)
          .whenData(
            (all) =>
                all.where((p) => p.id == id).firstOrNull ??
                (throw const NotFoundException(
                  message: 'This partner no longer exists.',
                )),
          ),
    );

final interactionsProvider = StreamProvider.autoDispose
    .family<List<Interaction>, ({String partnerId, int limit})>(
      (ref, key) => ref
          .watch(partnerRepositoryProvider)
          .watchInteractions(key.partnerId, limit: key.limit),
    );

final recentInteractionsProvider = StreamProvider<List<Interaction>>(
  (ref) => ref.watch(partnerRepositoryProvider).watchRecentInteractions(),
);

class PartnerFilterController extends Notifier<PartnerFilter> {
  @override
  PartnerFilter build() {
    ref.watch(uidProvider); // A new user starts with a clean filter.
    return const PartnerFilter();
  }

  void update(PartnerFilter Function(PartnerFilter f) change) =>
      state = change(state);

  void clear() => state = const PartnerFilter();
}

final partnerFilterProvider =
    NotifierProvider<PartnerFilterController, PartnerFilter>(
      PartnerFilterController.new,
    );

final filteredPartnersProvider = Provider<AsyncValue<List<Partner>>>((ref) {
  final filter = ref.watch(partnerFilterProvider);
  return ref.watch(partnersProvider).whenData(filter.apply);
});

final partnerCitiesProvider = Provider<List<String>>((ref) {
  final partners = ref.watch(partnersProvider).value ?? const [];
  return {
    for (final p in partners)
      if (p.city.isNotEmpty) p.city,
  }.toList()..sort();
});

final createPartnerProvider = Provider(
  (ref) => CreatePartner(
    ref.watch(partnerRepositoryProvider),
    ref.watch(currentPlanProvider),
  ),
);
final updatePartnerProvider = Provider(
  (ref) => UpdatePartner(ref.watch(partnerRepositoryProvider)),
);
final deletePartnerProvider = Provider(
  (ref) => DeletePartner(ref.watch(partnerRepositoryProvider), [
    ref.watch(eventRepositoryProvider).unlinkPartner,
    ref.watch(taskRepositoryProvider).deleteForPartner,
    (id) => ref.read(documentRepositoryProvider).deleteAllFor(id),
  ]),
);
final parsePartnersCsvProvider = Provider(
  (ref) => ParsePartnersCsv(ref.watch(clockProvider)),
);
final importPartnersProvider = Provider(
  (ref) => ImportPartners(
    ref.watch(partnerRepositoryProvider),
    ref.watch(currentPlanProvider),
  ),
);
final changeStageProvider = Provider(
  (ref) => ChangeStage(
    ref.watch(partnerRepositoryProvider),
    ref.watch(clockProvider),
  ),
);
final logInteractionProvider = Provider(
  (ref) => LogInteraction(
    ref.watch(partnerRepositoryProvider),
    ref.watch(clockProvider),
  ),
);
