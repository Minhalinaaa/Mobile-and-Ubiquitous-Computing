import 'package:flutter/material.dart';

import '../../core/widgets.dart';
import '../../core/app_strings.dart';
import '../../core/date_helper.dart';
import '../../core/ui_helpers.dart';
import '../../data/models/book.dart';
import '../../data/models/child.dart';
import '../../data/models/reading_log.dart';
import '../../data/repositories/book_repository.dart';
import '../../data/repositories/log_repository.dart';

/// Input data screen: create a reading log, or edit one when [log] is passed.
class LogReadingScreen extends StatefulWidget {
  final Child child;
  final ReadingLog? log;
  const LogReadingScreen({super.key, required this.child, this.log});
  @override
  State<LogReadingScreen> createState() => _LogReadingScreenState();
}

class _LogReadingScreenState extends State<LogReadingScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _minutes = TextEditingController(
    text: widget.log?.minutes.toString() ?? '',
  );
  late final TextEditingController _notes = TextEditingController(
    text: widget.log?.notes ?? '',
  );
  late DateTime _date = widget.log == null
      ? dateOnly(DateTime.now())
      : parseDateKey(widget.log!.logDate);
  int? _bookId;
  List<Book> _books = [];

  @override
  void initState() {
    super.initState();
    _bookId = widget.log?.bookId;
    BookRepository().all().then((b) {
      if (mounted) setState(() => _books = b);
    });
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(), // no future dates
    );
    if (d != null) setState(() => _date = dateOnly(d));
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final log = ReadingLog(
      id: widget.log?.id,
      childId: widget.child.id!,
      bookId: _bookId,
      minutes: int.parse(_minutes.text.trim()),
      logDate: dateKey(_date),
      notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
    );
    final repo = LogRepository();
    widget.log == null ? await repo.create(log) : await repo.update(log);
    if (!mounted) return;
    showMsg(context, AppStrings.t('saved'));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppStrings.t;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${widget.log == null ? t('logReading') : t('editLog')}: ${widget.child.nickname}',
        ),
      ),
      body: AppPage(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _form,
            child: Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(t('date')),
                  subtitle: Text(dateKey(_date)),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: _pickDate,
                ),
                TextFormField(
                  controller: _minutes,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: t('minutes')),
                  validator: (v) {
                    final n = int.tryParse(v ?? '');
                    return (n == null || n < 1 || n > 600)
                        ? t('minutesInvalid')
                        : null;
                  },
                ),
                DropdownButtonFormField<int?>(
                  initialValue: _books.any((b) => b.id == _bookId)
                      ? _bookId
                      : null,
                  decoration: InputDecoration(labelText: t('book')),
                  items: [
                    DropdownMenuItem<int?>(
                      value: null,
                      child: Text(t('noBook')),
                    ),
                    ..._books.map(
                      (b) => DropdownMenuItem<int?>(
                        value: b.id,
                        child: Text(b.title),
                      ),
                    ),
                  ],
                  onChanged: (v) => setState(() => _bookId = v),
                ),
                TextFormField(
                  controller: _notes,
                  decoration: InputDecoration(labelText: t('notes')),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(onPressed: _save, child: Text(t('save'))),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
