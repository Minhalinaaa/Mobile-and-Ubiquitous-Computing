import 'package:flutter/material.dart';

import '../../core/app_strings.dart';
import '../../core/app_theme.dart';
import '../../core/session.dart';
import '../../core/ui_helpers.dart';
import '../../core/widgets.dart';
import '../../data/models/child.dart';
import '../../data/repositories/child_repository.dart';
import '../../data/repositories/log_repository.dart';
import '../../services/settings_service.dart';
import 'add_child_screen.dart';
import 'log_reading_screen.dart';
import 'progress_screen.dart';
import 'settings_screen.dart';

/// Parent home: coloured card per child (Read) with edit / delete / log reading.
class ParentHomeScreen extends StatefulWidget {
  const ParentHomeScreen({super.key});
  @override
  State<ParentHomeScreen> createState() => _ParentHomeScreenState();
}

class _ParentHomeScreenState extends State<ParentHomeScreen> {
  late Future<List<Child>> _future;
  late Future<bool> _reminder;

  @override
  void initState() {
    super.initState();
    _future = ChildRepository().forUser(Session.user!.id!);
    _reminder = _reminderDue();
  }

  /// In-app reminder (works on web too): reminder on + time passed + nothing logged today.
  Future<bool> _reminderDue() async {
    if (!await SettingsService.reminderEnabled()) return false;
    final t = await SettingsService.reminderTime();
    final now = TimeOfDay.now();
    if (now.hour * 60 + now.minute < t.hour * 60 + t.minute) return false;
    return LogRepository().needsReadingToday(Session.user!.id!);
  }

  void _reload() => setState(() {
        _future = ChildRepository().forUser(Session.user!.id!);
        _reminder = _reminderDue();
      });

  Future<void> _go(Widget screen) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
    _reload();
  }

  Future<void> _delete(Child c) async {
    if (!await confirmDialog(context, AppStrings.t('deleteQuestion'))) return;
    await ChildRepository().delete(c.id!);
    if (!mounted) return;
    showMsg(context, AppStrings.t('deleted'));
    _reload();
  }

  Widget _circleButton(IconData icon, String tip, VoidCallback onTap) => IconButton(
        icon: Icon(icon, color: Colors.white),
        tooltip: tip,
        style: IconButton.styleFrom(backgroundColor: Colors.white24),
        onPressed: onTap,
      );

  Widget _childCard(Child c, int i) {
    final t = AppStrings.t;
    final color = AppColors.cardColors[i % AppColors.cardColors.length];
    return GestureDetector(
      onTap: () => _go(ProgressScreen(child: c)),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [BoxShadow(color: color.withAlpha(80), blurRadius: 12, offset: const Offset(0, 6))],
        ),
        child: Row(children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: Colors.white,
            child: Text(c.nickname.isEmpty ? '?' : c.nickname[0].toUpperCase(),
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: color)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(c.nickname,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(20)),
                child: Text('${t('age').split(' (').first}: ${c.age}',
                    style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
              ),
            ]),
          ),
          _circleButton(Icons.menu_book, t('logReading'), () => _go(LogReadingScreen(child: c))),
          _circleButton(Icons.edit, t('edit'), () => _go(AddChildScreen(child: c))),
          _circleButton(Icons.delete, t('delete'), () => _delete(c)),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppStrings.t;
    return Scaffold(
      appBar: AppBar(
        title: Text('${t('welcome')}, ${Session.user!.fullName}'),
        actions: [
          IconButton(icon: const Icon(Icons.settings), onPressed: () => _go(const SettingsScreen())),
          IconButton(icon: const Icon(Icons.logout), onPressed: () => logout(context)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _go(const AddChildScreen()),
        icon: const Icon(Icons.add),
        label: Text(t('addChild')),
      ),
      body: AppPage(
        child: Column(children: [
          // in-app reminder banner
          FutureBuilder<bool>(
            future: _reminder,
            builder: (context, snap) => snap.data == true
                ? Container(
                    width: double.infinity,
                    margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: AppColors.yellow, borderRadius: BorderRadius.circular(20)),
                    child: Row(children: [
                      const Icon(Icons.notifications_active, color: AppColors.ink),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text('${t('reminderTitle')} ${t('noReadingToday')}',
                            style: const TextStyle(fontWeight: FontWeight.w800)),
                      ),
                    ]),
                  )
                : const SizedBox.shrink(),
          ),
          Expanded(
            child: FutureBuilder<List<Child>>(
              future: _future,
              builder: (context, snap) {
                if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                final children = snap.data!;
                if (children.isEmpty) {
                  return Center(
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      const HeroBadge(icon: Icons.child_care, color: AppColors.lilac, size: 100),
                      const SizedBox(height: 16),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: Text(t('noChildren'),
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                      ),
                    ]),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                  itemCount: children.length,
                  itemBuilder: (_, i) => _childCard(children[i], i),
                );
              },
            ),
          ),
        ]),
      ),
    );
  }
}
