import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:rabta/core/errors/app_exception.dart';
import 'package:rabta/features/messaging/domain/messaging_usecases.dart';
import 'package:rabta/features/partners/domain/interaction.dart';
import 'package:rabta/features/partners/domain/partner_usecases.dart';
import 'package:rabta/features/pipeline/domain/stage_id.dart';

import '../helpers/fakes.dart';
import '../helpers/harness.dart';

void main() {
  late Harness h;
  late ReadReply read;
  setUp(() {
    h = Harness();
    read = ReadReply(h.ai, () => testNow);
  });

  Map<String, dynamic> insight({String? date, String stage = 'negotiating'}) =>
      {
        'suggestedStage': stage,
        'summary': 'Interested',
        'nextStep': 'Send quote',
        'nextStepDate': ?date,
      };

  test('pitch prompt has the facts but never phone or email', () async {
    final pitch = WritePitch(h.ai, () async => Harness.profileValue);
    final r = await pitch(
      partner: partner('a', name: 'Karachi Biryani Co.'),
      tone: Tone.friendly,
      language: MessageLanguage.urdu,
    );
    expect(r.isSuccess, isTrue);
    final prompt = h.client.prompts.single;
    expect(prompt, contains('Karachi Biryani Co.'));
    expect(prompt, contains('Friendly'));
    expect(prompt, contains('Urdu'));
    expect(prompt, isNot(contains('03001234567')));
    expect(prompt, isNot(contains('contact@example.pk')));
  });

  group('reply reader', () {
    test('parses stage and date', () async {
      h.client.json = insight(date: '2026-05-15');
      final v = (await read(partner: partner('a'), text: 'ok')).getOrThrow();
      expect(v.value.suggestedStage, StageId.negotiating);
      expect(v.value.nextStepDate, DateTime(2026, 5, 15));
    });
    test('ignores past and unreadable dates', () async {
      for (final d in ['2020-01-01', 'soon', '']) {
        h.client.json = insight(date: d);
        final v = (await read(
          partner: partner('a'),
          text: 'reply $d',
        )).getOrThrow();
        expect(v.value.nextStepDate, isNull);
      }
    });
    test('sends the screenshot to the model', () async {
      final image = (bytes: Uint8List.fromList([1]), mimeType: 'image/png');
      await read(partner: partner('a'), image: image);
      expect(h.client.lastImage, image);
    });
    test('needs some input', () async {
      final r = await read(partner: partner('a'));
      expect(r.errorOrNull, isA<ValidationException>());
      expect(h.client.prompts, isEmpty);
    });
  });

  group('apply reply', () {
    Future<void> apply(StageId stage, {DateTime? date}) async {
      final r = await ApplyReply(h.partners, h.tasks, () => testNow)(
        partnerId: 'a',
        channel: Channel.whatsapp,
        stage: stage,
        summary: 'Interested',
        nextStep: 'Send quote',
        nextStepDate: date,
      );
      r.getOrThrow();
    }

    test('updates stage, timeline, schedule and creates a task', () async {
      await h.partners.save(partner('a', stage: StageId.contacted));
      final date = DateTime(2026, 5, 15);
      await apply(StageId.negotiating, date: date);
      final p = (await h.partners.get('a'))!;
      expect(p.stage, StageId.negotiating);
      expect(p.lastReplyAt, testNow);
      expect(p.nextFollowUpAt, date);
      final logged = (await h.partners.history('a')).single;
      expect(logged.direction, Direction.inbound);
      final task = (await h.tasks.watchAll().first).single;
      expect(
        (task.title, task.dueDate, task.partnerId),
        ('Send quote', date, 'a'),
      );
    });

    test('a lost partner is not scheduled again', () async {
      await h.partners.save(partner('a', stage: StageId.replied));
      await apply(StageId.lost, date: DateTime(2026, 5, 15));
      expect((await h.partners.get('a'))!.nextFollowUpAt, isNull);
    });

    test('an illegal stage changes nothing', () async {
      await h.partners.save(partner('a'));
      await expectLater(
        apply(StageId.delivered),
        throwsA(isA<InvalidStageTransitionException>()),
      );
      expect(await h.partners.history('a'), isEmpty);
      expect(await h.tasks.watchAll().first, isEmpty);
    });
  });

  group('send approved message', () {
    late FakeLauncher launcher;
    late SendApprovedMessage send;
    setUp(() async {
      launcher = FakeLauncher();
      send = SendApprovedMessage(
        launcher,
        LogInteraction(h.partners, () => testNow),
        () => testNow,
      );
      await h.partners.save(partner('a'));
    });

    test('opens WhatsApp with the text and logs it', () async {
      final r = await send(
        partner: partner('a'),
        channel: Channel.whatsapp,
        message: 'Salam & hello?',
      );
      expect(r.isSuccess, isTrue);
      expect(
        launcher.opened.single.toString(),
        'https://wa.me/923001234567?text=Salam%20%26%20hello%3F',
      );
      expect((await h.partners.history('a')).single.note, 'Salam & hello?');
      expect((await h.partners.get('a'))!.stage, StageId.contacted);
    });

    test('email keeps spaces and cannot inject headers', () async {
      await send(
        partner: partner('a'),
        channel: Channel.email,
        subject: 'Hi there',
        message: 'a b&cc=x@y.z',
      );
      expect(
        launcher.opened.single.toString(),
        'mailto:contact@example.pk?subject=Hi%20there&body=a%20b%26cc%3Dx%40y.z',
      );
    });

    test('nothing is logged when the app cannot open', () async {
      launcher.error = const UnknownException();
      final r = await send(
        partner: partner('a'),
        channel: Channel.whatsapp,
        message: 'x',
      );
      expect(r.isSuccess, isFalse);
      expect(await h.partners.history('a'), isEmpty);
    });

    test('a missing number gives a clear message', () async {
      final r = await send(
        partner: partner('a', phone: ''),
        channel: Channel.whatsapp,
        message: 'x',
      );
      expect(r.errorOrNull!.message, contains('phone number'));
    });
  });
}
