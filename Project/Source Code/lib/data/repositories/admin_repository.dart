import 'package:sqflite/sqflite.dart';

import '../database_helper.dart';

/// Statistics + report export for the admin dashboard (admin advanced feature).
class AdminRepository {
  Future<Database> get _db => DatabaseHelper.instance.database;

  Future<Map<String, int>> summary() async {
    final db = await _db;
    Future<int> count(String sql) async => Sqflite.firstIntValue(await db.rawQuery(sql)) ?? 0;
    return {
      'parents': await count("SELECT COUNT(*) FROM users WHERE role = 'parent'"),
      'children': await count('SELECT COUNT(*) FROM children'),
      'logs': await count('SELECT COUNT(*) FROM reading_logs'),
      'minutes': await count('SELECT COALESCE(SUM(minutes), 0) FROM reading_logs'),
    };
  }

  /// Top 5 books by total minutes read.
  Future<List<Map<String, Object?>>> topBooks() async {
    final db = await _db;
    return db.rawQuery('''
      SELECT b.title AS title, SUM(l.minutes) AS minutes
      FROM reading_logs l JOIN books b ON b.id = l.book_id
      GROUP BY b.id ORDER BY minutes DESC LIMIT 5''');
  }

  String _csv(Object? v) {
    final s = (v ?? '').toString().replaceAll('"', '""');
    return '"$s"';
  }

  /// CSV text of all reading logs (copied to clipboard by the dashboard).
  Future<String> exportCsv() async {
    final db = await _db;
    final rows = await db.rawQuery('''
      SELECT u.full_name AS parent, c.nickname AS child, c.age AS age,
             COALESCE(b.title, '') AS book, l.minutes AS minutes, l.log_date AS date
      FROM reading_logs l
      JOIN children c ON c.id = l.child_id
      JOIN users u ON u.id = c.user_id
      LEFT JOIN books b ON b.id = l.book_id
      ORDER BY l.log_date DESC''');
    final buf = StringBuffer('parent,child,age,book,minutes,date\n');
    for (final r in rows) {
      buf.writeln([r['parent'], r['child'], r['age'], r['book'], r['minutes'], r['date']].map(_csv).join(','));
    }
    return buf.toString();
  }
}
