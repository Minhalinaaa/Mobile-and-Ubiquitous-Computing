import 'package:flutter/material.dart';

import '../../core/app_strings.dart';
import '../../core/app_theme.dart';
import '../../core/date_helper.dart';
import '../../core/reading_stats.dart';
import '../../core/ui_helpers.dart';
import '../../core/widgets.dart';
import '../../data/models/book.dart';
import '../../data/models/child.dart';
import '../../data/models/reading_log.dart';
import '../../data/repositories/book_repository.dart';
import '../../data/repositories/log_repository.dart';
import 'log_reading_screen.dart';

/// Calculation + Display result screen.
class ProgressScreen extends StatefulWidget {
  final Child child;
  const ProgressScreen({super.key, required this.child});
  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  late Future<List<dynamic>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<dynamic>> _load() async => [
    await LogRepository().forChild(widget.child.id!),
    await BookRepository().forAge(widget.child.age),
  ];

  void _reload() => setState(() {
    _future = _load();
  });

  Future<void> _openLog([ReadingLog? log]) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LogReadingScreen(child: widget.child, log: log),
      ),
    );
    _reload();
  }

  Future<void> _delete(ReadingLog l) async {
    if (!await confirmDialog(context, AppStrings.t('deleteQuestion'))) return;
    await LogRepository().delete(l.id!);
    if (!mounted) return;
    showMsg(context, AppStrings.t('deleted'));
    _reload();
  }

  Color _badgeColor(String key) {
    switch (key) {
      case 'bronze':
        return const Color(0xFFCD7F32);
      case 'silver':
        return const Color(0xFFE6E6E6);
      case 'gold':
        return AppColors.yellow;
      default:
        return Colors.white54;
    }
  }

  String _dayLetter(String key) =>
      const ['M', 'T', 'W', 'T', 'F', 'S', 'S'][parseDateKey(key).weekday - 1];

  // ---------- UI pieces ----------

  Widget _streakHero(ReadingStats s) {
    final t = AppStrings.t;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.red, AppColors.orange],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppColors.red.withAlpha(80),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(
            Icons.local_fire_department,
            color: AppColors.yellow,
            size: 76,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${s.streak}',
                  style: const TextStyle(
                    fontSize: 58,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    height: 1,
                  ),
                ),
                Text(
                  '${t('streak')} (${t('days')})',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          Column(
            children: [
              Icon(
                Icons.emoji_events,
                size: 44,
                color: _badgeColor(s.badgeKey),
              ),
              Text(
                t(s.badgeKey),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statRow(ReadingStats s) {
    final t = AppStrings.t;
    return Row(
      children: [
        Expanded(
          child: StatCard(
            icon: Icons.timer,
            label: t('weeklyMinutes'),
            value: '${s.weeklyMinutes}',
            color: AppColors.cyanDark,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: StatCard(
            icon: Icons.menu_book,
            label: t('totalMinutes'),
            value: '${s.totalMinutes}',
            color: AppColors.purple,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: StatCard(
            icon: Icons.rocket_launch,
            label: t('level'),
            value: t(s.levelKey),
            color: AppColors.green,
          ),
        ),
      ],
    );
  }

  Widget _chart(ReadingStats s) {
    final maxDay = s.minutesByDay.values.fold<int>(1, (a, b) => b > a ? b : a);
    final today = dateKey(DateTime.now());
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          height: 130,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: s.minutesByDay.entries.map((e) {
              final h = 80.0 * e.value / maxDay;
              return Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      '${e.value}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      height: h < 4 ? 4 : h,
                      margin: const EdgeInsets.symmetric(horizontal: 5),
                      decoration: BoxDecoration(
                        color: e.key == today ? AppColors.red : AppColors.cyan,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _dayLetter(e.key),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  Widget _books(List<Book> books) {
    if (books.isEmpty)
      return Padding(
        padding: const EdgeInsets.all(8),
        child: Text(AppStrings.t('noData')),
      );
    return SizedBox(
      height: 125,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: books.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (_, i) {
          final b = books[i];
          return Container(
            width: 150,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.cardColors[i % AppColors.cardColors.length],
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.menu_book, color: Colors.white),
                const Spacer(),
                Text(
                  b.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  '${b.minAge}-${b.maxAge}',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _logTile(ReadingLog l) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.mint,
          child: Text(
            '${l.minutes}',
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              color: AppColors.ink,
            ),
          ),
        ),
        title: Text(
          l.logDate,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        subtitle: Text(
          [
            if (l.bookTitle != null) l.bookTitle!,
            if (l.notes != null) l.notes!,
          ].join(' | '),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, color: AppColors.purple),
              onPressed: () => _openLog(l),
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: AppColors.red),
              onPressed: () => _delete(l),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppStrings.t;
    return Scaffold(
      appBar: AppBar(title: Text('${t('progress')}: ${widget.child.nickname}')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openLog(),
        icon: const Icon(Icons.add),
        label: Text(t('logReading')),
      ),
      body: AppPage(
        child: FutureBuilder<List<dynamic>>(
          future: _future,
          builder: (context, snap) {
            if (!snap.hasData)
              return const Center(child: CircularProgressIndicator());
            final logs = snap.data![0] as List<ReadingLog>;
            final books = snap.data![1] as List<Book>;
            final s = ReadingStats.fromLogs(logs);

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
              children: [
                _streakHero(s),
                const SizedBox(height: 12),
                _statRow(s),
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                  child: Text(
                    t('levelHint'),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                SectionTitle(t('last7Days'), color: AppColors.cyanDark),
                _chart(s),
                SectionTitle(t('recommendedBooks'), color: AppColors.magenta),
                _books(books),
                SectionTitle(t('readingHistory'), color: AppColors.green),
                if (logs.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Text(t('noLogs')),
                  ),
                ...logs.map(_logTile),
              ],
            );
          },
        ),
      ),
    );
  }
}
