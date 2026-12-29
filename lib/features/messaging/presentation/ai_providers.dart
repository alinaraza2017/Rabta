import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/ai/ai_client.dart';
import '../../../core/services/ai/ai_service.dart';
import '../../../core/services/ai/fake_ai_client.dart';
import '../../../core/services/ai/firestore_ai_usage_repository.dart';
import '../../../core/services/ai/gemini_ai_client.dart';
import '../../../core/services/clock.dart';
import '../../../core/services/connectivity.dart';
import '../../../core/services/external_launcher.dart';
import '../../../core/services/firebase_providers.dart';
import '../../../core/services/local_store.dart';
import '../../../core/utils/dates.dart';
import '../../auth/domain/user_profile.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../events/presentation/event_providers.dart';
import '../../followups/domain/follow_up_agent.dart';
import '../../partners/presentation/partner_providers.dart';
import '../../tasks/presentation/task_providers.dart';
import '../domain/messaging_usecases.dart';

/// `--dart-define=AI_MODE=fake` runs the whole app without Gemini.
const usesFakeAi = String.fromEnvironment('AI_MODE') == 'fake';

final aiClientProvider = Provider<AiClient>(
  (_) => usesFakeAi ? FakeAiClient() : GeminiAiClient(FirebaseAI.googleAI()),
);

final aiUsageRepositoryProvider = Provider<AiUsageRepository>(
  (ref) => FirestoreAiUsageRepository(
    ref.watch(firestoreProvider),
    ref.watch(uidProvider),
  ),
);

final aiUsageProvider = StreamProvider<int>(
  (ref) => ref
      .watch(aiUsageRepositoryProvider)
      .watch(Dates.monthKey(ref.watch(clockProvider)())),
);

final aiServiceProvider = Provider<AiService>((ref) {
  final currentPlan = ref.watch(currentPlanProvider);
  return AiService(
    client: ref.watch(aiClientProvider),
    cache: ref.watch(aiCacheStoreProvider),
    usage: ref.watch(aiUsageRepositoryProvider),
    connectivity: ref.watch(connectivityProvider),
    clock: ref.watch(clockProvider),
    uid: ref.watch(uidProvider),
    allowance: (used) async {
      final plan = await currentPlan();
      plan.ensureCanUseAi(used);
      return plan.remainingAiDrafts(used);
    },
  );
});

final currentProfileProvider = Provider<CurrentProfile>((ref) {
  final profiles = ref.watch(profileRepositoryProvider);
  final uid = ref.watch(uidProvider);
  return () async =>
      await profiles.get(uid) ?? UserProfile(uid: uid, email: '');
});

final writePitchProvider = Provider(
  (ref) => WritePitch(
    ref.watch(aiServiceProvider),
    ref.watch(currentProfileProvider),
  ),
);
final rewriteFollowUpProvider = Provider(
  (ref) => RewriteFollowUp(
    ref.watch(aiServiceProvider),
    ref.watch(partnerRepositoryProvider),
    ref.watch(currentProfileProvider),
  ),
);
final readReplyProvider = Provider(
  (ref) => ReadReply(ref.watch(aiServiceProvider), ref.watch(clockProvider)),
);
final applyReplyProvider = Provider(
  (ref) => ApplyReply(
    ref.watch(partnerRepositoryProvider),
    ref.watch(taskRepositoryProvider),
    ref.watch(clockProvider),
  ),
);
final sendApprovedMessageProvider = Provider(
  (ref) => SendApprovedMessage(
    ref.watch(externalLauncherProvider),
    ref.watch(logInteractionProvider),
    ref.watch(clockProvider),
  ),
);
final runFollowUpAgentProvider = Provider(
  (ref) => RunFollowUpAgent(
    partners: ref.watch(partnerRepositoryProvider),
    events: ref.watch(eventRepositoryProvider),
    ai: ref.watch(aiServiceProvider),
    profile: ref.watch(currentProfileProvider),
    clock: ref.watch(clockProvider),
  ),
);
