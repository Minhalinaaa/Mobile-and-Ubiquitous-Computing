import 'package:sqflite/sqflite.dart';

import '../../core/auth_utils.dart';
import '../database_helper.dart';
import '../models/app_user.dart';

class UserRepository {
  Future<Database> get _db => DatabaseHelper.instance.database;

  /// CREATE. Returns the new id, or null if the username already exists.
  Future<int?> register(String username, String password, String fullName) async {
    final db = await _db;
    try {
      return await db.insert('users', {
        'username': username,
        'password_hash': hashPassword(password),
        'full_name': fullName,
        'role': 'parent',
        'created_at': DateTime.now().toIso8601String(),
      });
    } on DatabaseException {
      return null; // UNIQUE constraint on username
    }
  }

  /// READ. Returns the user if the credentials are correct, otherwise null.
  Future<AppUser?> login(String username, String password) async {
    final db = await _db;
    final rows = await db.query(
      'users',
      where: 'username = ? AND password_hash = ?',
      whereArgs: [username, hashPassword(password)],
      limit: 1,
    );
    return rows.isEmpty ? null : AppUser.fromMap(rows.first);
  }
}
