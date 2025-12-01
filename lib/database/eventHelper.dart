import 'package:sqflite/sqflite.dart';
import '../models/event.dart';
import 'databaseHelper.dart';

class EventHelper {
  EventHelper._internal();
  static final EventHelper instance = EventHelper._internal();

  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<Event> createEvent(Event event) async {
    final db = await _dbHelper.database;
    await db.insert('events', event.toMap());

    await _dbHelper.addToSyncQueue(
      tableName: 'events',
      recordId: event.eventId,
      operation: 'insert',
    );

    return event;
  }

  Future<Event?> getEventById(String eventId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'events',
      where: 'event_id = ? AND is_deleted = ?',
      whereArgs: [eventId, 0],
    );

    if (maps.isNotEmpty) {
      return Event.fromMap(maps.first);
    }
    return null;
  }

  Future<List<Event>> getAllEventsByUser(String userId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'events',
      where: 'user_id = ? AND is_deleted = ?',
      whereArgs: [userId, 0],
      orderBy: 'date DESC',
    );

    return List.generate(maps.length, (i) {
      return Event.fromMap(maps[i]);
    });
  }

  Future<List<Event>> getEventsByMember(String memberId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'events',
      where: 'member_id = ? AND is_deleted = ?',
      whereArgs: [memberId, 0],
      orderBy: 'date DESC',
    );

    return List.generate(maps.length, (i) {
      return Event.fromMap(maps[i]);
    });
  }

  Future<List<Event>> getEventsByType(String userId, String type) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'events',
      where: 'user_id = ? AND type = ? AND is_deleted = ?',
      whereArgs: [userId, type, 0],
      orderBy: 'date DESC',
    );

    return List.generate(maps.length, (i) {
      return Event.fromMap(maps[i]);
    });
  }

  Future<List<Event>> getEventsByDateRange(
    String userId,
    String startDate,
    String endDate,
  ) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'events',
      where: 'user_id = ? AND date BETWEEN ? AND ? AND is_deleted = ?',
      whereArgs: [userId, startDate, endDate, 0],
      orderBy: 'date ASC',
    );

    return List.generate(maps.length, (i) {
      return Event.fromMap(maps[i]);
    });
  }

  Future<List<Event>> getUpcomingEvents(String userId, {int days = 30}) async {
    final db = await _dbHelper.database;
    final today = DateTime.now();
    final futureDate = today.add(Duration(days: days));

    final todayStr = today.toIso8601String().split('T')[0];
    final futureStr = futureDate.toIso8601String().split('T')[0];

    final maps = await db.query(
      'events',
      where: 'user_id = ? AND date BETWEEN ? AND ? AND is_deleted = ?',
      whereArgs: [userId, todayStr, futureStr, 0],
      orderBy: 'date ASC',
    );

    return List.generate(maps.length, (i) {
      return Event.fromMap(maps[i]);
    });
  }

  Future<List<Event>> getEventsByMonth(
    String userId,
    int year,
    int month,
  ) async {
    final db = await _dbHelper.database;
    final startDate = '$year-${month.toString().padLeft(2, '0')}-01';
    final endDate = '$year-${month.toString().padLeft(2, '0')}-31';

    final maps = await db.query(
      'events',
      where: 'user_id = ? AND date BETWEEN ? AND ? AND is_deleted = ?',
      whereArgs: [userId, startDate, endDate, 0],
      orderBy: 'date ASC',
    );

    return List.generate(maps.length, (i) {
      return Event.fromMap(maps[i]);
    });
  }

  Future<List<Event>> searchEventsByTitle(String userId, String title) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'events',
      where: 'user_id = ? AND title LIKE ? AND is_deleted = ?',
      whereArgs: [userId, '%$title%', 0],
      orderBy: 'date DESC',
    );

    return List.generate(maps.length, (i) {
      return Event.fromMap(maps[i]);
    });
  }

  Future<int> updateEvent(Event event) async {
    final db = await _dbHelper.database;

    final updatedEvent = event.copyWith(
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    );

    final result = await db.update(
      'events',
      updatedEvent.toMap(),
      where: 'event_id = ?',
      whereArgs: [event.eventId],
    );

    await _dbHelper.addToSyncQueue(
      tableName: 'events',
      recordId: event.eventId,
      operation: 'update',
    );

    return result;
  }

  Future<int> deleteEvent(String eventId) async {
    final db = await _dbHelper.database;

    final result = await db.update(
      'events',
      {'is_deleted': 1, 'updated_at': DateTime.now().millisecondsSinceEpoch},
      where: 'event_id = ?',
      whereArgs: [eventId],
    );

    await _dbHelper.addToSyncQueue(
      tableName: 'events',
      recordId: eventId,
      operation: 'delete',
    );

    return result;
  }

  Future<int> getTotalEvents(String userId) async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM events WHERE user_id = ? AND is_deleted = ?',
      [userId, 0],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<Map<String, int>> getEventCountByType(String userId) async {
    final db = await _dbHelper.database;
    final result = await db.rawQuery(
      'SELECT type, COUNT(*) as count FROM events WHERE user_id = ? AND is_deleted = ? GROUP BY type',
      [userId, 0],
    );

    Map<String, int> counts = {};
    for (var row in result) {
      counts[row['type'] as String] = row['count'] as int;
    }
    return counts;
  }
}
