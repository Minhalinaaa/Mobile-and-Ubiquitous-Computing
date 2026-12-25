import '../data/models/app_user.dart';

/// Keeps the logged-in user in memory (cleared on logout / app restart).
class Session {
  static AppUser? user;
  static bool get isLoggedIn => user != null;
}
