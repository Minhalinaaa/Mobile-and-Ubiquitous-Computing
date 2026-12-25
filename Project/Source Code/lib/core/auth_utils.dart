import 'dart:convert';

import 'package:crypto/crypto.dart';

/// Passwords are never stored in plain text.
/// (Coursework level: SHA-256 + app salt. A real app would use bcrypt/argon2.)
const _salt = 'readstreak_sdg4_';

String hashPassword(String password) =>
    sha256.convert(utf8.encode('$_salt$password')).toString();
