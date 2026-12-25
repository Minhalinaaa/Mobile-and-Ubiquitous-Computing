import 'package:sqflite/sqflite.dart';

import '../../core/date_helper.dart';
import '../database_helper.dart';
import '../models/reading_log.dart';

class LogRepository {
  Future<Database> get _db => DatabaseHelper.instance.database;

  // CREATE
  Future<int> create(ReadingLog l) async {
    final db = await _db;
    return db.insert('reading_logs', {...l.toMap(), 'created_at': DateTime.now().toIso8601String()});
  }

  // READ (one child)
  Future<List<ReadingLog>> forChild(int childId) async {
    final db = await _db;
    final rows = await db.rawQuery('''
      SELECT l.*, b.title AS book_title
      FROM reading_logs l LEFT JOIN books b ON b.id = l.book_id
      WHERE l.child_id = ?
      ORDER BY l.log_date DESC, l.id DESC''', [childId]);
    return rows.map(ReadingLog.fromMap).toList();
  }

  // READ (admin: every log with child + book name)
  Future<List<ReadingLog>> all() async {
    final db = await _db;
    final rows = await db.rawQuery('''
      SELECT l.*, c.nickname AS child_name, b.title AS book_title
      FROM reading_logs l
      JOIN children c ON c.id = l.child_id
      LEFT JOIN books b ON b.id = l.book_id
      ORDER BY l.log_date DESC, l.id DESC''');
    return rows.map(ReadingLog.fromMap).toList();
  }

  // UPDATE
  Future<int> update(ReadingLog l) async {
    final db = await _db;
    return db.update('reading_logs', l.toMap(), where: 'id = ?', whereArgs: [l.id]);
  }

  // DELETE
  Future<int> delete(int id) async {
    final db = await _db;
    return db.delete('reading_logs', where: 'id = ?', whereArgs: [id]);
  }

  /// True if the parent has children but no reading was logged today (drives the reminder banner).
  Future<bool> needsReadingToday(int userId) async {
    final db = await _db;
    final r = await db.rawQuery('''
      SELECT
        (SELECT COUNT(*) FROM children WHERE user_id = ?) AS kids,
        (SELECT COUNT(*) FROM reading_logs l JOIN children c ON c.id = l.child_id
          WHERE c.user_id = ? AND l.log_date = ?) AS today''', [userId, userId, dateKey(DateTime.now())]);
    return (r.first['kids'] as int) > 0 && (r.first['today'] as int) == 0;
  }
}
