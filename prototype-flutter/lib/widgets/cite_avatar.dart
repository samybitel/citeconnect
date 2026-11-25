import 'package:flutter/material.dart';

import '../core/design_tokens.dart';

/// Avatar du compte : photo de profil si renseignée, sinon pastille à initiales.
class CiteAvatar extends StatelessWidget {
  const CiteAvatar({
    super.key,
    required this.initials,
    this.photoAsset,
    this.size = 44,
  });

  final String initials;
  final String? photoAsset;
  final double size;

  @override
  Widget build(BuildContext context) {
    final String? photo = photoAsset;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: photo == null ? null : DesignTokens.surface,
        gradient: photo == null
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFEDEDF2), DesignTokens.surface],
              )
            : null,
        border: Border.all(color: DesignTokens.divider),
      ),
      child: photo == null
          ? Center(
              child: Text(
                initials,
                style: TextStyle(
                  fontSize: size * 0.42,
                  fontWeight: FontWeight.w600,
                  color: DesignTokens.ink,
                ),
              ),
            )
          : ClipOval(
              child: Image.asset(
                photo,
                width: size,
                height: size,
                fit: BoxFit.cover,
              ),
            ),
    );
  }
}