import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/constants/collections.dart';
import '../../../core/services/firestore_collection.dart';
import '../domain/task_item.dart';
import '../domain/task_repository.dart';

/// Repository pattern: Firestore implementation of [TaskRepository].
class FirestoreTaskRepository implements TaskRepository {
  FirestoreTaskRepository(FirebaseFirestore db, String uid)
    : _tasks = FirestoreCollection(
        firestore: db,
        uid: uid,
        name: Collections.tasks,
        fromJson: TaskItem.fromJson,
        toJson: (t) => t.toJson(),
        idOf: (t) => t.id,
      );

  final FirestoreCollection<TaskItem> _tasks;

  @override
  Stream<List<TaskItem>> watchAll() =>
      _tasks.watch().map((t) => t..sort(TaskItem.compare));

  @override
  Future<void> save(TaskItem task) => _tasks.save(task);

  @override
  Future<void> saveAll(List<TaskItem> tasks) => _tasks.saveAll(tasks);

  @override
  Future<void> delete(String id) => _tasks.delete(id);

  @override
  Future<void> deleteForPartner(String partnerId) => _tasks.deleteWhere(
    build: (q) => q.where('partnerId', isEqualTo: partnerId),
  );
}
