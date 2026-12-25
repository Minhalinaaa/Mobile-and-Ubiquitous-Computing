import 'package:flutter/material.dart';

import '../../core/widgets.dart';
import '../../core/app_strings.dart';
import '../../core/ui_helpers.dart';
import '../../services/notification_service.dart';
import '../../services/settings_service.dart';

/// Language + daily reading reminder (notification feature).
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _on = false;
  TimeOfDay _time = const TimeOfDay(hour: 19, minute: 0);

  @override
  void initState() {
    super.initState();
    () async {
      final on = await SettingsService.reminderEnabled();
      final time = await SettingsService.reminderTime();
      if (mounted) setState(() { _on = on; _time = time; });
    }();
  }

  Future<void> _apply(bool on, TimeOfDay time) async {
    final t = AppStrings.t;
    if (on) {
      final allowed = await NotificationService.requestPermission();
      if (!mounted) return;
      if (!allowed) {
        showMsg(context, t('permissionDenied'), error: true);
        return;
      }
      await NotificationService.scheduleDaily(time.hour, time.minute, t('reminderTitle'), t('reminderBody'));
    } else {
      await NotificationService.cancelReminder();
    }
    await SettingsService.saveReminder(on, time);
    if (!mounted) return;
    setState(() { _on = on; _time = time; });
    showMsg(context, on ? t('reminderOn') : t('reminderOff'));
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null) await _apply(_on, picked);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppStrings.t;
    return Scaffold(
      appBar: AppBar(title: Text(t('settings'))),
      body: AppPage(child: ListView(children: [
        ListTile(
          title: Text(t('language')),
          trailing: SegmentedButton<String>(
            segments: const [ButtonSegment(value: 'en', label: Text('EN')), ButtonSegment(value: 'ms', label: Text('BM'))],
            selected: {AppStrings.lang.value},
            onSelectionChanged: (s) => SettingsService.setLanguage(s.first), // app restarts at home screen
          ),
        ),
        SwitchListTile(title: Text(t('reminder')), value: _on, onChanged: (v) => _apply(v, _time)),
        if (!NotificationService.supported)
          Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Text(t('reminderNote'), style: Theme.of(context).textTheme.bodySmall)),
        ListTile(
          title: Text(t('reminderTime')),
          subtitle: Text(_time.format(context)),
          enabled: _on,
          onTap: _on ? _pickTime : null,
        ),
      ])),
    );
  }
}
