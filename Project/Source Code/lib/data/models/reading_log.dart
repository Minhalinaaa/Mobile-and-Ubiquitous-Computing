class ReadingLog {
  final int? id;
  final int childId;
  final int? bookId;
  final int minutes;
  final String logDate; // yyyy-MM-dd
  final String? notes;
  final String? childName; // only filled by join queries
  final String? bookTitle; // only filled by join queries

  const ReadingLog({
    this.id,
    required this.childId,
    this.bookId,
    required this.minutes,
    required this.logDate,
    this.notes,
    this.childName,
    this.bookTitle,
  });

  factory ReadingLog.fromMap(Map<String, Object?> m) => ReadingLog(
        id: m['id'] as int?,
        childId: m['child_id'] as int,
        bookId: m['book_id'] as int?,
        minutes: m['minutes'] as int,
        logDate: m['log_date'] as String,
        notes: m['notes'] as String?,
        childName: m['child_name'] as String?,
        bookTitle: m['book_title'] as String?,
      );

  Map<String, Object?> toMap() => {
        'child_id': childId,
        'book_id': bookId,
        'minutes': minutes,
        'log_date': logDate,
        'notes': notes,
      };
}
