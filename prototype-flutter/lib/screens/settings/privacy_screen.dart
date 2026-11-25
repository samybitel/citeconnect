import 'package:flutter/material.dart';

import '../../../state/settings_controller.dart';
import 'widgets/settings_widgets.dart';

/// Paramètres > Confidentialité : visibilité, découverte, partage de données.
class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = SettingsScope.of(context);

    return SettingsPage(
      title: 'Confidentialité',
      children: [
        SettingsGroup(
          title: 'Profil',
          children: [
            SettingsSwitchTile(
              icon: Icons.lock_outline,
              title: 'Profil privé',
              subtitle: 'Seules vos démarches visibles par vous',
              value: c.privateProfile,
              onChanged: (v) => c.setFlag('privateProfile', v),
            ),
            SettingsSwitchTile(
              icon: Icons.visibility_outlined,
              title: "Statut d'activité",
              subtitle: 'Afficher quand vous êtes connecté',
              value: c.activityStatus,
              onChanged: (v) => c.setFlag('activityStatus', v),
            ),
          ],
        ),
        SettingsGroup(
          title: 'Découverte',
          children: [
            SettingsSwitchTile(
              icon: Icons.alternate_email,
              title: 'Recherche par e-mail',
              subtitle: 'Vous retrouver via votre adresse e-mail',
              value: c.searchableEmail,
              onChanged: (v) => c.setFlag('searchableEmail', v),
            ),
            SettingsSwitchTile(
              icon: Icons.phone_outlined,
              title: 'Recherche par téléphone',
              subtitle: 'Vous retrouver via votre numéro',
              value: c.searchablePhone,
              onChanged: (v) => c.setFlag('searchablePhone', v),
            ),
          ],
        ),
        SettingsGroup(
          title: 'Données',
          children: [
            SettingsSwitchTile(
              icon: Icons.insights_outlined,
              title: "Partage de données d'usage",
              subtitle: 'Aider à améliorer le service (anonyme)',
              value: c.dataSharing,
              onChanged: (v) => c.setFlag('dataSharing', v),
            ),
          ],
        ),
      ],
    );
  }
}