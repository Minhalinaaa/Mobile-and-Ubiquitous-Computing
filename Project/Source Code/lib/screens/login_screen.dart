import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../core/widgets.dart';

import '../core/app_strings.dart';
import '../core/session.dart';
import '../core/ui_helpers.dart';
import '../data/repositories/user_repository.dart';
import 'admin/admin_dashboard_screen.dart';
import 'parent/parent_home_screen.dart';

/// One login screen for both roles. Admin accounts go to the admin dashboard.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _user = TextEditingController();
  final _pass = TextEditingController();
  bool _busy = false;

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final user = await UserRepository().login(_user.text.trim(), _pass.text);
    if (!mounted) return;
    setState(() => _busy = false);

    if (user == null) {
      showMsg(context, AppStrings.t('invalidLogin'), error: true); // error message
      return;
    }
    Session.user = user;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
          builder: (_) => user.isAdmin ? const AdminDashboardScreen() : const ParentHomeScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppStrings.t;
    return Scaffold(
      appBar: AppBar(title: Text(t('login'))),
      body: AppPage(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(children: [
            const SizedBox(height: 8),
            const HeroBadge(icon: Icons.auto_stories, color: AppColors.cyanDark),
            const SizedBox(height: 12),
            Text(t('appName'),
                style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w900, color: AppColors.cyan)),
            Text(t('tagline'),
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.green)),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _form,
                  child: Column(children: [
                    TextFormField(
                      controller: _user,
                      decoration: InputDecoration(labelText: t('username'), prefixIcon: const Icon(Icons.person)),
                      validator: (v) => (v == null || v.trim().isEmpty) ? t('required') : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _pass,
                      obscureText: true,
                      decoration: InputDecoration(labelText: t('password'), prefixIcon: const Icon(Icons.lock)),
                      validator: (v) => (v == null || v.isEmpty) ? t('required') : null,
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: AppColors.red),
                      onPressed: _busy ? null : _submit,
                      child: Text(t('login').toUpperCase()),
                    ),
                  ]),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
