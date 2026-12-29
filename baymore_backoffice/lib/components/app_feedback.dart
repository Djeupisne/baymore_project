import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Retours visuels standardisés pour le back-office : chaque action
/// (enregistrement, suppression, mise à jour de statut…) doit déclencher
/// soit un message de confirmation (SnackBar), soit une boîte de dialogue
/// de confirmation avant exécution.

/// Bandeau de confirmation en bas de l'écran.
void showAppConfirmation(
  BuildContext context, {
  required String message,
  IconData icon = Icons.check_circle_rounded,
  Color color = AppColors.success,
}) {
  if (!context.mounted) return;
  // ScaffoldMessenger.maybeOf : compatible avec toutes les versions de
  // Flutter (le paramètre `rootElement` n'existe que depuis Flutter 3.33+).
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  messenger
    ..clearSnackBars()
    ..showSnackBar(SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.ink,
      duration: const Duration(seconds: 3),
      margin: const EdgeInsets.all(12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      content: Row(children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Text(message,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.white)),
        ),
      ]),
    ));
}

/// Bandeau d'erreur en bas de l'écran.
void showAppError(BuildContext context, String message) {
  showAppConfirmation(
    context,
    message: message,
    icon: Icons.error_outline_rounded,
    color: AppColors.danger,
  );
}

/// Boîte de dialogue de confirmation (actions destructrices ou sensibles).
/// Retourne `true` si l'utilisateur confirme, `false` sinon.
Future<bool> showAppConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Confirmer',
  String cancelLabel = 'Annuler',
  IconData icon = Icons.help_outline_rounded,
  Color color = AppColors.danger,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      icon: Icon(icon, color: color, size: 48),
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(cancelLabel),
        ),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          ),
          icon: const Icon(Icons.check, size: 18),
          label: Text(confirmLabel),
          onPressed: () => Navigator.pop(context, true),
        ),
      ],
    ),
  );
  return result == true;
}
