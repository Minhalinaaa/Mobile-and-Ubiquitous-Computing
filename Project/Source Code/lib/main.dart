import 'package:flutter/material.dart';

import 'app.dart';
import 'data/database_helper.dart';
import 'services/notification_service.dart';
import 'services/settings_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DatabaseHelper.instance.database; // creates + seeds DB on first run
  await NotificationService.init();
  await SettingsService.load();
  runApp(const ReadStreakApp());
}
