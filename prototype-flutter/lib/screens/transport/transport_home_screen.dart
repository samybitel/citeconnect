import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/design_tokens.dart';
import '../../widgets/confirm_loop.dart';

/// Onglet Transport : prochains départs filtrables par ligne, état du réseau
/// et titres de transport achetables (état en mémoire).
class TransportHomeScreen extends StatefulWidget {
  const TransportHomeScreen({super.key, this.firstName = 'Léo'});

  final String firstName;

  @override
  State<TransportHomeScreen> createState() => _TransportHomeScreenState();
}

class _TransportHomeScreenState extends State<TransportHomeScreen> {
  static const _lines = ['Toutes', 'M1', 'M4', 'B42', 'T3'];

  String _line = 'Toutes';
  int _tickets = 2;
  late List<_Departure> _departures = _seed();

  List<_Departure> _seed() {
    final rand = Random();
    return [
      _Departure('M1', 'La Défense', 2 + rand.nextInt(4), 'Quai A'),
      _Departure('M4', 'Porte de Clignancourt', 3 + rand.nextInt(5), 'Quai B'),
      _Departure('B42', 'Gare de Lyon', 5 + rand.nextInt(6), 'Arrêt 3'),
      _Departure('T3', 'Pont du Garigliano', 4 + rand.nextInt(5), 'Quai 1'),
      _Departure('M1', 'Château de Vincennes', 7 + rand.nextInt(6), 'Quai A'),
      _Departure('B42', 'Opéra', 9 + rand.nextInt(7), 'Arrêt 1'),
    ];
  }

  List<_Departure> get _visible =>
      _line == 'Toutes' ? _departures : _departures.where((d) => d.line == _line).toList();

  Color _lineColor(String line) => switch (line) {
        'M1' => DesignTokens.warning,
        'M4' => DesignTokens.danger,
        'B42' => DesignTokens.primary,
        _ => DesignTokens.success,
      };

  @override
  Widget build(BuildContext context) {
    final bool isLight = Theme.of(context).brightness == Brightness.light;

    return ListView(
      padding: const EdgeInsets.fromLTRB(DesignTokens.pageGutter, 8, DesignTokens.pageGutter, 24),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Transport',
                    style: TextStyle(
                      fontSize: DesignTokens.screenTitle,
                      fontWeight: FontWeight.w700,
                      color: isLight ? DesignTokens.ink : const Color(0xFFEAF2FA),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Bonjour ${widget.firstName}, voici votre réseau en direct.',
                    style: const TextStyle(fontSize: 13, color: DesignTokens.inkSecondary),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Actualiser les départs',
              onPressed: () => setState(() => _departures = _seed()),
              icon: const Icon(Icons.refresh, color: DesignTokens.primary),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: DesignTokens.success.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(DesignTokens.iconTileRadius),
            border: Border.all(color: DesignTokens.success.withValues(alpha: 0.35)),
          ),
          child: const Row(
            children: [
              Icon(Icons.check_circle_outline, size: 18, color: DesignTokens.success),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Réseau normal · aucune perturbation signalée.',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: DesignTokens.success),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final l in _lines)
              GestureDetector(
                onTap: () => setState(() => _line = l),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: _line == l ? DesignTokens.primary : DesignTokens.card,
                    borderRadius: BorderRadius.circular(DesignTokens.pillRadius),
                    border: Border.all(color: _line == l ? DesignTokens.primary : DesignTokens.divider),
                  ),
                  child: Text(
                    l,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: _line == l ? Colors.white : DesignTokens.inkSecondary,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        const Text(
          'Prochains départs',
          style: TextStyle(fontSize: DesignTokens.sectionHeading, fontWeight: FontWeight.w700, color: DesignTokens.ink),
        ),
        const SizedBox(height: 10),
        for (final d in _visible) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: DesignTokens.card,
              borderRadius: BorderRadius.circular(DesignTokens.iconTileRadius),
              border: Border.all(color: DesignTokens.cardBorder),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _lineColor(d.line),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    d.line,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.white),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(d.destination, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: DesignTokens.ink)),
                      const SizedBox(height: 2),
                      Text(d.stop, style: const TextStyle(fontSize: 11, color: DesignTokens.inkMuted)),
                    ],
                  ),
                ),
                Text(
                  '${d.minutes} min',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: DesignTokens.primary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(DesignTokens.cardPadding),
          decoration: BoxDecoration(
            gradient: DesignTokens.headerGradient,
            borderRadius: BorderRadius.circular(DesignTokens.cardRadius),
            border: Border.all(color: DesignTokens.sky),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(Icons.confirmation_number_outlined, color: DesignTokens.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Mes titres · $_tickets ticket${_tickets > 1 ? 's' : ''}',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: DesignTokens.ink),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              FilledButton.icon(
                onPressed: () {
                  setState(() => _tickets++);
                  showConfirmLoop(context, message: 'Ticket ajouté à votre compte.');
                },
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Acheter un ticket'),
                style: FilledButton.styleFrom(backgroundColor: DesignTokens.primary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Departure {
  const _Departure(this.line, this.destination, this.minutes, this.stop);
  final String line;
  final String destination;
  final int minutes;
  final String stop;
}