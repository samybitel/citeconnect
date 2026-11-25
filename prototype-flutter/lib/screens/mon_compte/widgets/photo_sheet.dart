import 'package:flutter/material.dart';

import '../../../core/design_tokens.dart';
import '../../../widgets/cite_avatar.dart';
import '../../../widgets/sheet_scaffold.dart';

/// Sélecteur de photo de profil : aperçu live, photothèque locale et retour
/// aux initiales. Chaque choix est appliqué immédiatement au compte.
class PhotoSheet extends StatefulWidget {
  const PhotoSheet({
    super.key,
    required this.current,
    required this.initials,
    required this.options,
    required this.onPick,
  });

  final String? current;
  final String initials;
  final List<String> options;
  final void Function(String? asset) onPick;

  @override
  State<PhotoSheet> createState() => _PhotoSheetState();
}

class _PhotoSheetState extends State<PhotoSheet> {
  late String? _selected = widget.current;

  void _pick(String? asset) {
    setState(() => _selected = asset);
    widget.onPick(asset);
  }

  @override
  Widget build(BuildContext context) {
    return SheetScaffold(
      title: 'Photo de profil',
      subtitle: 'Choisissez une photo ou revenez aux initiales.',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: CiteAvatar(
              initials: widget.initials,
              photoAsset: _selected,
              size: 88,
            ),
          ),
          const SizedBox(height: 18),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 14,
            runSpacing: 14,
            children: [
              for (final (index, asset) in widget.options.indexed)
                _OptionTile(
                  key: Key('avatar-option-$index'),
                  asset: asset,
                  selected: _selected == asset,
                  onTap: () => _pick(asset),
                ),
            ],
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: () => _pick(null),
            style: OutlinedButton.styleFrom(
              foregroundColor: DesignTokens.inkSecondary,
              side: const BorderSide(color: DesignTokens.divider),
            ),
            icon: const Icon(Icons.text_fields, size: 18),
            label: const Text('Utiliser les initiales'),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            style: FilledButton.styleFrom(backgroundColor: DesignTokens.primary),
            child: const Text('Terminé'),
          ),
        ],
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    super.key,
    required this.asset,
    required this.selected,
    required this.onTap,
  });

  final String asset;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 60,
        height: 60,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? DesignTokens.primary : DesignTokens.divider,
                  width: selected ? 3 : 1,
                ),
              ),
              child: ClipOval(
                child: Image.asset(
                  asset,
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            if (selected)
              Positioned(
                right: -2,
                bottom: -2,
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: DesignTokens.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: DesignTokens.card, width: 2),
                  ),
                  child: const Icon(Icons.check, size: 10, color: Colors.white),
                ),
              ),
          ],
        ),
      ),
    );
  }
}