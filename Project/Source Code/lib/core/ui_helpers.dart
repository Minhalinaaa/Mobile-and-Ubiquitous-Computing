import 'package:flutter/material.dart';

import '../screens/info_screen.dart';
import 'app_strings.dart';
import 'session.dart';

OverlayEntry? _currentToast;

/// Success / error message shown at the TOP of the screen (auto-hides after 2.5 s).
void showMsg(BuildContext context, String message, {bool error = false}) {
  _currentToast?.remove();
  final entry = OverlayEntry(builder: (_) => _TopToast(message: message, error: error));
  _currentToast = entry;
  Overlay.of(context, rootOverlay: true).insert(entry);
  Future.delayed(const Duration(milliseconds: 2500), () {
    if (_currentToast == entry) {
      entry.remove();
      _currentToast = null;
    }
  });
}

class _TopToast extends StatelessWidget {
  final String message;
  final bool error;
  const _TopToast({required this.message, required this.error});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 250),
          builder: (_, v, child) =>
              Opacity(opacity: v, child: Transform.translate(offset: Offset(0, -24 * (1 - v)), child: child)),
          child: Material(
            color: Colors.transparent,
            child: Container(
              margin: const EdgeInsets.all(12),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: error ? Colors.red.shade700 : Colors.green.shade700,
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [BoxShadow(blurRadius: 8, color: Colors.black26)],
              ),
              child: Row(children: [
                Icon(error ? Icons.error_outline : Icons.check_circle_outline, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(child: Text(message, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600))),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

Future<bool> confirmDialog(BuildContext context, String message) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(AppStrings.t('confirmDelete')),
      content: Text(message),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(AppStrings.t('cancel'))),
        FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(AppStrings.t('delete'))),
      ],
    ),
  );
  return ok == true;
}

void logout(BuildContext context) {
  Session.user = null;
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => const InfoScreen()),
    (_) => false,
  );
}
