import 'package:flutter/material.dart';

import '../core/design_tokens.dart';

/// Carte blanche « icône + libellé + valeur » des informations personnelles.
/// Icône sur pastille bleu clair, ombre douce, angles arrondis ; tappable.
class InfoTile extends StatelessWidget {
  const InfoTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bool isLight = Theme.of(context).brightness == Brightness.light;

    return Container(
      decoration: BoxDecoration(
        color: isLight ? DesignTokens.card : DesignTokens.darkCard,
        borderRadius: BorderRadius.circular(DesignTokens.cardRadius),
        boxShadow: isLight ? DesignTokens.softShadow : null,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(DesignTokens.cardRadius),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(DesignTokens.cardRadius),
          child: Padding(
            padding: const EdgeInsets.all(DesignTokens.cardPadding),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    gradient: DesignTokens.headerGradient,
                    borderRadius: BorderRadius.circular(DesignTokens.iconTileRadius),
                    border: Border.all(color: DesignTokens.sky),
                  ),
                  child: Icon(icon, size: 20, color: DesignTokens.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: DesignTokens.tileLabel,
                          color: isLight
                              ? DesignTokens.inkSecondary
                              : DesignTokens.textOnDark,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        value,
                        style: TextStyle(
                          fontSize: DesignTokens.tileValue,
                          fontWeight: FontWeight.w600,
                          color: isLight ? DesignTokens.ink : const Color(0xFFEAF2FA),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: isLight ? DesignTokens.primarySoft : DesignTokens.darkPanel,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.edit_outlined,
                    size: 15,
                    color: DesignTokens.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}