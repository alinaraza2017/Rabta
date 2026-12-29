import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rabta/features/mou/domain/mou.dart';
import 'package:rabta/features/pipeline/domain/stage_id.dart';

import 'app_harness.dart';

/// System test: sign up -> add partner -> log interaction -> follow-up appears
/// -> approve -> generate MOU -> mark signed -> dashboard updates.
///
/// Runs headless (`test/system`) and on a device (`integration_test`).
Future<void> runAppFlow(WidgetTester tester) async {
  final h = AppHarness(signedIn: false);
  await h.pump(tester);
  Finder key(String k) => find.byKey(Key(k));
  Future<void> type(String k, String text) async {
    await tester.ensureVisible(key(k));
    await tester.enterText(key(k), text);
  }

  Future<Map<String, dynamic>> onlyDoc(String collection) async =>
      (await h.db
              .collection('users/${h.auth.currentUser!.uid}/$collection')
              .get())
          .docs
          .single
          .data();

  // Sign up.
  await tapVisible(tester, find.text('New here? Create an account'));
  await type('signup_name', 'Ayesha Malik');
  await type('signup_organisation', 'GDG Lahore');
  await type('signup_email', 'ayesha@rabta.pk');
  await type('signup_password', 'password1');
  await tapVisible(tester, key('signup_submit'));
  expect(find.text('Welcome to Rabta'), findsOneWidget);

  // Add a partner.
  await tapVisible(tester, find.text('Add a partner'));
  await type('partner_name', 'Karachi Biryani Co.');
  await type('partner_phone', '03991234567');
  await tapVisible(tester, key('save_partner'));
  expect((await onlyDoc('partners'))['stage'], StageId.toContact.name);

  // Log a contact on 7 May: the cold lead strategy makes it due on 10 May.
  await tapVisible(tester, find.text('Pipeline'));
  await tapVisible(tester, find.text('Karachi Biryani Co.'));
  await tapVisible(tester, key('log_interaction'));
  await tapVisible(tester, key('interaction_date'));
  await tapVisible(tester, find.text('7').last);
  await tapVisible(tester, find.text('OK'));
  await type('interaction_note', 'Sent our deck');
  await tapVisible(tester, key('save_interaction'));
  expect((await onlyDoc('partners'))['stage'], StageId.contacted.name);
  await tester.pageBack();
  await tester.pumpAndSettle();

  // The follow-up appears and the agent drafts it.
  await tapVisible(tester, find.text('Follow-ups'));
  expect(find.text('1 partner needs a follow-up'), findsOneWidget);
  await tapVisible(tester, key('run_agent'));
  await tapVisible(tester, find.text('Tap to review'));
  await tapVisible(tester, key('ai_approve'));
  expect(h.launcher.opened.single.host, 'wa.me');
  expect(find.text('All caught up'), findsOneWidget);

  // Move to Negotiating through the board menu.
  await tapVisible(tester, find.text('Pipeline'));
  await tester.drag(key('pipeline_board'), const Offset(-250, 0));
  await tester.pumpAndSettle();
  final partnerId = (await onlyDoc('partners'))['id'] as String;
  await tapVisible(tester, key('stage_menu_$partnerId'));
  await tapVisible(tester, key('stage_negotiating'));
  expect((await onlyDoc('partners'))['stage'], StageId.negotiating.name);

  // Generate the MOU.
  await tapVisible(tester, find.text('More'));
  await tapVisible(tester, find.text('MOUs'));
  await tapVisible(tester, find.text('Create an MOU'));
  await tapVisible(tester, key('partner_picker'));
  await tapVisible(tester, key('pick_$partnerId'));
  await type('mou_deliverables', 'Lunch for 200 guests');
  await tapVisible(tester, key('draft_mou'));
  await tapVisible(tester, key('save_mou'));
  expect((await onlyDoc('mous'))['status'], MouStatus.draft.name);

  // Mark it signed.
  await tapVisible(tester, key('mark_signed'));
  await tapVisible(tester, find.text('Mark signed'));
  expect((await onlyDoc('mous'))['status'], MouStatus.signed.name);
  expect((await onlyDoc('partners'))['stage'], StageId.mouSigned.name);

  // The dashboard shows it.
  await tester.pageBack();
  await tester.pumpAndSettle();
  await tester.pageBack();
  await tester.pumpAndSettle();
  await tapVisible(tester, find.text('Dashboard'));
  expect(find.bySemanticsLabel('MOUs signed: 1'), findsOneWidget);
  expect(find.bySemanticsLabel('Total partners: 1'), findsOneWidget);
  expect(find.bySemanticsLabel('Follow-ups due: 0'), findsOneWidget);
}
