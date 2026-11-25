import 'package:flutter/material.dart';

import '../core/design_tokens.dart';

/// Ossature commune des bottom sheets du compte : poignée, titre, contenu,
/// et marge basse qui suit le clavier.
class SheetScaffold extends StatelessWidget {
  const SheetScaffold({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        DesignTokens.pageGutter,
        12,
        DesignTokens.pageGutter,
        MediaQuery.viewInsetsOf(context).bottom + DesignTokens.pageGutter,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: DesignTokens.divider,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: DesignTokens.ink,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle!,
              style: const TextStyle(
                  fontSize: 13, color: DesignTokens.inkSecondary),
            ),
          ],
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

/// Champ de formulaire stylé comme les cartes du compte.
class SheetTextField extends StatelessWidget {
  const SheetTextField({
    super.key,
    required this.controller,
    required this.label,
    this.keyboardType,
    this.autofocus = false,
    this.obscureText = false,
    this.autofillHints,
  });

  final TextEditingController controller;
  final String label;
  final TextInputType? keyboardType;
  final bool autofocus;
  final bool obscureText;
  final Iterable<String>? autofillHints;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      autofocus: autofocus,
      obscureText: obscureText,
      autofillHints: autofillHints,
      decoration: InputDecoration(
        labelText: label,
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
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DesignTokens.cardRadius),
          borderSide: const BorderSide(color: DesignTokens.primary, width: 1.5),
        ),
      ),
    );
  }
}

/// Paire de boutons Annuler / Enregistrer des sheets.
class SheetActions extends StatelessWidget {
  const SheetActions({
    super.key,
    required this.onCancel,
    required this.onConfirm,
    required this.confirmLabel,
    this.confirmEnabled = true,
  });

  final VoidCallback onCancel;
  final VoidCallback onConfirm;
  final String confirmLabel;
  final bool confirmEnabled;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextButton(
            onPressed: onCancel,
            style: TextButton.styleFrom(
                foregroundColor: DesignTokens.inkSecondary),
            child: const Text('Annuler'),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: FilledButton(
            onPressed: confirmEnabled ? onConfirm : null,
            style:
                FilledButton.styleFrom(backgroundColor: DesignTokens.primary),
            child: Text(confirmLabel),
          ),
        ),
      ],
    );
  }
}
