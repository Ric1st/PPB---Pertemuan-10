import 'package:flutter_test/flutter_test.dart';
import 'package:latihan_supabase/models/task.dart';

void main() {
  group('Task Model Tests', () {
    // Ambil dari Model/task
    test('Cek JSON serialization & deserialization', () {
      // Ini yang fromJson
      final json = {
        'id': 10,
        'title': 'Pemrograman Perangkat Bergerak',
        'description': 'Ngoding Flutter',
        'completed': false,
        'user_id': 'ric1',
        'created_at': '2025-12-09 10:00:00.0000+00',
        'is_synced': true,
      };

      final task = Task.fromJson(json);
      expect(task.serverId, 10);
      expect(task.title, 'Pemrograman Perangkat Bergerak');
      expect(task.description, 'Ngoding Flutter');
      expect(task.completed, false);
      expect(task.userId, 'ric1');
      expect(task.createdAt, DateTime.parse('2025-12-09 10:00:00.000Z'));
      expect(task.isSynced, true);

      // ini toJson
      final tasks2 = task.toJson();
      expect(tasks2['title'], 'Pemrograman Perangkat Bergerak');
      expect(tasks2['description'], 'Ngoding Flutter');
      expect(tasks2['completed'], false);
      expect(tasks2['user_id'], 'ric1');
      expect(tasks2['created_at'], '2025-12-09T10:00:00.000Z');
      expect(tasks2['id'], 10);
    });

    test('Null/missing field handling dari API responses', () {
      final json = {
        'id': null,
        'completed': false,
        'is_synced': true,
      };

      final task = Task.fromJson(json);
      expect(task.serverId, null);
      expect(task.title, '');
      expect(task.description, '');
      expect(task.completed, false);
      expect(task.userId, '');
      expect(task.createdAt, null);
      expect(task.isSynced, true);
    });

    test('Data conversion antara server dan SQLite models', () {
      final task = Task(
        localId: 1,
        serverId: 1,
        title: 'Pemrograman Perangkat Bergerak',
        description: 'Ngoding Flutter',
        completed: false,
        userId: '1',
        createdAt: DateTime.parse('2025-12-09 12:00:00.0000+00'),
        isSynced: true,
      );

      final map = task.toMap();
      final restored = Task.fromMap(map);

      expect(restored.localId, 1);
      expect(restored.serverId, 1);
      expect(restored.title, 'Pemrograman Perangkat Bergerak');
      expect(restored.description, 'Ngoding Flutter');
      expect(restored.completed, false);
      expect(restored.userId, '1');
      expect(restored.createdAt, DateTime.parse('2025-12-09 12:00:00.0000+00'));
      expect(restored.isSynced, true);
    });

    test('Edge cases (empty strings, invalid dates)', () {
      final emptyInvalid = Task.fromJson({
        'created_at': 'Invalid_Dates',
      });

      expect(emptyInvalid.serverId, null);
      expect(emptyInvalid.title, '');
      expect(emptyInvalid.description, '');
      expect(emptyInvalid.completed, false);
      expect(emptyInvalid.userId, '');
      expect(emptyInvalid.createdAt, null);
      expect(emptyInvalid.isSynced, true);
    });
  });
}
