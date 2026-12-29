import '../../../core/errors/app_exception.dart';
import '../../../core/errors/result.dart';
import '../../../core/utils/validators.dart';
import 'task_item.dart';
import 'task_repository.dart';

class SaveTask {
  const SaveTask(this._repo);
  final TaskRepository _repo;

  Future<Result<void>> call(TaskItem task) => Result.guard(() {
    final error = Validators.name(task.title, field: 'Title', max: 200);
    if (error != null) throw ValidationException(error);
    return _repo.save(task);
  });
}

class DeleteTask {
  const DeleteTask(this._repo);
  final TaskRepository _repo;

  Future<Result<void>> call(String id) => Result.guard(() => _repo.delete(id));
}
