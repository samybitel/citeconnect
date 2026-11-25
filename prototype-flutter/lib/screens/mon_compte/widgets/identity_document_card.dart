import 'package:flutter/material.dart';

import '../../../core/design_tokens.dart';
import '../../../models/identity_document.dart';
import '../../../widgets/document_art.dart';

/// Vignette d'une pièce d'identité, tappable pour ouvrir son détail / ajout.
class IdentityDocumentCard extends StatelessWidget {
  const IdentityDocumentCard({super.key, required this.document, this.onOpen});

  final IdentityDocument document;
  final VoidCallback? onOpen;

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
          onTap: onOpen,
          borderRadius: BorderRadius.circular(DesignTokens.cardRadius),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(DesignTokens.cardRadius),
              border: Border.all(color: DesignTokens.cardBorder),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DocumentArt(kind: document.kind),
                const SizedBox(height: 10),
                Text(
                  document.title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    height: 1.15,
                    color: isLight ? DesignTokens.ink : const Color(0xFFEAF2FA),
                  ),
                ),
                const SizedBox(height: 4),
                SizedBox(height: 30, child: _StatusLine(document: document, onOpen: onOpen)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusLine extends StatelessWidget {
  const _StatusLine({required this.document, this.onOpen});

  final IdentityDocument document;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    if (document.isVerified) {
      return const Center(
        child: Text(
          'Vérifiée ✓',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: DesignTokens.caption,
            fontWeight: FontWeight.w600,
            color: DesignTokens.success,
          ),
        ),
      );
    }

    return Center(
      child: TextButton(
        onPressed: onOpen,
        style: TextButton.styleFrom(
          foregroundColor: DesignTokens.primary,
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: const Text('Ajouter +', style: TextStyle(fontSize: DesignTokens.caption)),
      ),
    );
  }
}
