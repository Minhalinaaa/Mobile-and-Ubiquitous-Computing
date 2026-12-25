import 'package:flutter/material.dart';

import '../core/app_strings.dart';
import '../core/app_theme.dart';
import '../core/widgets.dart';
import '../services/settings_service.dart';
import 'login_screen.dart';
import 'register_screen.dart';

/// Screen 1: colourful landing / info page.
class InfoScreen extends StatelessWidget {
  const InfoScreen({super.key});

  Widget _bubble(IconData icon, Color color, double size) => HeroBadge(icon: icon, color: color, size: size);

  /// Simple illustration made from shapes + icons.
  /// TODO(UI): replace with your own artwork, e.g. Image.asset('assets/hero.png')
  Widget _hero() {
    return SizedBox(
      height: 200,
      child: Stack(alignment: Alignment.center, children: [
        Container(width: 160, height: 160, decoration: const BoxDecoration(color: AppColors.yellow, shape: BoxShape.circle)),
        const Icon(Icons.auto_stories, size: 90, color: AppColors.purple),
        Align(alignment: const Alignment(-0.8, -0.7), child: _bubble(Icons.local_fire_department, AppColors.red, 56)),
        Align(alignment: const Alignment(0.85, -0.5), child: _bubble(Icons.star_rounded, AppColors.magenta, 48)),
        Align(alignment: const Alignment(-0.7, 0.8), child: _bubble(Icons.emoji_events, AppColors.cyanDark, 50)),
        Align(alignment: const Alignment(0.75, 0.85), child: _bubble(Icons.favorite, AppColors.green, 44)),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppStrings.t;
    final isEn = AppStrings.lang.value == 'en';
    return Scaffold(
      body: AppPage(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            child: Column(children: [
              // top bar: logo + language
              Row(children: [
                const Icon(Icons.auto_stories, color: AppColors.purple),
                const SizedBox(width: 8),
                Text(t('appName'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                const Spacer(),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(minimumSize: const Size(64, 36)),
                  onPressed: () => SettingsService.setLanguage(isEn ? 'ms' : 'en'),
                  child: Text(isEn ? 'BM' : 'EN'),
                ),
              ]),
              const SizedBox(height: 16),
              _hero(),
              const SizedBox(height: 8),
              Text(
                '${t('welcome')}!',
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.purple),
              ),
              const FittedBox(
                fit: BoxFit.scaleDown,
                child: Text('READSTREAK',
                    style: TextStyle(fontSize: 52, fontWeight: FontWeight.w900, color: AppColors.cyan, height: 1.1)),
              ),
              const SizedBox(height: 12),
              Text(t('tagline'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.green)),
              const SizedBox(height: 8),
              Text(t('infoBody'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 14, height: 1.5, color: AppColors.green)),
              const SizedBox(height: 24),
              Row(children: [
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: AppColors.red),
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen())),
                    child: Text(t('login').toUpperCase()),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterScreen())),
                    child: Text(t('register').toUpperCase()),
                  ),
                ),
              ]),
              const SizedBox(height: 24),
              // bottom banner (SDG statement)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                decoration: BoxDecoration(color: AppColors.cyan, borderRadius: BorderRadius.circular(40)),
                child: Text(t('sdgNote'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13)),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
