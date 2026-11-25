import 'package:flutter/material.dart';

import '../../../core/design_tokens.dart';
import '../../../models/citizen_profile.dart';
import '../../../models/identity_document.dart';
import '../../../widgets/document_art.dart';
import '../../../widgets/full_identity_card.dart';
import '../../../widgets/sheet_scaffold.dart';

/// Accès à une pièce : formulaire de saisie, puis — dès que les données sont
/// enregistrées — l'image complète de la carte avec la photo de l'utilisateur.
class DocumentSheet extends StatefulWidget {
  const DocumentSheet({
    super.key,
    required this.profile,
    required this.document,
    this.onSave,
  });

  final CitizenProfile profile;
  final IdentityDocument document;

  /// Persiste le n° et l'expiration (ajout ou modification) côté écran.
  final void Function(String number, String expiry)? onSave;

  @override
  State<DocumentSheet> createState() => _DocumentSheetState();
}

class _DocumentSheetState extends State<DocumentSheet> {
  late IdentityDocument _document = widget.document;
  late bool _editing = !widget.document.isVerified;
  bool _showBack = false;

  late final TextEditingController _number =
      TextEditingController(text: widget.document.number);
  late final TextEditingController _expiry =
      TextEditingController(text: widget.document.expiry);

  @override
  void initState() {
    super.initState();
    _number.addListener(_refresh);
    _expiry.addListener(_refresh);
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    _number.removeListener(_refresh);
    _expiry.removeListener(_refresh);
    _number.dispose();
    _expiry.dispose();
    super.dispose();
  }

  bool get _isValid =>
      _number.text.trim().isNotEmpty && _expiry.text.trim().isNotEmpty;

  bool get _isCni => _document.kind == IdentityDocumentKind.nationalIdCard;

  void _save() {
    final number = _number.text.trim();
    final expiry = _expiry.text.trim();
    setState(() {
      _document = _document.copyWith(
        status: IdentityDocumentStatus.verified,
        number: number,
        expiry: expiry,
      );
      _editing = false;
      _showBack = false;
    });
    widget.onSave?.call(number, expiry);
    // La CNI reste ouverte pour révéler l'image complète ; les autres pièces
    // se referment une fois rattachées.
    if (!_isCni) Navigator.of(context).pop();
  }

  void _openFullScreen() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => _FullCardViewer(profile: widget.profile, document: _document),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SheetScaffold(
      title: _document.title,
      subtitle: _editing
          ? 'Renseignez les informations de la pièce pour la rattacher.'
          : 'Document officiel rattaché à votre compte.',
      child: _editing ? _buildForm() : _buildDetail(),
    );
  }

  Widget _buildForm() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DocumentArt(kind: _document.kind, height: 120),
        const SizedBox(height: 16),
        SheetTextField(
          controller: _number,
          label: 'Numéro de la pièce',
          autofocus: true,
        ),
        const SizedBox(height: 12),
        SheetTextField(
          controller: _expiry,
          label: "Date d'expiration (JJ/MM/AAAA)",
        ),
        const SizedBox(height: 16),
        SheetActions(
          onCancel: () {
            if (widget.document.isVerified) {
              setState(() => _editing = false);
            } else {
              Navigator.of(context).pop();
            }
          },
          onConfirm: _save,
          confirmLabel:
              widget.document.isVerified ? 'Enregistrer' : 'Ajouter la pièce',
          confirmEnabled: _isValid,
        ),
      ],
    );
  }

  Widget _buildDetail() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_isCni) ...[
          LayoutBuilder(
            builder: (context, constraints) => IdentityCardView(
              width: constraints.maxWidth,
              profile: widget.profile,
              document: _document,
              showBack: _showBack,
            ),
          ),
          const SizedBox(height: 12),
          _FaceToggle(
            showBack: _showBack,
            onChanged: (back) => setState(() => _showBack = back),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            key: const Key('view-full-card'),
            onPressed: _openFullScreen,
            icon: const Icon(Icons.fullscreen, size: 20),
            label: const Text("Voir l'image complète"),
            style: OutlinedButton.styleFrom(
              foregroundColor: DesignTokens.primary,
              side: const BorderSide(color: DesignTokens.sky),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ] else ...[
          DocumentArt(kind: _document.kind, height: 140),
          const SizedBox(height: 16),
          const _VerifiedChip(),
          const SizedBox(height: 12),
          _DetailRow(label: 'Numéro', value: _document.number),
          const SizedBox(height: 8),
          _DetailRow(label: 'Expiration', value: _document.expiry),
        ],
        const SizedBox(height: 12),
        TextButton.icon(
          onPressed: () => setState(() => _editing = true),
          icon: const Icon(Icons.edit_outlined, size: 18),
          label: const Text('Modifier les informations'),
          style: TextButton.styleFrom(foregroundColor: DesignTokens.inkSecondary),
        ),
        const SizedBox(height: 4),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          style: FilledButton.styleFrom(backgroundColor: DesignTokens.primary),
          child: const Text('Fermer'),
        ),
      ],
    );
  }
}

/// Bascule Recto / Verso de la carte.
class _FaceToggle extends StatelessWidget {
  const _FaceToggle({required this.showBack, required this.onChanged});

  final bool showBack;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: DesignTokens.surface,
          borderRadius: BorderRadius.circular(DesignTokens.pillRadius),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _FaceChip(label: 'Recto', selected: !showBack, onTap: () => onChanged(false)),
            _FaceChip(label: 'Verso', selected: showBack, onTap: () => onChanged(true)),
          ],
        ),
      ),
    );
  }
}

class _FaceChip extends StatelessWidget {
  const _FaceChip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? DesignTokens.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(DesignTokens.pillRadius),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : DesignTokens.inkSecondary,
          ),
        ),
      ),
    );
  }
}

/// Visionneuse plein écran : la carte en grand, recto/verso, sur fond sombre.
class _FullCardViewer extends StatefulWidget {
  const _FullCardViewer({required this.profile, required this.document});

  final CitizenProfile profile;
  final IdentityDocument document;

  @override
  State<_FullCardViewer> createState() => _FullCardViewerState();
}

class _FullCardViewerState extends State<_FullCardViewer> {
  bool _showBack = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DesignTokens.darkPanel,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
        title: Text(
          widget.document.title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.flip_camera_android_outlined),
            tooltip: _showBack ? 'Voir le recto' : 'Voir le verso',
            onPressed: () => setState(() => _showBack = !_showBack),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(DesignTokens.pageGutter),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.contain,
                    child: IdentityCardView(
                      width: 460,
                      profile: widget.profile,
                      document: widget.document,
                      showBack: _showBack,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                _showBack ? 'Verso de la carte' : 'Recto de la carte',
                style: const TextStyle(fontSize: 13, color: DesignTokens.textOnDark),
              ),
              const SizedBox(height: 6),
              const Text(
                'Image générée à partir de vos données et de votre photo de profil.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: DesignTokens.textOnDark),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VerifiedChip extends StatelessWidget {
  const _VerifiedChip();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: const Color(0xFFE3EFFB),
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Text(
          'Vérifiée ✓',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: DesignTokens.primary,
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: DesignTokens.surface,
        borderRadius: BorderRadius.circular(DesignTokens.iconTileRadius),
      ),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 13, color: DesignTokens.inkSecondary),
          ),
          const Spacer(),
          Text(
            value.isEmpty ? '—' : value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: DesignTokens.ink,
            ),
          ),
        ],
      ),
    );
  }
}
