import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../core/widgets.dart';

import '../core/app_strings.dart';
import '../core/ui_helpers.dart';
import '../data/repositories/user_repository.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _user = TextEditingController();
  final _pass = TextEditingController();
  final _confirm = TextEditingController();

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final id = await UserRepository().register(_user.text.trim(), _pass.text, _name.text.trim());
    if (!mounted) return;
    if (id == null) {
      showMsg(context, AppStrings.t('usernameTaken'), error: true);
      return;
    }
    showMsg(context, AppStrings.t('registerSuccess'));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppStrings.t;
    String? req(String? v) => (v == null || v.trim().isEmpty) ? t('required') : null;
    return Scaffold(
      appBar: AppBar(title: Text(t('register'))),
      body: AppPage(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(children: [
            const HeroBadge(icon: Icons.family_restroom, color: AppColors.purple),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _form,
                  child: Column(children: [
                    TextFormField(
                        controller: _name,
                        decoration: InputDecoration(labelText: t('fullName'), prefixIcon: const Icon(Icons.badge)),
                        validator: req),
                    const SizedBox(height: 16),
                    TextFormField(
                        controller: _user,
                        decoration: InputDecoration(labelText: t('username'), prefixIcon: const Icon(Icons.person)),
                        validator: req),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _pass,
                      obscureText: true,
                      decoration: InputDecoration(labelText: t('password'), prefixIcon: const Icon(Icons.lock)),
                      validator: (v) => (v == null || v.length < 6) ? t('passwordShort') : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _confirm,
                      obscureText: true,
                      decoration:
                          InputDecoration(labelText: t('confirmPassword'), prefixIcon: const Icon(Icons.lock_outline)),
                      validator: (v) => v != _pass.text ? t('passwordMismatch') : null,
                    ),
                    const SizedBox(height: 24),
                    FilledButton(onPressed: _submit, child: Text(t('register').toUpperCase())),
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
