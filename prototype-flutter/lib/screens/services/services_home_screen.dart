import 'package:flutter/material.dart';

import '../../core/design_tokens.dart';
import '../../widgets/confirm_loop.dart';
import '../../widgets/sheet_scaffold.dart';

/// Onglet Service Publique : démarches filtrables / recherchables, détail en
/// sheet, suivi et création de démarche (état en mémoire).
class ServicesHomeScreen extends StatefulWidget {
  const ServicesHomeScreen({super.key});

  @override
  State<ServicesHomeScreen> createState() => _ServicesHomeScreenState();
}

class _ServicesHomeScreenState extends State<ServicesHomeScreen> {
  final TextEditingController _search = TextEditingController();
  String _filter = 'Tous';

  final List<_Demarche> _items = [
    _Demarche('Renouvellement CNI', 'En cours', 'Mairie du 1er arr.', [
      'Pré-demande en ligne validée',
      'Rendez-vous biométrie le 18/11',
      'Retrait en mairie sous 3 semaines',
    ]),
    _Demarche('Changement d’adresse', 'Terminé', 'Service en ligne', [
      'Adresse mise à jour sur le compte',
      'Carte grise notificée',
      'Attestation disponible',
    ]),
    _Demarche('Carte de transport adaptée', 'En cours', 'CiteConnect Mobilités', [
      'Dossier médical transmis',
      'Instruction sous 10 jours',
      'Carte envoyée à domicile',
    ]),
    _Demarche('Inscription listes électorales', 'Terminé', 'Mairie du 1er arr.', [
      'Justificatifs vérifiés',
      'Inscription confirmée',
      'Carte électorale reçue',
    ]),
  ];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<_Demarche> get _visible {
    final q = _search.text.trim().toLowerCase();
    return _items.where((d) {
      final matchFilter = _filter == 'Tous' || d.status == _filter;
      final matchQuery = q.isEmpty || d.title.toLowerCase().contains(q);
      return matchFilter && matchQuery;
    }).toList();
  }

  void _openDetail(_Demarche d) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(DesignTokens.sheetRadius)),
      ),
      builder: (sheetContext) => SheetScaffold(
        title: d.title,
        subtitle: '${d.status} · ${d.office}',
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, step) in d.steps.indexed) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: DesignTokens.primarySoft,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${i + 1}',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: DesignTokens.primary),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Text(step, style: const TextStyle(fontSize: 13, color: DesignTokens.ink)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
            ],
            const SizedBox(height: 6),
            if (d.status == 'En cours')
              FilledButton(
                onPressed: () {
                  setState(() => d.status = 'Terminé');
                  Navigator.of(sheetContext).pop();
                  showConfirmLoop(context, message: '${d.title} terminée.');
                },
                style: FilledButton.styleFrom(backgroundColor: DesignTokens.success),
                child: const Text('Marquer terminée'),
              )
            else
              FilledButton(
                onPressed: () => Navigator.of(sheetContext).pop(),
                style: FilledButton.styleFrom(backgroundColor: DesignTokens.primary),
                child: const Text('Fermer'),
              ),
          ],
        ),
      ),
    );
  }

  void _create() {
    final controller = TextEditingController();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(DesignTokens.sheetRadius)),
      ),
      builder: (sheetContext) => SheetScaffold(
        title: 'Nouvelle démarche',
        subtitle: 'Ajoutez une démarche à suivre.',
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SheetTextField(controller: controller, label: 'Intitulé de la démarche', autofocus: true),
            const SizedBox(height: 16),
            SheetActions(
              onCancel: () => Navigator.of(sheetContext).pop(),
              onConfirm: () {
                final title = controller.text.trim();
                if (title.isEmpty) return;
                setState(() {
                  _items.insert(
                    0,
                    _Demarche(title, 'En cours', 'À définir', ['Dossier créé', 'En attente d’instruction']),
                  );
                });
                Navigator.of(sheetContext).pop();
                showConfirmLoop(context, message: 'Démarche créée.');
              },
              confirmLabel: 'Créer',
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isLight = Theme.of(context).brightness == Brightness.light;

    return ListView(
      padding: const EdgeInsets.fromLTRB(DesignTokens.pageGutter, 8, DesignTokens.pageGutter, 24),
      children: [
        Text(
          'Service Publique',
          style: TextStyle(
            fontSize: DesignTokens.screenTitle,
            fontWeight: FontWeight.w700,
            color: isLight ? DesignTokens.ink : const Color(0xFFEAF2FA),
          ),
        ),
        const SizedBox(height: 2),
        const Text(
          'Vos démarches administratives, au même endroit.',
          style: TextStyle(fontSize: 13, color: DesignTokens.inkSecondary),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _search,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'Rechercher une démarche',
            prefixIcon: const Icon(Icons.search, size: 20),
            filled: true,
            fillColor: DesignTokens.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(DesignTokens.cardRadius),
              borderSide: const BorderSide(color: DesignTokens.divider),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(DesignTokens.cardRadius),
              borderSide: const BorderSide(color: DesignTokens.divider),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final f in ['Tous', 'En cours', 'Terminé'])
              GestureDetector(
                onTap: () => setState(() => _filter = f),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: _filter == f ? DesignTokens.primary : DesignTokens.card,
                    borderRadius: BorderRadius.circular(DesignTokens.pillRadius),
                    border: Border.all(color: _filter == f ? DesignTokens.primary : DesignTokens.divider),
                  ),
                  child: Text(
                    f,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: _filter == f ? Colors.white : DesignTokens.inkSecondary,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        for (final d in _visible) ...[
          GestureDetector(
            onTap: () => _openDetail(d),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: DesignTokens.card,
                borderRadius: BorderRadius.circular(DesignTokens.iconTileRadius),
                border: Border.all(color: DesignTokens.cardBorder),
              ),
              child: Row(
                children: [
                  Icon(
                    d.status == 'Terminé' ? Icons.task_alt : Icons.pending_outlined,
                    color: d.status == 'Terminé' ? DesignTokens.success : DesignTokens.warning,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(d.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: DesignTokens.ink)),
                        const SizedBox(height: 2),
                        Text(d.office, style: const TextStyle(fontSize: 11, color: DesignTokens.inkMuted)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: (d.status == 'Terminé' ? DesignTokens.success : DesignTokens.warning)
                          .withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(DesignTokens.pillRadius),
                    ),
                    child: Text(
                      d.status,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: d.status == 'Terminé' ? DesignTokens.success : DesignTokens.warning,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
        if (_visible.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: Text(
                'Aucune démarche ne correspond.',
                style: TextStyle(fontSize: 13, color: DesignTokens.inkMuted),
              ),
            ),
          ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _create,
          icon: const Icon(Icons.add, size: 18),
          label: const Text('Nouvelle démarche'),
          style: OutlinedButton.styleFrom(
            foregroundColor: DesignTokens.primary,
            side: const BorderSide(color: DesignTokens.sky),
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
      ],
    );
  }
}

class _Demarche {
  _Demarche(this.title, this.status, this.office, this.steps);
  final String title;
  String status;
  final String office;
  final List<String> steps;
}