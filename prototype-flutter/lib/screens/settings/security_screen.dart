import 'package:flutter/material.dart';

import '../../../core/design_tokens.dart';
import '../../../state/settings_controller.dart';
import 'widgets/change_password_sheet.dart';
import 'widgets/settings_widgets.dart';

/// Paramètres > Sécurité : protection du compte, mot de passe, sessions.
class SecurityScreen extends StatelessWidget {
  const SecurityScreen({super.key});

  void _changePassword(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(DesignTokens.sheetRadius)),
      ),
      builder: (_) => ChangePasswordSheet(
        onDone: () => ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(const SnackBar(content: Text('Mot de passe mis à jour.'))),
      ),
    );
  }

  void _sessions(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Sessions actives'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Cet appareil · Paris, France'),
            SizedBox(height: 4),
            Text(
              'Connecté à l’instant · navigateur web',
              style: TextStyle(fontSize: 12, color: DesignTokens.inkSecondary),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = SettingsScope.of(context);

    return SettingsPage(
      title: 'Sécurité',
      children: [
        SettingsGroup(
          title: 'Protection',
          children: [
            SettingsSwitchTile(
              icon: Icons.verified_user_outlined,
              title: 'Double authentification',
              subtitle: 'Code de vérification à chaque connexion',
              value: c.twoFactor,
              onChanged: (v) => c.setFlag('twoFactor', v),
              iconColor: DesignTokens.success,
            ),
            SettingsSwitchTile(
              icon: Icons.notification_important_outlined,
              title: 'Alertes de connexion',
              subtitle: 'Prévenir en cas de nouvel appareil',
              value: c.loginAlerts,
              onChanged: (v) => c.setFlag('loginAlerts', v),
            ),
            SettingsSwitchTile(
              icon: Icons.fingerprint,
              title: 'Déverrouillage biométrique',
              subtitle: 'Empreinte ou visage sur cet appareil',
              value: c.biometric,
              onChanged: (v) => c.setFlag('biometric', v),
            ),
            SettingsSwitchTile(
              icon: Icons.save_outlined,
              title: 'Mémoriser la connexion',
              subtitle: 'Rester connecté sur cet appareil',
              value: c.saveLogin,
              onChanged: (v) => c.setFlag('saveLogin', v),
            ),
          ],
        ),
        SettingsGroup(
          title: 'Accès',
          children: [
            SettingsTile(
              icon: Icons.key_outlined,
              title: 'Changer le mot de passe',
              subtitle: 'Dernière modification il y a 3 mois',
              onTap: () => _changePassword(context),
            ),
            SettingsTile(
              icon: Icons.devices_outlined,
              title: 'Sessions actives',
              subtitle: '1 appareil connecté',
              onTap: () => _sessions(context),
            ),
          ],
        ),
      ],
    );
  }
}