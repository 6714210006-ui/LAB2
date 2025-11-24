// lib/task_manager.dart
import 'task.dart';

class TaskManager {
  final List<Task> _tasks = [];
  final Map<String, Task> _taskMap = {};
  final Set<String> _taskIds = {};

  List<Task> get allTasks => List.unmodifiable(_tasks);

  // -----------------------------
  // 1. เพิ่ม Task
  // -----------------------------
  bool addTask(Task task) {
    if (_taskIds.contains(task.id)) return false;

    _tasks.add(task);
    _taskMap[task.id] = task;
    _taskIds.add(task.id);
    return true;
  }

  // -----------------------------
  // 2. แก้ไข Task
  // -----------------------------
  bool updateTask(String id,
      {String? title, String? description, DateTime? dueDate, bool? isCompleted}) {
    final task = _taskMap[id];
    if (task == null) return false;

    if (title != null) task.title = title;
    if (description != null) task.description = description;
    if (dueDate != null) task.dueDate = dueDate;
    if (isCompleted != null) task.isCompleted = isCompleted;

    return true;
  }

  // -----------------------------
  // 3. ค้นหา Task ตาม title
  // -----------------------------
  List<Task> findByTitle(String keyword) {
    return _tasks
        .where((t) => t.title.toLowerCase().contains(keyword.toLowerCase()))
        .toList();
  }

  // -----------------------------
  // 4. ลบ Task
  // -----------------------------
  bool removeTask(String id) {
    final task = _taskMap[id];
    if (task == null) return false;

    _tasks.remove(task);
    _taskMap.remove(id);
    _taskIds.remove(id);
    return true;
  }
}
