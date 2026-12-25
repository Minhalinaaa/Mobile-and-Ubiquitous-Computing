class Book {
  final int? id;
  final String title;
  final String author;
  final int minAge;
  final int maxAge;

  const Book({this.id, required this.title, required this.author, required this.minAge, required this.maxAge});

  factory Book.fromMap(Map<String, Object?> m) => Book(
        id: m['id'] as int?,
        title: m['title'] as String,
        author: m['author'] as String,
        minAge: m['min_age'] as int,
        maxAge: m['max_age'] as int,
      );

  Map<String, Object?> toMap() =>
      {'title': title, 'author': author, 'min_age': minAge, 'max_age': maxAge};
}
