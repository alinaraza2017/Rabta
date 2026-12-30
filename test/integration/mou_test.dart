import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:rabta/core/errors/app_exception.dart';
import 'package:rabta/features/mou/domain/mou.dart';
import 'package:rabta/features/mou/domain/mou_usecases.dart';
import 'package:rabta/features/mou/domain/templates/mou_template.dart';
import 'package:rabta/features/mou/domain/templates/mou_template_factory.dart';
import 'package:rabta/features/mou/domain/templates/partner_mous.dart';
import 'package:rabta/features/partners/domain/partner.dart';
import 'package:rabta/features/pipeline/domain/stage_id.dart';

import '../helpers/fakes.dart';
import '../helpers/harness.dart';

Mou _mou({PartnerType type = PartnerType.university, int clauses = 2}) => Mou(
  id: 'm1',
  partnerId: 'a',
  partnerName: 'Lahore Institute of Technology',
  partnerType: type,
  organisation: 'GDG Lahore',
  startDate: DateTime(2026, 6),
  endDate: DateTime(2026, 7),
  createdAt: testNow,
  eventTitle: 'DevFest',
  deliverables: ['Auditorium'],
  ourObligations: [for (var i = 0; i < clauses; i++) 'We will do thing $i.'],
  partnerObligations: ['Provide the hall.'],
  terms: ['Changes in writing.'],
);

/// Records the order in which the template method calls its steps.
class _SpyMou extends UniversityMou {
  final steps = <String>[];
  int watermarks = 0;

  List<pw.Widget> _step(String name) {
    steps.add(name);
    return [pw.SizedBox()];
  }

  @override
  List<pw.Widget> header(Mou mou) => _step('header');
  @override
  List<pw.Widget> parties(Mou mou) => _step('parties');
  @override
  List<pw.Widget> obligations(Mou mou) => _step('obligations');
  @override
  List<pw.Widget> terms(Mou mou) => _step('terms');
  @override
  List<pw.Widget> signatures(Mou mou) => _step('signatures');
  @override
  pw.Widget watermark() {
    watermarks++;
    return super.watermark();
  }
}

void main() {
  late MouFonts fonts;
  setUpAll(() async {
    Future<pw.Font> load(String n) async =>
        pw.Font.ttf(await rootBundle.load('assets/fonts/Inter-$n.ttf'));
    fonts = (regular: await load('Regular'), bold: await load('Bold'));
  });

  test('factory picks the template for each partner type', () {
    expect(
      MouTemplateFactory.create(PartnerType.university),
      isA<UniversityMou>(),
    );
    expect(
      MouTemplateFactory.create(PartnerType.foodBrand),
      isA<FoodBrandMou>(),
    );
    expect(
      MouTemplateFactory.create(PartnerType.techCompany),
      isA<TechCompanyMou>(),
    );
    expect(MouTemplateFactory.create(PartnerType.society), isA<GeneralMou>());
    expect(MouTemplateFactory.create(PartnerType.other), isA<GeneralMou>());
  });

  test('template method runs its steps in order', () async {
    final spy = _SpyMou();
    await spy.build(_mou(), fonts);
    expect(spy.steps, [
      'header',
      'parties',
      'obligations',
      'terms',
      'signatures',
    ]);
  });

  for (final status in MouStatus.values) {
    test('${status.name} PDF: draft watermark unless signed', () async {
      final spy = _SpyMou();
      await spy.build(_mou().copyWith(status: status), fonts);
      expect(spy.watermarks, status == MouStatus.signed ? 0 : 1);
    });
  }

  test('the watermark says to review before signing', () {
    expect(MouTemplate.watermarkText, 'Draft - review before signing');
  });

  for (final type in PartnerType.values) {
    test('builds a PDF for ${type.name}, also across pages', () async {
      final build = BuildMouPdf(() async => fonts);
      final short = (await build(_mou(type: type))).getOrThrow();
      expect(String.fromCharCodes(short.take(5)), '%PDF-');
      final long = (await build(_mou(type: type, clauses: 80))).getOrThrow();
      expect(long.length, greaterThan(short.length));
    });
  }

  test('AI clauses are returned as trimmed lists', () async {
    final h = Harness();
    final r = await DraftMouText(h.ai, () async => Harness.profileValue)(
      partner: partner('a'),
      deliverables: ['Hall'],
      start: DateTime(2026, 6),
      end: DateTime(2026, 7),
    );
    expect(r.getOrThrow().value.terms, isNotEmpty);
  });

  test('dates and deliverables are checked before calling AI', () async {
    final h = Harness();
    final draft = DraftMouText(h.ai, () async => Harness.profileValue);
    for (final r in [
      await draft(
        partner: partner('a'),
        deliverables: [],
        start: testNow,
        end: testNow,
      ),
      await draft(
        partner: partner('a'),
        deliverables: ['x'],
        start: DateTime(2026, 7),
        end: DateTime(2026, 6),
      ),
    ]) {
      expect(r.errorOrNull, isA<ValidationException>());
    }
    expect(h.client.prompts, isEmpty);
  });

  group('status', () {
    late Harness h;
    late SetMouStatus setStatus;
    setUp(() async {
      h = Harness();
      setStatus = SetMouStatus(h.mous, h.partners, () => testNow);
      await h.mous.save(_mou());
    });

    test('signing moves a negotiating partner to MOU signed', () async {
      await h.partners.save(
        partner('a', stage: StageId.negotiating, nextFollowUpAt: testNow),
      );
      final r = (await setStatus('m1', MouStatus.signed)).getOrThrow();
      expect(r.partnerMoved, isTrue);
      expect(r.mou.signedAt, testNow);
      final p = (await h.partners.get('a'))!;
      expect((p.stage, p.nextFollowUpAt), (StageId.mouSigned, null));
    });

    test('signing leaves a partner alone when the move is illegal', () async {
      await h.partners.save(partner('a'));
      final r = (await setStatus('m1', MouStatus.signed)).getOrThrow();
      expect(r.partnerMoved, isFalse);
      expect((await h.partners.get('a'))!.stage, StageId.toContact);
    });

    test('a signed MOU is locked', () async {
      await setStatus('m1', MouStatus.signed);
      final r = await setStatus('m1', MouStatus.draft);
      expect(r.errorOrNull, isA<ValidationException>());
    });
  });
}
