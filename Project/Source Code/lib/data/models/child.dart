class Child {
  final int? id;
  final int userId;
  final String nickname;
  final int age;
  final String? parentName; // only filled by admin join queries

  const Child({this.id, required this.userId, required this.nickname, required this.age, this.parentName});

  factory Child.fromMap(Map<String, Object?> m) => Child(
        id: m['id'] as int?,
        userId: m['user_id'] as int,
        nickname: m['nickname'] as String,
        age: m['age'] as int,
        parentName: m['parent_name'] as String?,
      );

  Map<String, Object?> toMap() => {'user_id': userId, 'nickname': nickname, 'age': age};
}
