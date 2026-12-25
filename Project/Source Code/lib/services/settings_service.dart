import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_strings.dart';

/// Stores language + reminder settings on the device.
class SettingsService {
  static Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    AppStrings.lang.value = p.getString('lang') ?? 'en';
  }

  static Future<void> setLanguage(String lang) async {
    final p = await SharedPreferences.getInstance();
    await p.setString('lang', lang);
    AppStrings.lang.value = lang;
  }

  static Future<bool> reminderEnabled() async =>
      (await SharedPreferences.getInstance()).getBool('reminder_on') ?? false;

  static Future<TimeOfDay> reminderTime() async {
    final p = await SharedPreferences.getInstance();
    return TimeOfDay(hour: p.getInt('reminder_h') ?? 19, minute: p.getInt('reminder_m') ?? 0);
  }

  static Future<void> saveReminder(bool on, TimeOfDay t) async {
    final p = await SharedPreferences.getInstance();
    await p.setBool('reminder_on', on);
    await p.setInt('reminder_h', t.hour);
    await p.setInt('reminder_m', t.minute);
  }
}
