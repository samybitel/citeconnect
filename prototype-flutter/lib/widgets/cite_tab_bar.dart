import 'package:flutter/material.dart';

import '../core/design_tokens.dart';

/// Les trois espaces de CiteConnect tels que nommés dans les maquettes.
enum CiteTab { transport, servicePublic, monCompte }

/// Barre d'onglets claire et souple : fond blanc, ombre douce vers le haut,
/// pastille bleu clair pour l'entrée active.
class CiteTabBar extends StatelessWidget {
  const CiteTabBar({super.key, required this.active, this.onSelect});

  final CiteTab active;
  final ValueChanged<CiteTab>? onSelect;

  static const List<({CiteTab tab, String label, IconData icon})> _items = [
    (tab: CiteTab.transport, label: 'Transport', icon: Icons.directions_bus_outlined),
    (tab: CiteTab.servicePublic, label: 'Service Publique', icon: Icons.account_balance_outlined),
    (tab: CiteTab.monCompte, label: 'Mon Compte', icon: Icons.person_outline),
  ];

  @override
  Widget build(BuildContext context) {
    final double bottomInset = MediaQuery.paddingOf(context).bottom;
    final bool isLight = Theme.of(context).brightness == Brightness.light;

    return Container(
      decoration: BoxDecoration(
        color: isLight ? DesignTokens.card : DesignTokens.darkCard,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1878E0).withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      padding: const EdgeInsets.only(top: 10, bottom: 8, left: 12, right: 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              for (final item in _items)
                Expanded(
                  child: _TabItem(
                    label: item.label,
                    icon: item.icon,
                    isActive: item.tab == active,
                    onTap: onSelect == null ? null : () => onSelect!(item.tab),
                  ),
                ),
            ],
          ),
          SizedBox(height: bottomInset),
        ],
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  const _TabItem({
    required this.label,
    required this.icon,
    required this.isActive,
    this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isActive;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bool isLight = Theme.of(context).brightness == Brightness.light;
    const Color active = DesignTokens.primary;
    final Color idle = isLight ? DesignTokens.inkMuted : DesignTokens.textOnDark;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(DesignTokens.pillRadius),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
        decoration: BoxDecoration(
          color: isActive
              ? (isLight ? DesignTokens.primarySoft : DesignTokens.darkPanel)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(DesignTokens.pillRadius),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 22, color: isActive ? active : idle),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: DesignTokens.tabLabel,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                color: isActive ? active : idle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}