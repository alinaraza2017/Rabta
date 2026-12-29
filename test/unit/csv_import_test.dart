import 'package:flutter_test/flutter_test.dart';
import 'package:rabta/core/errors/app_exception.dart';
import 'package:rabta/features/partners/domain/csv_import.dart';
import 'package:rabta/features/partners/domain/partner.dart';

import '../helpers/fakes.dart';

void main() {
  test('handles quotes, commas, newlines, CRLF and BOM', () {
    expect(
      parseCsv('\uFEFFname,notes\r\n"A, B","say ""hi""\nthere"\r\n\r\nC,\n'),
      [
        ['name', 'notes'],
        ['A, B', 'say "hi"\nthere'],
        ['C', ''],
      ],
    );
  });

  test('maps columns in any order and reports bad rows', () {
    final parse = ParsePartnersCsv(() => testNow);
    final r = parse(
      'Phone,Name,Type,Contact Person,Tags\n'
      '3001234567,Karachi Biryani Co.,Food Brand,Ali,food;vip\n'
      '12,Broken Phone,university,,\n'
      ',,,Nameless,\n',
    ).getOrThrow();
    final p = r.partners.single;
    expect(p.type, PartnerType.foodBrand);
    expect(p.phone, '03001234567');
    expect(p.contactPerson, 'Ali');
    expect(p.tags, ['food', 'vip']);
    expect(r.problems, hasLength(2));
    expect(r.problems.first, startsWith('Row 3'));
  });

  test('rejects files without a name column', () {
    final r = ParsePartnersCsv(() => testNow)('foo,bar\n1,2');
    expect(r.errorOrNull, isA<ValidationException>());
  });

  test('rejects an unterminated quote', () {
    final r = ParsePartnersCsv(() => testNow)('name\n"oops');
    expect(r.errorOrNull, isA<ValidationException>());
  });
}
