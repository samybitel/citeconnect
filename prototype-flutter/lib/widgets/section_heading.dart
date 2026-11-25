import 'package:flutter/material.dart';

import '../core/design_tokens.dart';

/// Titre de section (« Informations Personnelles », « Documents d'Identité Officiels »).
class SectionHeading extends StatelessWidget {
  const SectionHeading(this.text, {super.key, this.topPadding = DesignTokens.gapSection});

  final String text;
  final double topPadding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: topPadding, bottom: 10),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: DesignTokens.sectionHeading,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.2,
          color: DesignTokens.inkSecondary,
        ),
      ),
    );
  }
}
