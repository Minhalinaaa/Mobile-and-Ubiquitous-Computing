import 'package:sqflite/sqflite.dart';

import '../database_helper.dart';
import '../models/child.dart';

class ChildRepository {
  Future<Database> get _db => DatabaseHelper.instance.database;

  // CREATE
  Future<int> create(Child c) async {
    final db = await _db;
    return db.insert('children', {...c.toMap(), 'created_at': DateTime.now().toIso8601String()});
  }

  // READ (parent: only their own children)
  Future<List<Child>> forUser(int userId) async {
    final db = await _db;
    final rows = await db.query('children', where: 'user_id = ?', whereArgs: [userId], orderBy: 'nickname');
    return rows.map(Child.fromMap).toList();
  }

  // READ (admin: all children + parent name)
  Future<List<Child>> all() async {
    final db = await _db;
    final rows = await db.rawQuery('''
      SELECT c.*, u.full_name AS parent_name
      FROM children c JOIN users u ON u.id = c.user_id
      ORDER BY u.full_name, c.nickname''');
    return rows.map(Child.fromMap).toList();
  }

  // UPDATE
  Future<int> update(Child c) async {
    final db = await _db;
    return db.update('children', {'nickname': c.nickname, 'age': c.age}, where: 'id = ?', whereArgs: [c.id]);
  }

  // DELETE (also deletes the child's reading logs - ON DELETE CASCADE)
  Future<int> delete(int id) async {
    final db = await _db;
    return db.delete('children', where: 'id = ?', whereArgs: [id]);
  }
}
