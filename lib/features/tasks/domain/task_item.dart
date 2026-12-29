import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/utils/dates.dart';
import '../../../core/utils/json_converters.dart';

part 'task_item.freezed.dart';
part 'task_item.g.dart';

@freezed
abstract class TaskItem with _$TaskItem {
  @EpochConverter()
  const factory TaskItem({
    required String id,
    required String title,
    required DateTime createdAt,
    DateTime? dueDate,
    String? partnerId,
    String? eventId,
    @Default(false) bool done,
  }) = _TaskItem;

  const TaskItem._();

  factory TaskItem.fromJson(Map<String, dynamic> json) =>
      _$TaskItemFromJson(json);

  bool isOverdue(DateTime now) =>
      !done && dueDate != null && Dates.daysBetween(dueDate!, now) > 0;

  /// Open tasks first, then by due date; undated last.
  static int compare(TaskItem a, TaskItem b) {
    if (a.done != b.done) return a.done ? 1 : -1;
    final far = DateTime(9999);
    return (a.dueDate ?? far).compareTo(b.dueDate ?? far);
  }
}
