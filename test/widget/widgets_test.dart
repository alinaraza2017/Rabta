import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rabta/core/errors/app_exception.dart';
import 'package:rabta/core/errors/result.dart';
import 'package:rabta/core/services/ai/ai_service.dart';
import 'package:rabta/core/theme/app_theme.dart';
import 'package:rabta/core/widgets/ai_draft_sheet.dart';
import 'package:rabta/core/widgets/state_views.dart';
import 'package:rabta/features/pipeline/domain/pipeline_stage.dart';
import 'package:rabta/features/plans/domain/plan.dart';

import '../helpers/app_harness.dart';
import '../helpers/fakes.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(body: child),
    ),
  );

  testWidgets('EmptyState runs its action', (tester) async {
    var tapped = false;
    await pump(
      tester,
      EmptyState(
        icon: Icons.add,
        title: 'Nothing',
        actionLabel: 'Add',
        onAction: () => tapped = true,
      ),
    );
    await tester.tap(find.text('Add'));
    expect(tapped, isTrue);
  });

  testWidgets('ErrorView hides technical details and retries', (tester) async {
    var retried = false;
    await pump(
      tester,
      ErrorView(error: StateError('secret'), onRetry: () => retried = true),
    );
    expect(find.textContaining('secret'), findsNothing);
    expect(find.textContaining('Something went wrong'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    expect(retried, isTrue);
  });

  group('AiDraftSheet', () {
    late List<String> approved;
    late Result<AiOutput<String>> next;
    Future<Result<Object?>> Function(String)? onApprove;

    setUp(() {
      approved = [];
      next = const Success(AiOutput('Second draft'));
      onApprove = null;
    });

    Future<void> pumpSheet(WidgetTester tester, {bool cached = false}) => pump(
      tester,
      AiDraftSheet(
        title: 'Draft',
        draft: 'First draft',
        fromCache: cached,
        onRegenerate: (_) async => next,
        onApprove:
            onApprove ??
            (text) async {
              approved.add(text);
              return const Success(null);
            },
      ),
    );
    TextField field(WidgetTester tester) =>
        tester.widget(find.byKey(const Key('ai_draft_text')));

    testWidgets('is read-only until Edit, then approves the edited text', (
      tester,
    ) async {
      await pumpSheet(tester);
      expect(field(tester).readOnly, isTrue);
      await tester.tap(find.byKey(const Key('ai_edit')));
      await tester.pump();
      await tester.enterText(find.byKey(const Key('ai_draft_text')), 'Mine');
      await tester.tap(find.byKey(const Key('ai_approve')));
      await tester.pump();
      expect(approved, ['Mine']);
    });

    testWidgets('Regenerate replaces the text', (tester) async {
      await pumpSheet(tester);
      await tester.tap(find.byKey(const Key('ai_regenerate')));
      await tester.pumpAndSettle();
      expect(field(tester).controller!.text, 'Second draft');
    });

    testWidgets('a failed Regenerate keeps the draft and explains', (
      tester,
    ) async {
      next = const Failure(AiTimeoutException());
      await pumpSheet(tester);
      await tester.tap(find.byKey(const Key('ai_regenerate')));
      await tester.pumpAndSettle();
      expect(field(tester).controller!.text, 'First draft');
      expect(find.textContaining('took too long'), findsOneWidget);
    });

    testWidgets('a failed Approve stays open with the message', (tester) async {
      onApprove = (_) async =>
          const Failure(ValidationException('Add a phone number'));
      await pumpSheet(tester);
      await tester.tap(find.byKey(const Key('ai_approve')));
      await tester.pumpAndSettle();
      expect(find.text('Add a phone number'), findsOneWidget);
    });

    testWidgets('marks cached answers', (tester) async {
      await pumpSheet(tester, cached: true);
      expect(find.textContaining('cached'), findsOneWidget);
    });
  });

  testWidgets('partner form validates before saving', (tester) async {
    final h = AppHarness();
    await h.saveProfile();
    await h.pump(tester, size: const Size(411, 891));
    await tapVisible(tester, find.text('Add a partner'));
    await tester.enterText(find.byKey(const Key('partner_phone')), '123');
    await tapVisible(tester, find.byKey(const Key('save_partner')));
    expect(find.text('Name is required', skipOffstage: false), findsOneWidget);
    expect(
      find.textContaining('03XXXXXXXXX', skipOffstage: false),
      findsOneWidget,
    );
    expect((await h.db.collection('users/u1/partners').get()).docs, isEmpty);
  });

  testWidgets('the 26th partner on Free opens the upgrade dialog', (
    tester,
  ) async {
    final h = AppHarness();
    await h.saveProfile();
    for (var i = 0; i < Plan.free.maxPartners!; i++) {
      await h.db.doc('users/u1/partners/p$i').set(partner('p$i').toJson());
    }
    await h.pump(tester, size: const Size(411, 891));
    await tapVisible(tester, find.text('Pipeline'));
    await tapVisible(tester, find.byKey(const Key('add_partner')));
    await tester.enterText(find.byKey(const Key('partner_name')), 'One more');
    await tapVisible(tester, find.byKey(const Key('save_partner')));
    expect(find.text('Plan limit reached'), findsOneWidget);
    await tapVisible(tester, find.text('See plans'));
    await tapVisible(tester, find.byKey(const Key('choose_pro')));
    await tapVisible(tester, find.text('Pay (simulated)'));
    expect((await h.db.doc('users/u1').get()).data()!['plan'], PlanId.pro.name);
  });

  testWidgets('the board shows all seven stages', (tester) async {
    final h = AppHarness();
    await h.saveProfile();
    await h.db.doc('users/u1/partners/a').set(partner('a').toJson());
    await h.pump(tester, size: const Size(2600, 900));
    await tapVisible(tester, find.text('Pipeline').first);
    for (final stage in PipelineStage.all) {
      expect(find.text(stage.label), findsOneWidget);
    }
  });

  testWidgets('the stage menu offers only legal moves', (tester) async {
    final h = AppHarness();
    await h.saveProfile();
    await h.db.doc('users/u1/partners/a').set(partner('a').toJson());
    await h.pump(tester, size: const Size(411, 891));
    await tapVisible(tester, find.text('Pipeline'));
    await tapVisible(tester, find.byKey(const Key('stage_menu_a')));
    expect(find.byKey(const Key('stage_contacted')), findsOneWidget);
    expect(find.byKey(const Key('stage_delivered')), findsNothing);
  });

  testWidgets('deleting a partner asks first', (tester) async {
    final h = AppHarness();
    await h.saveProfile();
    await h.db.doc('users/u1/partners/a').set(partner('a').toJson());
    await h.pump(tester, size: const Size(411, 891));
    Future<bool> exists() async =>
        (await h.db.doc('users/u1/partners/a').get()).exists;
    await tapVisible(tester, find.text('Pipeline'));
    await tapVisible(tester, find.text('Partner a'));
    await tapVisible(tester, find.byTooltip('More'));
    await tapVisible(tester, find.text('Delete'));
    await tapVisible(tester, find.text('Cancel'));
    expect(await exists(), isTrue);
    await tapVisible(tester, find.byTooltip('More'));
    await tapVisible(tester, find.text('Delete'));
    await tapVisible(tester, find.text('Delete').last);
    expect(await exists(), isFalse);
  });
}
