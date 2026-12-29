import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/ai/ai_service.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../messaging/presentation/ai_providers.dart';
import '../domain/follow_up_agent.dart';

typedef AgentDrafts = AiOutput<List<FollowUpSuggestion>>;

/// Null until the agent has been run.
class FollowUpAgentController extends Notifier<AsyncValue<AgentDrafts?>> {
  @override
  AsyncValue<AgentDrafts?> build() {
    ref.watch(uidProvider);
    return const AsyncData(null);
  }

  Future<void> run({bool refresh = false}) async {
    if (state.isLoading) return;
    state = const AsyncLoading();
    final result = await ref.read(runFollowUpAgentProvider)(refresh: refresh);
    if (!ref.mounted) return;
    state = result.when(
      success: AsyncData.new,
      failure: (e) => AsyncError(e, StackTrace.current),
    );
  }
}

final followUpAgentControllerProvider =
    NotifierProvider<FollowUpAgentController, AsyncValue<AgentDrafts?>>(
      FollowUpAgentController.new,
    );
