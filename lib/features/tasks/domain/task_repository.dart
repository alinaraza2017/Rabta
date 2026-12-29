import 'task_item.dart';

/// Repository pattern: tasks.
abstract interface class TaskRepository {
  Stream<List<TaskItem>> watchAll();
  Future<void> save(TaskItem task);
  Future<void> saveAll(List<TaskItem> tasks);
  Future<void> delete(String id);
  Future<void> deleteForPartner(String partnerId);
}
