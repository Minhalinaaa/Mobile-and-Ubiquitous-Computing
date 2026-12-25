import 'package:flutter_test/flutter_test.dart';
import 'package:readstreak/core/reading_stats.dart';
import 'package:readstreak/data/models/reading_log.dart';

ReadingLog log(String date, int minutes) =>
    ReadingLog(childId: 1, minutes: minutes, logDate: date);

void main() {
  final today = DateTime(2026, 12, 20);

  test('streak counts consecutive days ending today', () {
    final s = ReadingStats.fromLogs(
        [log('2026-12-20', 10), log('2026-12-19', 20), log('2026-12-18', 5), log('2026-12-15', 30)],
        today: today);
    expect(s.streak, 3);
    expect(s.weeklyMinutes, 65);
    expect(s.levelKey, 'reader');
  });

  test('streak still counts if nothing logged yet today', () {
    final s = ReadingStats.fromLogs([log('2026-12-19', 10), log('2026-12-18', 10)], today: today);
    expect(s.streak, 2);
  });

  test('level and badge thresholds', () {
    expect(ReadingStats.levelFor(59), 'beginner');
    expect(ReadingStats.levelFor(60), 'reader');
    expect(ReadingStats.levelFor(121), 'superReader');
    expect(ReadingStats.badgeFor(6), 'badgeNone');
    expect(ReadingStats.badgeFor(7), 'bronze');
    expect(ReadingStats.badgeFor(14), 'silver');
    expect(ReadingStats.badgeFor(30), 'gold');
  });
}
