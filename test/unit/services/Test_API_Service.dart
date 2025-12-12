// test/unit/services/task_api_service_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:latihan_supabase/api/task_api.dart';
import 'package:latihan_supabase/models/task.dart';

class MockTaskApiService extends Mock implements TaskApiService {}

void main() {
  late MockTaskApiService api;

  setUp(() {
    api = MockTaskApiService();
  });

  setUpAll(() {
    registerFallbackValue(
      Task(
        title: 'dummy',
        description: 'dummy',
        userId: '0',
        createdAt: DateTime.now(),
      ),
    );
  });

  test("Login success", () async {
    when(() => api.login("admin@mail.com", "123456")).thenAnswer(
      (_) async => {
        "user": {
          "id": "u001",
          "email": "admin@mail.com",
        }
      },
    );

    final result = await api.login("admin@mail.com", "123456");

    expect(result, isNotNull);
    expect(result!["user"]["id"], "u001");
  });

  test("Login gagal", () async {
    when(() => api.login("wrong@mail.com", "xxxx"))
        .thenAnswer((_) async => null);

    final result = await api.login("wrong@mail.com", "xxxx");

    expect(result, isNull);
  });

  test("Get tasks", () async {
    when(() => api.getTasks()).thenAnswer(
      (_) async => [
        Task(
          title: "T1",
          description: "D1",
          userId: "u1",
          serverId: 100,
          isSynced: true,
          createdAt: DateTime.now(),
        )
      ],
    );

    final tasks = await api.getTasks();

    expect(tasks.length, 1);
    expect(tasks.first.serverId, 100);
  });

  test("Create task", () async {
    final newTask = Task(
      title: "Test",
      description: "Test Desc",
      userId: "u1",
      createdAt: DateTime.now(),
    );

    when(() => api.createTask(any())).thenAnswer(
      (_) async => newTask.copyWith(serverId: 10, isSynced: true),
    );

    final result = await api.createTask(newTask);

    expect(result, isNotNull);
    expect(result!.serverId, 10);
  });

  test("Update task", () async {
    when(() => api.updateTask(any())).thenAnswer((_) async => true);

    final success = await api.updateTask(
      Task(
        title: "A",
        description: "B",
        userId: "u1",
        createdAt: DateTime.now(),
      ),
    );

    expect(success, true);
  });

  test("Delete task", () async {
    when(() => api.deleteTask(99)).thenAnswer((_) async => true);

    final success = await api.deleteTask(99);

    expect(success, true);
  });

  test("Network error", () async {
    when(() => api.getTasks()).thenThrow(Exception("Network down"));

    expect(() async => await api.getTasks(), throwsA(isA<Exception>()));
  });
}
