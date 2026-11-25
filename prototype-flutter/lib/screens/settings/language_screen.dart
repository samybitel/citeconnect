import 'package:flutter/material.dart';

import '../../../core/design_tokens.dart';
import '../../../state/settings_controller.dart';
import 'widgets/settings_widgets.dart';

/// Paramètres > Langue : sélection unique, appliquée immédiatement.
class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  static const List<({String code, String label, String native})> _languages = [
    (code: 'fr', label: 'Français', native: 'Français'),
    (code: 'en', label: 'Anglais', native: 'English'),
    (code: 'es', label: 'Espagnol', native: 'Español'),
    (code: 'de', label: 'Allemand', native: 'Deutsch'),
    (code: 'ar', label: 'Arabe', native: 'العربية'),
  ];

  @override
  Widget build(BuildContext context) {
    final c = SettingsScope.of(context);

    return SettingsPage(
      title: 'Langue',
      children: [
        SettingsGroup(
          title: "Langue de l'application",
          children: [
            for (final lang in _languages)
              SettingsTile(
                icon: Icons.translate,
                title: lang.label,
                subtitle: lang.native,
                onTap: () {
                  c.setLanguage(lang.code);
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(SnackBar(content: Text('Langue : ${lang.native}')));
                },
                trailing: c.language == lang.code
                    ? const Icon(Icons.check_circle, color: DesignTokens.primary)
                    : const Icon(Icons.circle_outlined, color: DesignTokens.inkMuted),
              ),
          ],
        ),
      ],
    );
  }
}