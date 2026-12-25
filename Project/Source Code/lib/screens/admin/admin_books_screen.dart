import 'package:flutter/material.dart';

import '../../core/widgets.dart';
import '../../core/app_strings.dart';
import '../../core/ui_helpers.dart';
import '../../data/models/book.dart';
import '../../data/repositories/book_repository.dart';

/// Admin: full CRUD on the book catalogue (add, view, update, delete).
class AdminBooksScreen extends StatefulWidget {
  const AdminBooksScreen({super.key});
  @override
  State<AdminBooksScreen> createState() => _AdminBooksScreenState();
}

class _AdminBooksScreenState extends State<AdminBooksScreen> {
  late Future<List<Book>> _future = BookRepository().all();

  void _reload() => setState(() {
    _future = BookRepository().all();
  });

  /// Shared dialog for add (book == null) and edit.
  Future<void> _form([Book? book]) async {
    final t = AppStrings.t;
    final title = TextEditingController(text: book?.title ?? '');
    final author = TextEditingController(text: book?.author ?? '');
    final minAge = TextEditingController(text: book?.minAge.toString() ?? '');
    final maxAge = TextEditingController(text: book?.maxAge.toString() ?? '');

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(book == null ? t('addBook') : t('editBook')),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: title, decoration: InputDecoration(labelText: t('title'))),
            TextField(controller: author, decoration: InputDecoration(labelText: t('author'))),
            TextField(controller: minAge, keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: t('minAge'))),
            TextField(controller: maxAge, keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: t('maxAge'))),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(t('cancel'))),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(t('save'))),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    final lo = int.tryParse(minAge.text.trim());
    final hi = int.tryParse(maxAge.text.trim());
    if (title.text.trim().isEmpty || author.text.trim().isEmpty) {
      showMsg(context, t('required'), error: true);
      return;
    }
    if (lo == null || hi == null || lo < 1 || hi > 12 || lo > hi) {
      showMsg(context, t('ageRangeInvalid'), error: true);
      return;
    }
    final b = Book(id: book?.id, title: title.text.trim(), author: author.text.trim(), minAge: lo, maxAge: hi);
    book == null ? await BookRepository().create(b) : await BookRepository().update(b);
    if (!mounted) return;
    showMsg(context, t('saved'));
    _reload();
  }

  Future<void> _delete(Book b) async {
    if (!await confirmDialog(context, AppStrings.t('deleteQuestion'))) return;
    await BookRepository().delete(b.id!);
    if (!mounted) return;
    showMsg(context, AppStrings.t('deleted'));
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppStrings.t;
    return Scaffold(
      appBar: AppBar(title: Text(t('manageBooks'))),
      floatingActionButton: FloatingActionButton(onPressed: () => _form(), child: const Icon(Icons.add)),
      body: AppPage(child: FutureBuilder<List<Book>>(
        future: _future,
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final list = snap.data!;
          if (list.isEmpty) return Center(child: Text(t('noData')));
          return ListView.builder(
            itemCount: list.length,
            itemBuilder: (_, i) {
              final b = list[i];
              return ListTile(
                title: Text(b.title),
                subtitle: Text('${b.author}  |  ${b.minAge}-${b.maxAge}'),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  IconButton(icon: const Icon(Icons.edit), onPressed: () => _form(b)),
                  IconButton(icon: const Icon(Icons.delete), onPressed: () => _delete(b)),
                ]),
              );
            },
          );
        },
      )),
    );
  }
}
