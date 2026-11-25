import 'package:flutter/material.dart';

import '../core/design_tokens.dart';
import '../models/identity_document.dart';

/// Illustration locale d'une pièce : CNI (bandeau « République Française »)
/// ou passeport (couverture bordeaux + emblème doré). Aucune image réseau.
class DocumentArt extends StatelessWidget {
  const DocumentArt({super.key, required this.kind, this.height = 76});

  final IdentityDocumentKind kind;
  final double height;

  @override
  Widget build(BuildContext context) {
    final bool isPassport = kind == IdentityDocumentKind.passport;

    return Container(
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isPassport
              ? const [Color(0xFF8E3244), Color(0xFF5E1E2B)]
              : const [Color(0xFFE3EFFB), Color(0xFFC9DFF5)],
        ),
      ),
      child: isPassport ? const _PassportEmblem() : const _NationalIdCardArt(),
    );
  }
}

class _NationalIdCardArt extends StatelessWidget {
  const _NationalIdCardArt();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          height: 13,
          color: DesignTokens.primary,
          alignment: Alignment.center,
          child: const Text(
            'RÉPUBLIQUE FRANÇAISE',
            style: TextStyle(fontSize: 6, fontWeight: FontWeight.w700, color: Colors.white),
          ),
        ),
        const SizedBox(height: 6),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 22,
                  height: 30,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(3),
                    border: Border.all(color: DesignTokens.divider),
                  ),
                  child: const Icon(Icons.person, size: 15, color: DesignTokens.inkMuted),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    children: [
                      for (var line = 0; line < 4; line++)
                        Container(
                          height: 3,
                          margin: const EdgeInsets.only(bottom: 4),
                          decoration: BoxDecoration(
                            color: DesignTokens.divider,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _PassportEmblem extends StatelessWidget {
  const _PassportEmblem();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFFD8B26A), width: 1.5),
        ),
        child: const Center(
          child: Icon(Icons.emoji_events, size: 16, color: Color(0xFFD8B26A)),
        ),
      ),
    );
  }
}
