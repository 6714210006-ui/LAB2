// bin/task_manager.dart
import 'dart:io';
import 'package:task_manager/storage.dart';
import 'package:task_manager/task.dart';
import 'package:task_manager/task_manager.dart';

Future<void> main(List<String> arguments) async {
  print("=== Task Manager CLI === 👋");

  final manager = TaskManager();
  final storage = TaskStorage('tasks.json');

  // Load tasks
  final loadedTasks = await storage.loadTasks();
  for (var t in loadedTasks) manager.addTask(t);

  while (true) {
    print("\n--- Menu --- 📝");
    print("1. เพิ่ม Task 🆕");
    print("2. แก้ไข Task ✏️");
    print("3. ค้นหา Task ตาม title 🔍");
    print("4. ลบ Task 🗑️");
    print("5. แสดงทั้งหมด 📋");
    print("6. บันทึกเป็น JSON 💾");
    print("0. ออกจากโปรแกรม ❌");
    stdout.write("เลือกเมนู: ");

    final choice = stdin.readLineSync()?.trim() ?? '';

    switch (choice) {
      case '1':
        await addTaskCLI(manager);
        break;
      case '2':
        await editTaskCLI(manager);
        break;
      case '3':
        await searchTaskCLI(manager);
        break;
      case '4':
        await deleteTaskCLI(manager);
        break;
      case '5':
        showAllTasks(manager);
        break;
      case '6':
        await storage.saveTasks(manager.allTasks);
        break;
      case '0':
        print("บันทึกก่อนออก... 💾");
        await storage.saveTasks(manager.allTasks);
        exit(0);
      default:
        print("❌ กรุณาเลือกเมนู 0-6 เท่านั้น");
    }
  }
}


// ------------------- CLI Functions -------------------

Future<void> addTaskCLI(TaskManager manager) async {
  stdout.write("ID: ");
  final id = stdin.readLineSync()!;
  stdout.write("Title: ");
  final title = stdin.readLineSync()!;
  stdout.write("Description: ");
  final desc = stdin.readLineSync()!;
  stdout.write("Due date (YYYY-MM-DD, ว่าง=ไม่มี): ");
  final due = stdin.readLineSync()!;

  DateTime? dueDate;
  if (due.trim().isNotEmpty) dueDate = DateTime.parse(due);

  final added = manager.addTask(Task(
    id: id,
    title: title,
    description: desc,
    dueDate: dueDate,
  ));

  print(added ? "เพิ่มงานสำเร็จ!" : "ID ซ้ำ เพิ่มงานไม่ได้");
}

Future<void> editTaskCLI(TaskManager manager) async {
  stdout.write("ใส่ ID ของงานที่ต้องการแก้: ");
  final id = stdin.readLineSync()!;

  stdout.write("Title ใหม่ (ว่าง=ไม่เปลี่ยน): ");
  final title = stdin.readLineSync();
  stdout.write("Description ใหม่ (ว่าง=ไม่เปลี่ยน): ");
  final desc = stdin.readLineSync();
  stdout.write("Due date ใหม่ YYYY-MM-DD (ว่าง=ไม่เปลี่ยน): ");
  final due = stdin.readLineSync();

  DateTime? dueDate;
  if (due != null && due.trim().isNotEmpty) {
    dueDate = DateTime.parse(due.trim());
  }

  final ok = manager.updateTask(
    id,
    title: title!.isEmpty ? null : title,
    description: desc!.isEmpty ? null : desc,
    dueDate: dueDate,
  );

  print(ok ? "แก้ไขสำเร็จ!" : "ไม่พบ Task");
}

Future<void> searchTaskCLI(TaskManager manager) async {
  stdout.write("ค้นหา title: ");
  final keyword = stdin.readLineSync()!;
  final results = manager.findByTitle(keyword);

  print("\n--- ผลลัพธ์ (${results.length}) ---");
  results.forEach(print);
}

Future<void> deleteTaskCLI(TaskManager manager) async {
  stdout.write("ใส่ ID ที่ต้องการลบ: ");
  final id = stdin.readLineSync()!;
  final ok = manager.removeTask(id);
  print(ok ? "ลบแล้ว" : "ไม่พบ Task");
}

void showAllTasks(TaskManager manager) {
  print("\n--- Task ทั้งหมด ---");
  if (manager.allTasks.isEmpty) {
    print("ไม่มีงาน");
    return;
  }
  for (var t in manager.allTasks) {
    print(t);
  }
}
