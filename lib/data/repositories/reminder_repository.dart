import '../../domain/models/reminder.dart';
import '../services/database_service.dart';

class ReminderRepository {
  final DatabaseService _databaseService = DatabaseService.instance;

  Future<int> create(Reminder reminder) async {
    final db = await _databaseService.database;
    return await db.insert('reminders', reminder.toMap());
  }

  Future<Reminder?> getById(int id) async {
    final db = await _databaseService.database;
    final maps = await db.query(
      'reminders',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return Reminder.fromMap(maps.first);
  }

  Future<List<Reminder>> getAll() async {
    final db = await _databaseService.database;
    final maps = await db.query(
      'reminders',
      where: 'is_completed = ?',
      whereArgs: [0],
      orderBy: 'date_time ASC',
    );
    return maps.map((map) => Reminder.fromMap(map)).toList();
  }

  Future<List<Reminder>> getByDate(DateTime date) async {
    final db = await _databaseService.database;
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);

    final maps = await db.query(
      'reminders',
      where: 'date_time >= ? AND date_time <= ? AND is_completed = ?',
      whereArgs: [
        startOfDay.millisecondsSinceEpoch,
        endOfDay.millisecondsSinceEpoch,
        0,
      ],
      orderBy: 'date_time ASC',
    );
    return maps.map((map) => Reminder.fromMap(map)).toList();
  }

  Future<List<Reminder>> getByDateRange(DateTime start, DateTime end) async {
    final db = await _databaseService.database;
    final maps = await db.query(
      'reminders',
      where: 'date_time >= ? AND date_time <= ? AND is_completed = ?',
      whereArgs: [
        start.millisecondsSinceEpoch,
        end.millisecondsSinceEpoch,
        0,
      ],
      orderBy: 'date_time ASC',
    );
    return maps.map((map) => Reminder.fromMap(map)).toList();
  }

  Future<int> update(Reminder reminder) async {
    final db = await _databaseService.database;
    return await db.update(
      'reminders',
      reminder.toMap(),
      where: 'id = ?',
      whereArgs: [reminder.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await _databaseService.database;
    return await db.delete(
      'reminders',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> markAsCompleted(int id) async {
    final db = await _databaseService.database;
    return await db.update(
      'reminders',
      {
        'is_completed': 1,
        'completed_at': DateTime.now().millisecondsSinceEpoch,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Reminder>> getCompleted() async {
    final db = await _databaseService.database;
    final maps = await db.query(
      'reminders',
      where: 'is_completed = ?',
      whereArgs: [1],
      orderBy: 'completed_at DESC',
    );
    return maps.map((map) => Reminder.fromMap(map)).toList();
  }
}
