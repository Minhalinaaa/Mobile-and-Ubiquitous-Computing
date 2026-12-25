import 'package:flutter/material.dart';

import 'app_theme.dart';

/// Soft coloured circles + stars behind every screen (the "blob" background).
class BlobBackground extends StatelessWidget {
  const BlobBackground({super.key});

  Widget _circle(double size, Color c) =>
      Container(width: size, height: size, decoration: BoxDecoration(color: c, shape: BoxShape.circle));

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(clipBehavior: Clip.hardEdge, children: [
        Positioned(top: 60, right: -90, child: _circle(220, AppColors.mint)),
        Positioned(bottom: -70, left: -80, child: _circle(260, AppColors.lightGreen.withAlpha(60))),
        Positioned(bottom: 140, right: -50, child: _circle(120, AppColors.lilac.withAlpha(50))),
        const Positioned(top: 130, left: 22, child: Icon(Icons.star_rounded, color: AppColors.yellow, size: 26)),
        const Positioned(top: 300, right: 26, child: Icon(Icons.star_rounded, color: AppColors.magenta, size: 20)),
        const Positioned(bottom: 90, left: 40, child: Icon(Icons.star_rounded, color: AppColors.cyan, size: 22)),
      ]),
    );
  }
}

/// Wrap a screen body in this: adds the background and keeps the content phone-width on wide (web) screens.
class AppPage extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  const AppPage({super.key, required this.child, this.maxWidth = 520});

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      const Positioned.fill(child: BlobBackground()),
      Center(child: ConstrainedBox(constraints: BoxConstraints(maxWidth: maxWidth), child: child)),
    ]);
  }
}

/// Big round coloured icon (used as a simple illustration).
class HeroBadge extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;
  const HeroBadge({super.key, required this.icon, required this.color, this.size = 84});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [BoxShadow(color: color.withAlpha(90), blurRadius: 16, offset: const Offset(0, 6))],
      ),
      child: Icon(icon, color: Colors.white, size: size * 0.52),
    );
  }
}

/// Coloured rounded stat tile: icon + big number + label.
class StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  const StatCard({super.key, required this.icon, required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(24)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: Colors.white),
        const SizedBox(height: 8),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(value,
              style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900)),
        ),
        Text(label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
      ]),
    );
  }
}

/// Section heading with a small coloured bar.
class SectionTitle extends StatelessWidget {
  final String text;
  final Color color;
  const SectionTitle(this.text, {super.key, this.color = AppColors.purple});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
      child: Row(children: [
        Container(width: 6, height: 22, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4))),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900))),
      ]),
    );
  }
}
