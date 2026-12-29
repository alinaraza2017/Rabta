// Writes the demo data set to files, for inspection or for the CSV import.
//
//   dart run tool/seed/seed.dart [partnerCount]
//
// To fill an account instead, use Settings > Developer in a debug build.
import 'dart:convert';
import 'dart:io';

import 'package:rabta/core/dev/demo_data.dart';

void main(List<String> args) {
  final count = args.isEmpty ? 150 : int.parse(args.first);
  final data = DemoData(DateTime.now(), partnerCount: count);
  final out = Directory('build/seed')..createSync(recursive: true);

  File('${out.path}/demo.json').writeAsStringSync(
    const JsonEncoder.withIndent('  ').convert({
      'partners': [for (final p in data.partners) p.toJson()],
      'interactions': [for (final i in data.interactions) i.toJson()],
      'events': [for (final e in data.events) e.toJson()],
      'mous': [for (final m in data.mous) m.toJson()],
      'tasks': [for (final t in data.tasks) t.toJson()],
    }),
  );

  String cell(String s) => '"${s.replaceAll('"', '""')}"';
  File('${out.path}/partners.csv').writeAsStringSync(
    [
      'name,type,contactPerson,phone,email,city,tags,notes',
      for (final p in data.partners)
        [
          p.name,
          p.type.label,
          p.contactPerson,
          p.phone,
          p.email,
          p.city,
          p.tags.join(';'),
          p.notes,
        ].map(cell).join(','),
    ].join('\n'),
  );

  stdout.writeln(
    'Wrote ${data.partners.length} partners, '
    '${data.interactions.length} interactions, ${data.events.length} events, '
    '${data.mous.length} MOUs and ${data.tasks.length} tasks to ${out.path}',
  );
}
