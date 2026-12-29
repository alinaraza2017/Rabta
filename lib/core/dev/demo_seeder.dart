import 'package:cloud_firestore/cloud_firestore.dart';

import '../constants/collections.dart';
import '../services/clock.dart';
import '../services/firestore_collection.dart';
import 'demo_data.dart';

/// Writes [DemoData] into the current account. It ignores the plan limit on
/// purpose, so a Free account can show a full demo.
class DemoSeeder {
  const DemoSeeder(this._db, this._uid, this._clock);
  final FirebaseFirestore _db;
  final String _uid;
  final Clock _clock;

  FirestoreCollection<Json> _collection(String name) => FirestoreCollection(
    firestore: _db,
    uid: _uid,
    name: name,
    fromJson: (j) => j,
    toJson: (j) => j,
    idOf: (j) => j['id'] as String,
  );

  Future<void> seed() => _write(DemoData(_clock()));

  Future<void> seedLarge() => _write(
    DemoData(
      _clock(),
      partnerCount: 2000,
      interactionCount: 600,
      eventCount: 0,
      mouCount: 0,
      taskCount: 0,
    ),
  );

  Future<void> _write(DemoData d) async {
    for (final (name, docs) in [
      (Collections.partners, [for (final p in d.partners) p.toJson()]),
      (Collections.interactions, [for (final i in d.interactions) i.toJson()]),
      (Collections.events, [for (final e in d.events) e.toJson()]),
      (Collections.mous, [for (final m in d.mous) m.toJson()]),
      (Collections.tasks, [for (final t in d.tasks) t.toJson()]),
    ]) {
      await _collection(name).saveAll(docs);
    }
  }

  Future<void> clear() async {
    for (final name in Collections.all) {
      await _collection(name)
          .deleteWhere(idWhere: (id) => id.startsWith(demoPrefix));
    }
  }
}
