import 'package:sqflite/sqflite.dart';

import '../database_helper.dart';
import '../models/book.dart';

class BookRepository {
  Future<Database> get _db => DatabaseHelper.instance.database;

  // CREATE
  Future<int> create(Book b) async {
    final db = await _db;
    return db.insert('books', b.toMap());
  }

  // READ
  Future<List<Book>> all() async {
    final db = await _db;
    final rows = await db.query('books', orderBy: 'min_age, title');
    return rows.map(Book.fromMap).toList();
  }

  /// Recommended books for a child's age.
  Future<List<Book>> forAge(int age) async {
    final db = await _db;
    final rows = await db.query('books',
        where: 'min_age <= ? AND max_age >= ?', whereArgs: [age, age], orderBy: 'title');
    return rows.map(Book.fromMap).toList();
  }

  // UPDATE
  Future<int> update(Book b) async {
    final db = await _db;
    return db.update('books', b.toMap(), where: 'id = ?', whereArgs: [b.id]);
  }

  // DELETE (logs keep existing, their book_id becomes NULL)
  Future<int> delete(int id) async {
    final db = await _db;
    return db.delete('books', where: 'id = ?', whereArgs: [id]);
  }
}
