class AppUser {
  final int? id;
  final String username;
  final String fullName;
  final String role; // 'parent' or 'admin'

  const AppUser({this.id, required this.username, required this.fullName, required this.role});

  bool get isAdmin => role == 'admin';

  factory AppUser.fromMap(Map<String, Object?> m) => AppUser(
        id: m['id'] as int?,
        username: m['username'] as String,
        fullName: m['full_name'] as String,
        role: m['role'] as String,
      );
}
