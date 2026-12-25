import 'package:flutter/material.dart';

import 'core/app_strings.dart';
import 'core/app_theme.dart';
import 'core/session.dart';
import 'screens/admin/admin_dashboard_screen.dart';
import 'screens/info_screen.dart';
import 'screens/parent/parent_home_screen.dart';

class ReadStreakApp extends StatelessWidget {
  const ReadStreakApp({super.key});

  Widget _home() {
    final u = Session.user;
    if (u == null) return const InfoScreen();
    return u.isAdmin ? const AdminDashboardScreen() : const ParentHomeScreen();
  }

  @override
  Widget build(BuildContext context) {
    // Rebuilds the whole app when the language changes.
    return ValueListenableBuilder<String>(
      valueListenable: AppStrings.lang,
      builder: (_, lang, _) => MaterialApp(
        key: ValueKey(lang),
        title: 'ReadStreak',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        home: _home(),
      ),
    );
  }
}
