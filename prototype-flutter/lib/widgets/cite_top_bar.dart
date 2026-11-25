import 'package:flutter/material.dart';

import '../core/design_tokens.dart';
import 'cite_avatar.dart';

/// Barre supérieure claire : avatar à gauche, « CiteConnect » centré,
/// recherche + engrenage Paramètres à droite.
class CiteTopBar extends StatelessWidget {
  const CiteTopBar({
    super.key,
    required this.initials,
    this.photoAsset,
    this.onSearch,
    this.onSettings,
  });

  final String initials;
  final String? photoAsset;
  final VoidCallback? onSearch;
  final VoidCallback? onSettings;

  static const double _sideSlot = 78;

  @override
  Widget build(BuildContext context) {
    final bool isLight = Theme.of(context).brightness == Brightness.light;
    final Color icon = isLight ? DesignTokens.inkSecondary : DesignTokens.textOnDark;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
      child: Row(
        children: [
          SizedBox(
            width: _sideSlot,
            child: Align(
              alignment: Alignment.centerLeft,
              child: CiteAvatar(initials: initials, photoAsset: photoAsset, size: 36),
            ),
          ),
          Expanded(
            child: Text(
              'CiteConnect',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.2,
                color: isLight ? DesignTokens.ink : const Color(0xFFEAF2FA),
              ),
            ),
          ),
          SizedBox(
            width: _sideSlot,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                _RoundAction(icon: Icons.search, color: icon, onTap: onSearch),
                const SizedBox(width: 6),
                _RoundAction(
                  key: const Key('open-settings'),
                  icon: Icons.settings_outlined,
                  color: icon,
                  onTap: onSettings,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RoundAction extends StatelessWidget {
  const _RoundAction({super.key, required this.icon, required this.color, this.onTap});

  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bool isLight = Theme.of(context).brightness == Brightness.light;
    return Material(
      color: isLight ? DesignTokens.card : DesignTokens.darkCard,
      shape: const CircleBorder(),
      elevation: 0,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: isLight ? DesignTokens.cardBorder : DesignTokens.darkPanel,
            ),
          ),
          child: Icon(icon, size: 18, color: color),
        ),
      ),
    );
  }
}