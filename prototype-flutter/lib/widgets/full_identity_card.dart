import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/design_tokens.dart';
import '../models/citizen_profile.dart';
import '../models/identity_document.dart';

/// Rendu « image complète » d'une carte nationale d'identité : la photo de
/// l'utilisateur et les données saisies (n°, expiration) composent une carte
/// réaliste, recto et verso, à l'échelle ID-1 (85,6 × 54 mm).
class FullIdentityCard extends StatelessWidget {
  const FullIdentityCard({
    super.key,
    required this.profile,
    required this.document,
    this.showBack = false,
  });

  static const double baseWidth = 340;
  static const double baseHeight = 214;

  final CitizenProfile profile;
  final IdentityDocument document;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: baseWidth,
      height: baseHeight,
      child: showBack ? _Back(profile: profile, document: document) : _Front(profile: profile, document: document),
    );
  }
}

/// Carte mise à l'échelle pour une largeur donnée (aperçu ou plein écran).
class IdentityCardView extends StatelessWidget {
  const IdentityCardView({
    super.key,
    required this.width,
    required this.profile,
    required this.document,
    this.showBack = false,
  });

  final double width;
  final CitizenProfile profile;
  final IdentityDocument document;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: AspectRatio(
        aspectRatio: FullIdentityCard.baseWidth / FullIdentityCard.baseHeight,
        child: FittedBox(
          fit: BoxFit.fill,
          child: FullIdentityCard(profile: profile, document: document, showBack: showBack),
        ),
      ),
    );
  }
}

class _CardShell extends StatelessWidget {
  const _CardShell({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFBFDFF), Color(0xFFE9F2FB), Color(0xFFF4F9FF)],
        ),
        border: Border.all(color: const Color(0xFFC9DCEE)),
        boxShadow: const [
          BoxShadow(color: Color(0x331878E0), blurRadius: 18, offset: Offset(0, 8)),
        ],
      ),
      child: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _GuillochePainter())),
          Positioned(
            right: -30,
            bottom: -40,
            child: Text(
              'RF',
              style: TextStyle(
                fontSize: 120,
                fontWeight: FontWeight.w900,
                color: DesignTokens.primary.withValues(alpha: 0.05),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _Front extends StatelessWidget {
  const _Front({required this.profile, required this.document});

  final CitizenProfile profile;
  final IdentityDocument document;

  @override
  Widget build(BuildContext context) {
    return _CardShell(
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                    decoration: BoxDecoration(
                      gradient: DesignTokens.primaryGradient,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      'RÉPUBLIQUE FRANÇAISE',
                      style: TextStyle(fontSize: 8, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: 0.6),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  'CARTE NATIONALE D’IDENTITÉ',
                  style: TextStyle(fontSize: 7, fontWeight: FontWeight.w700, color: DesignTokens.primaryDeep, letterSpacing: 0.4),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Photo(profile: profile),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(child: _Field(label: 'NOM', value: profile.lastName.toUpperCase())),
                            Expanded(child: _Field(label: 'PRÉNOM(S)', value: profile.firstName)),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Expanded(child: _Field(label: 'SEXE', value: profile.sex)),
                            const Expanded(child: _Field(label: 'NATIONALITÉ', value: 'Française')),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Expanded(child: _Field(label: 'NÉ(E) LE', value: profile.birthDate)),
                            Expanded(child: _Field(label: 'À', value: profile.birthPlace)),
                          ],
                        ),
                        const SizedBox(height: 4),
                        _Field(label: 'N° DE LA CARTE', value: document.number.isEmpty ? '—' : document.number),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Expanded(child: _Field(label: 'DATE D’EXPIRATION', value: document.expiry.isEmpty ? '—' : document.expiry)),
                            Expanded(
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  '${profile.firstName} ${profile.lastName}',
                                  style: const TextStyle(
                                    fontSize: 9,
                                    fontStyle: FontStyle.italic,
                                    color: DesignTokens.inkSecondary,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            _Mrz(profile: profile, document: document),
          ],
        ),
      ),
    );
  }
}

class _Back extends StatelessWidget {
  const _Back({required this.profile, required this.document});

  final CitizenProfile profile;
  final IdentityDocument document;

  @override
  Widget build(BuildContext context) {
    return _CardShell(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'RÉPUBLIQUE FRANÇAISE · CARTE NATIONALE D’IDENTITÉ',
              style: TextStyle(fontSize: 7, fontWeight: FontWeight.w800, color: DesignTokens.primaryDeep, letterSpacing: 0.4),
            ),
            const SizedBox(height: 10),
            _Field(label: 'ADRESSE', value: profile.postalAddress),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(child: _Field(label: 'TAILLE', value: profile.height)),
                Expanded(child: _Field(label: 'DÉLIVRÉE LE', value: _issueDate(document.expiry))),
              ],
            ),
            const SizedBox(height: 6),
            const _Field(label: 'AUTORITÉ DE DÉLIVRANCE', value: 'Préfecture de Paris'),
            const Spacer(),
            Row(
              children: [
                CustomPaint(size: const Size(44, 44), painter: _QrPainter()),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Puce électronique sans contact · données biométriques '
                    'sécurisées. En cas de perte, déclarez-la en ligne.',
                    style: TextStyle(fontSize: 6.5, height: 1.4, color: DesignTokens.inkSecondary),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static String _issueDate(String expiry) {
    final parts = expiry.split('/');
    if (parts.length == 3) {
      final year = int.tryParse(parts[2]);
      if (year != null) return '${parts[0]}/${parts[1]}/${year - 10}';
    }
    return '12/03/2021';
  }
}

class _Photo extends StatelessWidget {
  const _Photo({required this.profile});

  final CitizenProfile profile;

  @override
  Widget build(BuildContext context) {
    final photo = profile.photoAsset;
    return Container(
      width: 72,
      height: 92,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFC9DCEE)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: photo == null
            ? Container(
                color: DesignTokens.primarySoft,
                alignment: Alignment.center,
                child: Text(
                  profile.initials,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: DesignTokens.primary),
                ),
              )
            : Image.asset(photo, fit: BoxFit.cover),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 5.5, fontWeight: FontWeight.w700, letterSpacing: 0.4, color: DesignTokens.inkMuted),
        ),
        const SizedBox(height: 1),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 8.5, fontWeight: FontWeight.w700, color: DesignTokens.ink),
        ),
      ],
    );
  }
}

class _Mrz extends StatelessWidget {
  const _Mrz({required this.profile, required this.document});

  final CitizenProfile profile;
  final IdentityDocument document;

  @override
  Widget build(BuildContext context) {
    final String line =
        'IDFRA${profile.lastName.toUpperCase()}${profile.firstName.toUpperCase()}${document.number}'
            .replaceAll(' ', '')
            .padRight(30, '<')
            .substring(0, 30);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        '$line\n${'<' * 30}',
        style: const TextStyle(fontSize: 6, fontFamily: 'monospace', letterSpacing: 1, color: DesignTokens.inkSecondary),
      ),
    );
  }
}

/// Motif guilloché discret, comme les fonds de sécurité des titres officiels.
class _GuillochePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5
      ..color = DesignTokens.primary.withValues(alpha: 0.06);
    for (var row = 0; row < 7; row++) {
      final path = Path();
      final baseY = size.height * (row + 0.5) / 7;
      for (double x = 0; x <= size.width; x += 4) {
        final y = baseY + math.sin(x / 14 + row) * 5;
        x == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Faux QR code décoratif pour le verso.
class _QrPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = DesignTokens.ink;
    const cells = 11;
    final cell = size.width / cells;
    final rand = math.Random(7);
    for (var r = 0; r < cells; r++) {
      for (var c = 0; c < cells; c++) {
        final bool finder = (r < 3 && c < 3) || (r < 3 && c > cells - 4) || (r > cells - 4 && c < 3);
        if (finder || rand.nextBool()) {
          canvas.drawRect(Rect.fromLTWH(c * cell, r * cell, cell - 0.6, cell - 0.6), paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}