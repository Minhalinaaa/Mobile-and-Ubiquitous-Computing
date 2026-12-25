import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/app_strings.dart';
import '../../core/app_theme.dart';
import '../../core/ui_helpers.dart';
import '../../core/widgets.dart';
import '../../data/repositories/admin_repository.dart';
import 'admin_books_screen.dart';
import 'admin_children_screen.dart';
import 'admin_logs_screen.dart';

/// Admin home: statistics + chart + CSV export (admin advanced feature).
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});
  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  late Future<List<dynamic>> _future = _load();

  Future<List<dynamic>> _load() async =>
      [await AdminRepository().summary(), await AdminRepository().topBooks()];

  Future<void> _go(Widget screen) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
    setState(() {
      _future = _load();
    });
  }

  Future<void> _export() async {
    final csv = await AdminRepository().exportCsv();
    await Clipboard.setData(ClipboardData(text: csv));
    if (!mounted) return;
    showMsg(context, AppStrings.t('csvCopied'));
  }

  Widget _navTile(IconData icon, String title, Color color, VoidCallback onTap) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(backgroundColor: color, child: Icon(icon, color: Colors.white)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppStrings.t;
    return Scaffold(
      appBar: AppBar(
        title: Text(t('adminDashboard')),
        actions: [IconButton(icon: const Icon(Icons.logout), tooltip: t('logout'), onPressed: () => logout(context))],
      ),
      body: AppPage(
        child: FutureBuilder<List<dynamic>>(
          future: _future,
          builder: (context, snap) {
            if (!snap.hasData) return const Center(child: CircularProgressIndicator());
            final s = snap.data![0] as Map<String, int>;
            final top = snap.data![1] as List<Map<String, Object?>>;
            final maxMin = top.fold<int>(1, (a, r) => (r['minutes'] as int) > a ? r['minutes'] as int : a);

            return ListView(padding: const EdgeInsets.all(16), children: [
              // ---- summary tiles ----
              Row(children: [
                Expanded(
                    child: StatCard(
                        icon: Icons.family_restroom,
                        label: t('totalParents'),
                        value: '${s['parents']}',
                        color: AppColors.purple)),
                const SizedBox(width: 10),
                Expanded(
                    child: StatCard(
                        icon: Icons.child_care,
                        label: t('totalChildren'),
                        value: '${s['children']}',
                        color: AppColors.cyanDark)),
              ]),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(
                    child: StatCard(
                        icon: Icons.list_alt, label: t('totalLogs'), value: '${s['logs']}', color: AppColors.red)),
                const SizedBox(width: 10),
                Expanded(
                    child: StatCard(
                        icon: Icons.timer,
                        label: t('totalMinutes'),
                        value: '${s['minutes']}',
                        color: AppColors.green)),
              ]),

              // ---- top books chart ----
              SectionTitle(t('topBooks'), color: AppColors.magenta),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: top.isEmpty
                      ? Text(t('noData'))
                      : Column(
                          children: [
                            for (var i = 0; i < top.length; i++)
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 5),
                                child: Row(children: [
                                  SizedBox(
                                      width: 110,
                                      child: Text(top[i]['title'] as String,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontWeight: FontWeight.w700))),
                                  Expanded(
                                    child: FractionallySizedBox(
                                      alignment: Alignment.centerLeft,
                                      widthFactor: (top[i]['minutes'] as int) / maxMin,
                                      child: Container(
                                        height: 18,
                                        decoration: BoxDecoration(
                                          color: AppColors.cardColors[i % AppColors.cardColors.length],
                                          borderRadius: BorderRadius.circular(9),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Text('  ${top[i]['minutes']}', style: const TextStyle(fontWeight: FontWeight.w800)),
                                ]),
                              ),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 12),

              // ---- navigation ----
              _navTile(Icons.list_alt, t('manageLogs'), AppColors.red, () => _go(const AdminLogsScreen())),
              _navTile(Icons.child_care, t('manageChildren'), AppColors.cyanDark,
                  () => _go(const AdminChildrenScreen())),
              _navTile(Icons.menu_book, t('manageBooks'), AppColors.purple, () => _go(const AdminBooksScreen())),
              _navTile(Icons.download, t('exportCsv'), AppColors.green, _export),
            ]);
          },
        ),
      ),
    );
  }
}
