import 'package:flutter/material.dart';

import '../../../core/design_tokens.dart';

/// Ossature d'un sous-écran de Paramètres : app bar claire + liste aérée.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          DesignTokens.pageGutter,
          8,
          DesignTokens.pageGutter,
          32,
        ),
        children: children,
      ),
    );
  }
}

/// Groupe de tuiles dans une carte blanche arrondie, avec libellé de section.
class SettingsGroup extends StatelessWidget {
  const SettingsGroup({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final bool isLight = Theme.of(context).brightness == Brightness.light;

    return Padding(
      padding: const EdgeInsets.only(bottom: DesignTokens.gapSection),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 6, bottom: 8),
            child: Text(
              title.toUpperCase(),
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                color: DesignTokens.inkMuted,
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: isLight ? DesignTokens.card : DesignTokens.darkCard,
              borderRadius: BorderRadius.circular(DesignTokens.cardRadius),
              boxShadow: isLight ? DesignTokens.softShadow : null,
            ),
            child: Column(
              children: [
                for (final (index, child) in children.indexed) ...[
                  if (index > 0)
                    Divider(
                      height: 1,
                      indent: 64,
                      endIndent: 16,
                      color: isLight ? DesignTokens.divider : DesignTokens.darkPanel,
                    ),
                  child,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Pastille d'icône bleu clair réutilisée par toutes les tuiles.
class SettingsIcon extends StatelessWidget {
  const SettingsIcon({super.key, required this.icon, this.color, this.gradient});

  final IconData icon;
  final Color? color;
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    final bool isLight = Theme.of(context).brightness == Brightness.light;
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        gradient: gradient ??
            (isLight ? DesignTokens.headerGradient : null),
        color: gradient == null && !isLight ? DesignTokens.darkPanel : null,
        borderRadius: BorderRadius.circular(12),
        border: gradient == null && isLight
            ? Border.all(color: DesignTokens.sky)
            : null,
      ),
      child: Icon(icon, size: 19, color: color ?? DesignTokens.primary),
    );
  }
}

/// Tuile de navigation / action : icône, titre, sous-titre, chevron ou trailing.
class SettingsTile extends StatelessWidget {
  const SettingsTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.iconColor,
    this.gradient,
    this.danger = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? iconColor;
  final Gradient? gradient;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final bool isLight = Theme.of(context).brightness == Brightness.light;
    final Color titleColor = danger
        ? DesignTokens.danger
        : (isLight ? DesignTokens.ink : const Color(0xFFEAF2FA));

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(DesignTokens.cardRadius),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            SettingsIcon(icon: icon, color: iconColor, gradient: gradient),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: titleColor,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: TextStyle(
                        fontSize: 12,
                        color: isLight
                            ? DesignTokens.inkSecondary
                            : DesignTokens.textOnDark,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            trailing ??
                (onTap != null
                    ? const Icon(Icons.chevron_right, color: DesignTokens.inkMuted)
                    : const SizedBox.shrink()),
          ],
        ),
      ),
    );
  }
}

/// Tuile avec interrupteur, branchée sur le [SettingsController] via une clé.
class SettingsSwitchTile extends StatelessWidget {
  const SettingsSwitchTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
    this.iconColor,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return SettingsTile(
      icon: icon,
      iconColor: iconColor,
      title: title,
      subtitle: subtitle,
      trailing: Switch(value: value, onChanged: onChanged),
      onTap: () => onChanged(!value),
    );
  }
}