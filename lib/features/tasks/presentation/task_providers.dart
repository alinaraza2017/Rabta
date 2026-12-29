import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/firebase_providers.dart';
import '../../auth/presentation/auth_providers.dart';
import '../data/firestore_task_repository.dart';
import '../domain/task_item.dart';
import '../domain/task_repository.dart';
import '../domain/task_usecases.dart';

final taskRepositoryProvider = Provider<TaskRepository>(
  (ref) => FirestoreTaskRepository(
    ref.watch(firestoreProvider),
    ref.watch(uidProvider),
  ),
);

/// Observer pattern: open tasks first.
final tasksProvider = StreamProvider<List<TaskItem>>(
  (ref) => ref.watch(taskRepositoryProvider).watchAll(),
);

final saveTaskProvider = Provider(
  (ref) => SaveTask(ref.watch(taskRepositoryProvider)),
);
final deleteTaskProvider = Provider(
  (ref) => DeleteTask(ref.watch(taskRepositoryProvider)),
);
