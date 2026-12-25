import 'package:flutter/material.dart';

import '../../core/widgets.dart';
import '../../core/app_strings.dart';
import '../../core/ui_helpers.dart';
import '../../data/models/child.dart';
import '../../data/repositories/child_repository.dart';

/// Admin: view all children (with parent name), update and delete.
class AdminChildrenScreen extends StatefulWidget {
  const AdminChildrenScreen({super.key});
  @override
  State<AdminChildrenScreen> createState() => _AdminChildrenScreenState();
}

class _AdminChildrenScreenState extends State<AdminChildrenScreen> {
  late Future<List<Child>> _future = ChildRepository().all();

  void _reload() => setState(() {
    _future = ChildRepository().all();
  });

  Future<void> _edit(Child c) async {
    final t = AppStrings.t;
    final nick = TextEditingController(text: c.nickname);
    final age = TextEditingController(text: '${c.age}');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t('editChild')),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: nick, decoration: InputDecoration(labelText: t('nickname'))),
          TextField(controller: age, keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: t('age'))),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(t('cancel'))),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(t('save'))),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    final a = int.tryParse(age.text.trim());
    if (nick.text.trim().isEmpty) {
      showMsg(context, t('required'), error: true);
      return;
    }
    if (a == null || a < 1 || a > 12) {
      showMsg(context, t('ageInvalid'), error: true);
      return;
    }
    await ChildRepository().update(Child(id: c.id, userId: c.userId, nickname: nick.text.trim(), age: a));
    if (!mounted) return;
    showMsg(context, t('saved'));
    _reload();
  }

  Future<void> _delete(Child c) async {
    if (!await confirmDialog(context, AppStrings.t('deleteQuestion'))) return;
    await ChildRepository().delete(c.id!);
    if (!mounted) return;
    showMsg(context, AppStrings.t('deleted'));
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppStrings.t;
    return Scaffold(
      appBar: AppBar(title: Text(t('manageChildren'))),
      body: AppPage(child: FutureBuilder<List<Child>>(
        future: _future,
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final list = snap.data!;
          if (list.isEmpty) return Center(child: Text(t('noData')));
          return ListView.builder(
            itemCount: list.length,
            itemBuilder: (_, i) {
              final c = list[i];
              return ListTile(
                title: Text('${c.nickname} (${c.age})'),
                subtitle: Text('${t('parent')}: ${c.parentName}'),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  IconButton(icon: const Icon(Icons.edit), onPressed: () => _edit(c)),
                  IconButton(icon: const Icon(Icons.delete), onPressed: () => _delete(c)),
                ]),
              );
            },
          );
        },
      )),
    );
  }
}
