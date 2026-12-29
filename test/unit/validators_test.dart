import 'package:flutter_test/flutter_test.dart';
import 'package:rabta/core/utils/dates.dart';
import 'package:rabta/core/utils/validators.dart';

void main() {
  void check(
    String name,
    String? Function(String?) validator, {
    required List<String?> valid,
    required List<String?> invalid,
  }) {
    group(name, () {
      for (final v in valid) {
        test('accepts "$v"', () => expect(validator(v), isNull));
      }
      for (final v in invalid) {
        test('rejects "$v"', () => expect(validator(v), isNotNull));
      }
    });
  }

  check(
    'email',
    Validators.email,
    valid: ['a@b.pk', 'first.last+tag@uni.edu.pk', ' a@b.com '],
    invalid: [null, '', 'abc', 'a@b', 'a b@c.com', '@b.com'],
  );
  check(
    'phone',
    Validators.optionalPhone,
    valid: ['', null, '03001234567', '0300-1234567', '+923001234567'],
    invalid: [
      '0300123456',
      '030012345678',
      '923001234567',
      'abc',
      '+0123456789',
    ],
  );
  check(
    'url',
    Validators.optionalUrl,
    valid: ['', 'https://instagram.com/rabta', 'http://a.pk'],
    invalid: [
      'instagram.com/x',
      'javascript:alert(1)',
      'https://',
      'ftp://a.b',
    ],
  );
  check(
    'password',
    Validators.password,
    valid: ['12345678'],
    invalid: [null, '', '1234567'],
  );
  check(
    'amount',
    Validators.optionalAmount,
    valid: ['', '0', '50,000', '99.5'],
    invalid: ['-1', 'ten', 'Infinity', 'NaN'],
  );
  check(
    'name',
    Validators.name,
    valid: ['Karachi Biryani Co.'],
    invalid: [null, '  ', 'x' * 81],
  );

  test('whatsAppNumber normalises to digits with country code', () {
    expect(Validators.whatsAppNumber('0300-1234567'), '923001234567');
    expect(Validators.whatsAppNumber('+44 7911 123456'), '447911123456');
    expect(Validators.whatsAppNumber('123'), isNull);
    expect(Validators.whatsAppNumber(null), isNull);
  });

  test('relative dates count calendar days, not hours', () {
    final now = DateTime(2026, 5, 10, 23, 30);
    expect(Dates.relative(DateTime(2026, 5, 11, 0, 5), now), 'Tomorrow');
    expect(Dates.relative(DateTime(2026, 5, 10, 1), now), 'Today');
    expect(Dates.relative(DateTime(2026, 5, 7), now), '3 days ago');
    expect(Dates.relative(DateTime(2026, 5, 15), now), 'in 5 days');
  });
}
