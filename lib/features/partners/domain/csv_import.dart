import '../../../core/errors/app_exception.dart';
import '../../../core/errors/result.dart';
import '../../../core/services/clock.dart';
import '../../../core/utils/ids.dart';
import 'partner.dart';
import 'partner_repository.dart';
import 'partner_usecases.dart';

/// RFC 4180 style CSV reader: quoted fields, escaped quotes, CRLF, BOM.
List<List<String>> parseCsv(String input) {
  final text = input.startsWith('\uFEFF') ? input.substring(1) : input;
  final rows = <List<String>>[];
  var row = <String>[];
  final field = StringBuffer();
  var quoted = false;

  void endField() {
    row.add(field.toString().trim());
    field.clear();
  }

  void endRow() {
    endField();
    if (row.any((f) => f.isNotEmpty)) rows.add(row);
    row = [];
  }

  for (var i = 0; i < text.length; i++) {
    final c = text[i];
    if (quoted) {
      if (c != '"') {
        field.write(c);
      } else if (i + 1 < text.length && text[i + 1] == '"') {
        field.write('"');
        i++;
      } else {
        quoted = false;
      }
    } else if (c == '"') {
      quoted = true;
    } else if (c == ',') {
      endField();
    } else if (c == '\n') {
      endRow();
    } else if (c != '\r') {
      field.write(c);
    }
  }
  if (quoted) throw const ValidationException('The CSV has an open quote.');
  endRow();
  return rows;
}

typedef CsvPreview = ({List<Partner> partners, List<String> problems});

/// Reads partners from CSV. Only the `name` column is required.
class ParsePartnersCsv {
  const ParsePartnersCsv(this._clock);
  final Clock _clock;

  static const columns = [
    'name',
    'type',
    'contactPerson',
    'phone',
    'email',
    'city',
    'instagramUrl',
    'linkedinUrl',
    'tags',
    'notes',
  ];

  Result<CsvPreview> call(String text) {
    try {
      final rows = parseCsv(text);
      if (rows.isEmpty) throw const ValidationException('The CSV is empty.');
      final header = [for (final h in rows.first) _normalise(h)];
      if (!header.contains('name')) {
        throw const ValidationException('The CSV needs a "name" column.');
      }
      final partners = <Partner>[];
      final problems = <String>[];
      for (final (i, row) in rows.skip(1).indexed) {
        final partner = _toPartner(header, row);
        final error = validatePartner(partner);
        error == null
            ? partners.add(partner)
            : problems.add('Row ${i + 2}: $error');
      }
      return Success((partners: partners, problems: problems));
    } on AppException catch (e) {
      return Failure(e);
    }
  }

  static String _normalise(String s) =>
      s.toLowerCase().replaceAll(RegExp('[^a-z]'), '');

  Partner _toPartner(List<String> header, List<String> row) {
    String cell(String column) {
      final i = header.indexOf(_normalise(column));
      return i < 0 || i >= row.length ? '' : row[i];
    }

    final type = _normalise(cell('type'));
    return Partner(
      id: newId(),
      name: cell('name'),
      type: PartnerType.values.firstWhere(
        (t) => _normalise(t.label) == type || t.name.toLowerCase() == type,
        orElse: () => PartnerType.other,
      ),
      createdAt: _clock(),
      contactPerson: cell('contactPerson'),
      phone: _restoreZero(cell('phone')),
      email: cell('email'),
      city: cell('city'),
      instagramUrl: cell('instagramUrl'),
      linkedinUrl: cell('linkedinUrl'),
      tags: [
        for (final t in cell('tags').split(RegExp('[;|]')))
          if (t.trim().isNotEmpty) t.trim(),
      ],
      notes: cell('notes'),
    );
  }

  /// Spreadsheets drop the leading zero of "03001234567".
  static String _restoreZero(String phone) =>
      RegExp(r'^3\d{9}$').hasMatch(phone) ? '0$phone' : phone;
}

class ImportPartners {
  const ImportPartners(this._repo, this._plan);
  final PartnerRepository _repo;
  final CurrentPlan _plan;

  Future<Result<int>> call(List<Partner> partners) => Result.guard(() async {
    if (partners.isEmpty) {
      throw const ValidationException('There is nothing to import.');
    }
    (await _plan()).ensureCanAddPartners(await _repo.count(), partners.length);
    await _repo.saveAll(partners);
    return partners.length;
  });
}
