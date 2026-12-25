import '../data/models/reading_log.dart';
import 'date_helper.dart';

/// All calculations used on the Progress screen.
///
///  - weeklyMinutes : sum of minutes read in the last 7 days (today included)
///  - streak        : consecutive days with at least one log (ending today,
///                    or yesterday if nothing is logged yet today)
///  - level         : <60 min/week Beginner, 60-120 Reader, >120 Super Reader
///  - badge         : streak >=30 Gold, >=14 Silver, >=7 Bronze
class ReadingStats {
  final int weeklyMinutes;
  final int streak;
  final int totalMinutes;
  final String levelKey; // beginner | reader | superReader
  final String badgeKey; // badgeNone | bronze | silver | gold
  final Map<String, int> minutesByDay; // last 7 days, oldest first

  const ReadingStats({
    required this.weeklyMinutes,
    required this.streak,
    required this.totalMinutes,
    required this.levelKey,
    required this.badgeKey,
    required this.minutesByDay,
  });

  static String levelFor(int weeklyMinutes) {
    if (weeklyMinutes > 120) return 'superReader';
    if (weeklyMinutes >= 60) return 'reader';
    return 'beginner';
  }

  static String badgeFor(int streak) {
    if (streak >= 30) return 'gold';
    if (streak >= 14) return 'silver';
    if (streak >= 7) return 'bronze';
    return 'badgeNone';
  }

  static ReadingStats fromLogs(List<ReadingLog> logs, {DateTime? today}) {
    final now = dateOnly(today ?? DateTime.now());

    final byDay = <String, int>{};
    var total = 0;
    for (final l in logs) {
      byDay[l.logDate] = (byDay[l.logDate] ?? 0) + l.minutes;
      total += l.minutes;
    }

    // last 7 days, oldest first
    final week = <String, int>{};
    var weekly = 0;
    for (var i = 6; i >= 0; i--) {
      final k = dateKey(addDays(now, -i));
      final m = byDay[k] ?? 0;
      week[k] = m;
      weekly += m;
    }

    // streak
    var cursor = byDay.containsKey(dateKey(now)) ? now : addDays(now, -1);
    var streak = 0;
    while (byDay.containsKey(dateKey(cursor))) {
      streak++;
      cursor = addDays(cursor, -1);
    }

    return ReadingStats(
      weeklyMinutes: weekly,
      streak: streak,
      totalMinutes: total,
      levelKey: levelFor(weekly),
      badgeKey: badgeFor(streak),
      minutesByDay: week,
    );
  }
}
