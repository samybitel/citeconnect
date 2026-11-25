import 'package:flutter/material.dart';

import '../../../core/design_tokens.dart';
import 'widgets/settings_widgets.dart';

/// Paramètres > Aide & à propos : assistance, signalement, mentions légales.
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  void _dialog(BuildContext context, String title, String body) {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(body, style: const TextStyle(height: 1.5)),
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
    return SettingsPage(
      title: 'Aide & à propos',
      children: [
        SettingsGroup(
          title: 'Assistance',
          children: [
            SettingsTile(
              icon: Icons.help_outline,
              title: "Centre d'aide",
              subtitle: 'Questions fréquentes et guides',
              onTap: () => _dialog(
                context,
                "Centre d'aide",
                'Retrouvez ici les guides pas-à-pas pour vos démarches : '
                    'identité, transport, services publics. Une question ? '
                    'Consultez la FAQ ou contactez un conseiller.',
              ),
            ),
            SettingsTile(
              icon: Icons.flag_outlined,
              title: 'Signaler un problème',
              subtitle: 'Un bug ou un contenu incorrect',
              iconColor: DesignTokens.warning,
              onTap: () => _dialog(
                context,
                'Signaler un problème',
                'Merci de décrire le problème rencontré. Notre équipe '
                    'traitera votre signalement sous 48 h ouvrées.',
              ),
            ),
          ],
        ),
        SettingsGroup(
          title: 'Informations',
          children: [
            SettingsTile(
              icon: Icons.description_outlined,
              title: "Conditions d'utilisation",
              onTap: () => _dialog(
                context,
                "Conditions d'utilisation",
                'CiteConnect est une maquette de démonstration. Les données '
                    'sont fictives et stockées uniquement en mémoire.',
              ),
            ),
            SettingsTile(
              icon: Icons.privacy_tip_outlined,
              title: 'Politique de confidentialité',
              onTap: () => _dialog(
                context,
                'Politique de confidentialité',
                'Aucune donnée personnelle réelle n’est collectée. '
                    'Vos préférences restent locales à cette session.',
              ),
            ),
            SettingsTile(
              icon: Icons.info_outline,
              title: 'À propos de CiteConnect',
              subtitle: 'Version 1.0.0 · démo hackathon',
              onTap: () => _dialog(
                context,
                'À propos',
                'CiteConnect · version 1.0.0\n'
                    'Maquette Flutter du service citoyen unifié.\n'
                    'Design léger, accessible et professionnel.',
              ),
            ),
          ],
        ),
      ],
    );
  }
}