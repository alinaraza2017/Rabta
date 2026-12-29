# Design patterns

## 1. Repository

**Why**: screens and use cases must not know Firestore, so storage can be
replaced by a fake in tests.
**Where**: interfaces in `lib/features/*/domain/*_repository.dart`,
implementations in `lib/features/*/data/`.

```dart
/// Repository pattern: Firestore implementation of [PartnerRepository].
class FirestorePartnerRepository implements PartnerRepository { ... }
```

## 2. State

**Why**: each pipeline stage has its own label, colour, legal next stages and
follow-up rule. With a `switch`, every new stage meant editing several places.
**Where**: `lib/features/pipeline/domain/pipeline_stage.dart`

```dart
PipelineStage transitionTo(StageId next) {
  final target = PipelineStage.of(next);
  if (!canMoveTo(next)) {
    throw InvalidStageTransitionException(label, target.label);
  }
  return target;
}
```

**Refactoring evidence**: `5a6664a` has the switch version
(`stage_rules.dart`), and `07fbbb9` replaces it. The tests check the same
transitions before and after.

```bash
git show 07fbbb9
```

## 3. Strategy

**Why**: how soon to follow up depends on the relationship: 3 days for a cold
lead, 2 for a warm one, 1 while negotiating. The caller does not care which.
**Where**: `lib/features/followups/domain/follow_up_strategy.dart`. Each State
class supplies its strategy.

```dart
abstract interface class FollowUpStrategy {
  String get name;
  DateTime nextFollowUpAt(DateTime lastContactAt);
}
```

## 4. Template Method

**Why**: every MOU has the same sections in the same order, but the role,
purpose and standard clauses differ per partner type.
**Where**: `lib/features/mou/domain/templates/mou_template.dart`, subclasses in
`partner_mous.dart`.

```dart
build: (_) => [
  ...header(mou),
  ...parties(mou),
  ...obligations(mou),
  ...terms(mou),
  ...signatures(mou),
],
```

## 5. Factory

**Why**: one place decides which template fits a partner. `switch` is
exhaustive, so a new type does not compile until it is handled here.
**Where**: `lib/features/mou/domain/templates/mou_template_factory.dart`

```dart
static MouTemplate create(PartnerType type) => switch (type) {
  PartnerType.university => const UniversityMou(),
  PartnerType.foodBrand => const FoodBrandMou(),
  PartnerType.techCompany => const TechCompanyMou(),
  PartnerType.society || PartnerType.other => const GeneralMou(),
};
```

## 6. Observer

**Why**: a change to one partner must update the board, the dashboard, the
badge and the follow-up list without them calling each other.
**Where**: `lib/features/followups/presentation/follow_up_notifier.dart` and the
stream providers in `lib/features/*/presentation/*_providers.dart`.

```dart
/// Observer pattern: every screen showing partners reacts to this stream.
final partnersProvider = StreamProvider ...
```

## 7. Adapter

**Why**: the Gemini SDK has its own types and errors. The app needs only three
methods, and a fake with the same shape for tests and offline demos.
**Where**: `lib/core/services/ai/ai_client.dart`, `gemini_ai_client.dart`,
`fake_ai_client.dart`.

```dart
abstract interface class AiClient {
  Future<String> generate(String prompt);
  Future<Map<String, dynamic>> generateJson(String prompt, AiSchema schema, {AiImage? image});
  Future<AgentResult> runAgent(String goal, List<AgentTool> tools);
}
```

## Error handling

Not a classic pattern, but used everywhere. Data sources map SDK errors to a
sealed `AppException` with a message that is safe to show
(`lib/core/errors/`). Use cases return `Result<T>`, and screens show
`ErrorView` or a message. AI calls stop after 20 seconds, retry once, and fall
back to the last good answer, marked "cached".
