import 'package:flutter/material.dart';

import '../../../core/design_tokens.dart';
import '../../../state/settings_controller.dart';
import 'widgets/settings_widgets.dart';

/// Paramètres > Apparence : thème (live), taille du texte (live), animations.
class AppearanceScreen extends StatelessWidget {
  const AppearanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = SettingsScope.of(context);

    return SettingsPage(
      title: 'Apparence',
      children: [
        SettingsGroup(
          title: 'Thème',
          children: [
            Padding(
              padding: const EdgeInsets.all(14),
              child: SegmentedButton<AppThemeMode>(
                segments: const [
                  ButtonSegment(
                    value: AppThemeMode.system,
                    label: Text('Système'),
                    icon: Icon(Icons.brightness_auto_outlined),
                  ),
                  ButtonSegment(
                    value: AppThemeMode.light,
                    label: Text('Clair'),
                    icon: Icon(Icons.light_mode_outlined),
                  ),
                  ButtonSegment(
                    value: AppThemeMode.dark,
                    label: Text('Sombre'),
                    icon: Icon(Icons.dark_mode_outlined),
                  ),
                ],
                selected: {c.themeMode},
                onSelectionChanged: (s) => c.setThemeMode(s.first),
                showSelectedIcon: false,
                style: ButtonStyle(
                  shape: WidgetStatePropertyAll(
                    RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
            ),
          ],
        ),
        SettingsGroup(
          title: 'Texte',
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Taille du texte',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                    ),
                  ),
                  Text(
                    '${(c.textScale * 100).round()} %',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: DesignTokens.primary,
                    ),
                  ),
                ],
              ),
            ),
            Slider(
              value: c.textScale,
              min: 0.85,
              max: 1.3,
              divisions: 9,
              label: '${(c.textScale * 100).round()} %',
              onChanged: c.setTextScale,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: Text(
                'Aperçu : vos démarches, plus simples.',
                style: TextStyle(
                  fontSize: 14 * c.textScale,
                  color: DesignTokens.inkSecondary,
                ),
              ),
            ),
          ],
        ),
        SettingsGroup(
          title: 'Confort',
          children: [
            SettingsSwitchTile(
              icon: Icons.motion_photos_off_outlined,
              title: 'Réduire les animations',
              subtitle: 'Transitions plus sobres',
              value: c.reduceMotion,
              onChanged: (v) => c.setFlag('reduceMotion', v),
            ),
          ],
        ),
      ],
    );
  }
}