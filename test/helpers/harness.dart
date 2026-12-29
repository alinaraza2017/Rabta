import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:rabta/core/services/ai/ai_service.dart';
import 'package:rabta/core/services/ai/fake_ai_client.dart';
import 'package:rabta/core/services/ai/firestore_ai_usage_repository.dart';
import 'package:rabta/core/services/local_store.dart';
import 'package:rabta/features/auth/domain/user_profile.dart';
import 'package:rabta/features/events/data/firestore_event_repository.dart';
import 'package:rabta/features/followups/domain/follow_up_agent.dart';
import 'package:rabta/features/mou/data/firestore_mou_repository.dart';
import 'package:rabta/features/partners/data/firestore_partner_repository.dart';
import 'package:rabta/features/plans/domain/plan.dart';
import 'package:rabta/features/tasks/data/firestore_task_repository.dart';

import 'fakes.dart';

/// Real repositories on an in-memory Firestore, with a scriptable AI.
class Harness {
  final db = FakeFirebaseFirestore();
  final client = FakeAiClient();
  final connectivity = FakeConnectivity();
  final cache = InMemoryLocalStore();
  Plan plan = Plan.pro;

  static const profileValue = UserProfile(
    uid: 'u1',
    email: 'me@rabta.pk',
    name: 'Ayesha',
    organisation: 'GDG Lahore',
  );

  late final partners = FirestorePartnerRepository(db, 'u1');
  late final events = FirestoreEventRepository(db, 'u1');
  late final tasks = FirestoreTaskRepository(db, 'u1');
  late final mous = FirestoreMouRepository(db, 'u1');
  late final usage = FirestoreAiUsageRepository(db, 'u1');

  late final ai = AiService(
    client: client,
    cache: cache,
    usage: usage,
    allowance: (used) async {
      plan.ensureCanUseAi(used);
      return plan.remainingAiDrafts(used);
    },
    connectivity: connectivity,
    clock: () => testNow,
    uid: 'u1',
  );

  late final agent = RunFollowUpAgent(
    partners: partners,
    events: events,
    ai: ai,
    profile: () async => profileValue,
    clock: () => testNow,
  );

  Future<int> get used => usage.used('2026-05');
}
