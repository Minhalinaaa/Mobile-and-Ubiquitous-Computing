import 'package:flutter/material.dart';

import '../../core/widgets.dart';
import '../../core/app_strings.dart';
import '../../core/session.dart';
import '../../core/ui_helpers.dart';
import '../../data/models/child.dart';
import '../../data/repositories/child_repository.dart';

/// Create a child, or edit one when [child] is passed.
class AddChildScreen extends StatefulWidget {
  final Child? child;
  const AddChildScreen({super.key, this.child});
  @override
  State<AddChildScreen> createState() => _AddChildScreenState();
}

class _AddChildScreenState extends State<AddChildScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _nick = TextEditingController(text: widget.child?.nickname ?? '');
  late final TextEditingController _age = TextEditingController(text: widget.child?.age.toString() ?? '');

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final repo = ChildRepository();
    final c = Child(
      id: widget.child?.id,
      userId: Session.user!.id!,
      nickname: _nick.text.trim(),
      age: int.parse(_age.text.trim()),
    );
    widget.child == null ? await repo.create(c) : await repo.update(c);
    if (!mounted) return;
    showMsg(context, AppStrings.t('saved'));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppStrings.t;
    return Scaffold(
      appBar: AppBar(title: Text(widget.child == null ? t('addChild') : t('editChild'))),
      body: AppPage(child: Padding(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _form,
          child: Column(children: [
            TextFormField(
              controller: _nick,
              decoration: InputDecoration(labelText: t('nickname'), helperText: t('privacyNote')),
              validator: (v) => (v == null || v.trim().isEmpty) ? t('required') : null,
            ),
            TextFormField(
              controller: _age,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: t('age')),
              validator: (v) {
                final n = int.tryParse(v ?? '');
                return (n == null || n < 1 || n > 12) ? t('ageInvalid') : null;
              },
            ),
            const SizedBox(height: 24),
            SizedBox(width: double.infinity, child: FilledButton(onPressed: _save, child: Text(t('save')))),
          ]),
        ),
      )),
    );
  }
}
