import 'package:flutter/material.dart';

import '../../../core/design_tokens.dart';
import '../../../models/citizen_profile.dart';
import '../../../widgets/cite_avatar.dart';

/// En-tête du compte : avatar + accroche « Léo, 31 ans ».
/// L'avatar (badge caméra) ouvre le sélecteur de photo ; le reste de la ligne
/// ouvre l'édition groupée prénom / nom / âge.
class ProfileSummary extends StatelessWidget {
  const ProfileSummary({
    super.key,
    required this.profile,
    this.onEdit,
    this.onEditPhoto,
  });

  final CitizenProfile profile;
  final VoidCallback? onEdit;
  final VoidCallback? onEditPhoto;

  @override
  Widget build(BuildContext context) {
    final bool isLight = Theme.of(context).brightness == Brightness.light;

    return Container(
      decoration: BoxDecoration(
        gradient: DesignTokens.headerGradient,
        borderRadius: BorderRadius.circular(DesignTokens.cardRadius),
        border: Border.all(color: DesignTokens.sky),
        boxShadow: isLight ? DesignTokens.softShadow : null,
      ),
      padding: const EdgeInsets.all(DesignTokens.cardPadding),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(DesignTokens.cardRadius),
        child: InkWell(
          onTap: onEdit,
          borderRadius: BorderRadius.circular(DesignTokens.cardRadius),
          child: Row(
            children: [
              GestureDetector(
                key: const Key('edit-photo'),
                onTap: onEditPhoto,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    CiteAvatar(
                      initials: profile.initials,
                      photoAsset: profile.photoAsset,
                      size: 56,
                    ),
                    Positioned(
                      right: -2,
                      bottom: -2,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          gradient: DesignTokens.primaryGradient,
                          shape: BoxShape.circle,
                          border: Border.all(color: DesignTokens.card, width: 2),
                        ),
                        child: const Icon(
                          Icons.photo_camera,
                          size: 12,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  profile.headline,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w700,
                    color: DesignTokens.ink,
                  ),
                ),
              ),
              Container(
                width: 30,
                height: 30,
                decoration: const BoxDecoration(
                  color: DesignTokens.primarySoft,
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
    );
  }
}