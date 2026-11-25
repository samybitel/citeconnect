import 'package:flutter/material.dart';

import '../../core/design_tokens.dart';
import '../../state/auth_controller.dart';
import 'account_settings_screen.dart';
import 'appearance_screen.dart';
import 'help_screen.dart';
import 'language_screen.dart';
import 'notifications_screen.dart';
import 'privacy_screen.dart';
import 'security_screen.dart';
import 'widgets/settings_widgets.dart';

typedef _Entry = ({
  IconData icon,
  String title,
  String subtitle,
  String keywords,
  Color? color,
  WidgetBuilder builder,
});

/// Espace Paramètres complet, à la manière d'Instagram : recherche live,
/// sections groupées et zone sensible en bas.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _query = TextEditingController();

  static final List<_Entry> _entries = [
    (
      icon: Icons.manage_accounts_outlined,
      title: 'Votre compte',
      subtitle: 'Coordonnées, mot de passe, infos',
      keywords: 'compte email telephone mot de passe profil coordonnees',
      color: null,
      builder: (_) => const AccountSettingsScreen(),
    ),
    (
      icon: Icons.notifications_outlined,
      title: 'Notifications',
      subtitle: 'Push, e-mail, SMS, rappels',
      keywords: 'notifications push email sms rappels alertes',
      color: null,
      builder: (_) => const NotificationsScreen(),
    ),
    (
      icon: Icons.lock_outline,
      title: 'Confidentialité',
      subtitle: 'Profil privé, découverte, données',
      keywords: 'confidentialite prive visible recherche donnees',
      color: null,
      builder: (_) => const PrivacyScreen(),
    ),
    (
      icon: Icons.shield_outlined,
      title: 'Sécurité',
      subtitle: '2FA, alertes, sessions, mot de passe',
      keywords: 'securite authentification connexion sessions mot de passe',
      color: DesignTokens.success,
      builder: (_) => const SecurityScreen(),
    ),
    (
      icon: Icons.palette_outlined,
      title: 'Apparence',
      subtitle: 'Thème, taille du texte, animations',
      keywords: 'apparence theme sombre clair texte taille animations',
      color: null,
      builder: (_) => const AppearanceScreen(),
    ),
    (
      icon: Icons.translate,
      title: 'Langue',
      subtitle: 'Français, English, Español…',
      keywords: 'langue language francais english espagnol',
      color: null,
      builder: (_) => const LanguageScreen(),
    ),
    (
      icon: Icons.help_outline,
      title: 'Aide & à propos',
      subtitle: 'Centre d’aide, signalement, version',
      keywords: 'aide apropos version signaler conditions confidentialite',
      color: null,
      builder: (_) => const HelpScreen(),
    ),
  ];

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _open(_Entry entry) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: entry.builder));
  }

  void _confirmLogout() {
    final AuthController auth = AuthScope.of(context);
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Se déconnecter ?'),
        content: const Text('Vous devrez vous reconnecter pour accéder à vos démarches.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(context).pop();
              auth.signOut();
            },
            child: const Text('Déconnexion'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete() {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Supprimer le compte ?'),
        content: const Text(
          'Cette action est définitive dans la version réelle. '
          'Dans cette démo, aucune donnée n’est supprimée.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Annuler'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: DesignTokens.danger),
            onPressed: () {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(const SnackBar(content: Text('Suppression simulée (démo).')));
            },
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String q = _query.text.trim().toLowerCase();
    final bool searching = q.isNotEmpty;
    final List<_Entry> results = searching
        ? _entries
            .where((e) =>
                '${e.title} ${e.subtitle} ${e.keywords}'.toLowerCase().contains(q))
            .toList()
        : const [];

    return SettingsPage(
      title: 'Paramètres',
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: DesignTokens.gapSection),
          child: TextField(
            key: const Key('settings-search'),
            controller: _query,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Rechercher dans les paramètres',
              prefixIcon: const Icon(Icons.search, color: DesignTokens.inkMuted),
              suffixIcon: searching
                  ? IconButton(
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: () {
                        _query.clear();
                        setState(() {});
                      },
                    )
                  : null,
            ),
          ),
        ),
        if (searching)
          SettingsGroup(
            title: 'Résultats',
            children: [
              if (results.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'Aucun paramètre ne correspond.',
                    style: TextStyle(color: DesignTokens.inkSecondary),
                  ),
                )
              else
                for (final e in results)
                  SettingsTile(
                    icon: e.icon,
                    iconColor: e.color,
                    title: e.title,
                    subtitle: e.subtitle,
                    onTap: () => _open(e),
                  ),
            ],
          )
        else ...[
          SettingsGroup(
            title: 'Votre compte',
            children: [
              for (final e in _entries.sublist(0, 4))
                SettingsTile(
                  icon: e.icon,
                  iconColor: e.color,
                  title: e.title,
                  subtitle: e.subtitle,
                  onTap: () => _open(e),
                ),
            ],
          ),
          SettingsGroup(
            title: 'Préférences',
            children: [
              for (final e in _entries.sublist(4, 6))
                SettingsTile(
                  icon: e.icon,
                  iconColor: e.color,
                  title: e.title,
                  subtitle: e.subtitle,
                  onTap: () => _open(e),
                ),
            ],
          ),
          SettingsGroup(
            title: 'Assistance',
            children: [
              SettingsTile(
                icon: _entries[6].icon,
                title: _entries[6].title,
                subtitle: _entries[6].subtitle,
                onTap: () => _open(_entries[6]),
              ),
            ],
          ),
          SettingsGroup(
            title: 'Zone sensible',
            children: [
              SettingsTile(
                icon: Icons.logout,
                title: 'Déconnexion',
                danger: true,
                iconColor: DesignTokens.danger,
                onTap: _confirmLogout,
              ),
              SettingsTile(
                icon: Icons.delete_forever_outlined,
                title: 'Supprimer le compte',
                danger: true,
                iconColor: DesignTokens.danger,
                onTap: _confirmDelete,
              ),
            ],
          ),
        ],
      ],
    );
  }
}