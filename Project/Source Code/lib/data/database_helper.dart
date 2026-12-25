import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart' show databaseFactoryFfiWeb;

import '../core/auth_utils.dart';

/// SQLite database.
///
/// Tables and relationships:
///   users (1) ──< children (1) ──< reading_logs >── (1) books
///
///   users         : parents and the admin (role column)
///   children      : belongs to a user (parent)
///   books         : book catalogue, managed by admin
///   reading_logs  : belongs to a child, optionally linked to a book
class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();
  static Database? _db;

  Future<Database> get database async => _db ??= await _open();

  Future<Database> _open() async {
    final String path;
    if (kIsWeb) {
      // Chrome/web: SQLite runs in the browser (needs the one-time web setup, see README).
      databaseFactory = databaseFactoryFfiWeb;
      path = 'readstreak.db';
    } else {
      path = join(await getDatabasesPath(), 'readstreak.db');
    }
    return openDatabase(
      path,
      version: 1,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id            INTEGER PRIMARY KEY AUTOINCREMENT,
        username      TEXT NOT NULL UNIQUE,
        password_hash TEXT NOT NULL,
        full_name     TEXT NOT NULL,
        role          TEXT NOT NULL DEFAULT 'parent',
        created_at    TEXT NOT NULL
      )''');

    await db.execute('''
      CREATE TABLE children (
        id         INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id    INTEGER NOT NULL,
        nickname   TEXT NOT NULL,
        age        INTEGER NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
      )''');

    await db.execute('''
      CREATE TABLE books (
        id      INTEGER PRIMARY KEY AUTOINCREMENT,
        title   TEXT NOT NULL,
        author  TEXT NOT NULL,
        min_age INTEGER NOT NULL,
        max_age INTEGER NOT NULL
      )''');

    await db.execute('''
      CREATE TABLE reading_logs (
        id         INTEGER PRIMARY KEY AUTOINCREMENT,
        child_id   INTEGER NOT NULL,
        book_id    INTEGER,
        minutes    INTEGER NOT NULL,
        log_date   TEXT NOT NULL,
        notes      TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (child_id) REFERENCES children(id) ON DELETE CASCADE,
        FOREIGN KEY (book_id)  REFERENCES books(id)    ON DELETE SET NULL
      )''');

    await _seed(db);
  }

  Future<void> _seed(Database db) async {
    final now = DateTime.now().toIso8601String();

    // Default admin account  ->  username: admin   password: admin123
    await db.insert('users', {
      'username': 'admin',
      'password_hash': hashPassword('admin123'),
      'full_name': 'Administrator',
      'role': 'admin',
      'created_at': now,
    });

    // Sample books (replace with your own list). Columns: title, author, min_age, max_age
    const books = [
      ['The Little Rabbit', 'Sample Author', 2, 4],
      ['Big Red Boat', 'Sample Author', 2, 5],
      ['Animals at the Farm', 'Sample Author', 3, 5],
      ['Ali and the Kite', 'Sample Author', 4, 6],
      ['Siti Plants a Garden', 'Sample Author', 5, 7],
      ['The Moon Adventure', 'Sample Author', 6, 8],
      ['Mystery at the Market', 'Sample Author', 7, 10],
      ['Journey to the Rainforest', 'Sample Author', 8, 12],
    ];
    for (final b in books) {
      await db.insert('books', {'title': b[0], 'author': b[1], 'min_age': b[2], 'max_age': b[3]});
    }
  }
}
