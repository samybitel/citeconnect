import 'package:flutter/material.dart';

import '../../../state/settings_controller.dart';
import 'widgets/settings_widgets.dart';

/// Paramètres > Notifications : canaux et contenus, interrupteurs live.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = SettingsScope.of(context);

    return SettingsPage(
      title: 'Notifications',
      children: [
        SettingsGroup(
          title: 'Canaux',
          children: [
            SettingsSwitchTile(
              icon: Icons.notifications_active_outlined,
              title: 'Notifications push',
              subtitle: 'Alertes en temps réel sur cet appareil',
              value: c.notifPush,
              onChanged: (v) => c.setFlag('notifPush', v),
            ),
            SettingsSwitchTile(
              icon: Icons.mail_outline,
              title: 'E-mail',
              subtitle: 'Résumés et confirmations par e-mail',
              value: c.notifEmail,
              onChanged: (v) => c.setFlag('notifEmail', v),
            ),
            SettingsSwitchTile(
              icon: Icons.sms_outlined,
              title: 'SMS',
              subtitle: 'Messages texte pour les urgences',
              value: c.notifSms,
              onChanged: (v) => c.setFlag('notifSms', v),
            ),
          ],
        ),
        SettingsGroup(
          title: 'Contenus',
          children: [
            SettingsSwitchTile(
              icon: Icons.event_available_outlined,
              title: 'Rappels de démarches',
              subtitle: 'Échéances de vos documents et rendez-vous',
              value: c.notifReminders,
              onChanged: (v) => c.setFlag('notifReminders', v),
            ),
            SettingsSwitchTile(
              icon: Icons.campaign_outlined,
              title: 'Actualités du service',
              subtitle: 'Nouveautés et améliorations de CiteConnect',
              value: c.notifNewsletter,
              onChanged: (v) => c.setFlag('notifNewsletter', v),
            ),
          ],
        ),
      ],
    );
  }
}