import 'package:flutter/material.dart';

import '../../../core/design_tokens.dart';
import '../../../widgets/sheet_scaffold.dart';

/// Édition d'un seul champ (nom, prénom, âge, adresse).
class EditFieldSheet extends StatefulWidget {
  const EditFieldSheet({
    super.key,
    required this.title,
    required this.label,
    required this.initialValue,
    required this.onSave,
    this.keyboardType,
    this.validator,
    this.obscureText = false,
    this.autofillHints,
  });

  final String title;
  final String label;
  final String initialValue;
  final ValueChanged<String> onSave;
  final TextInputType? keyboardType;
  final String? Function(String)? validator;
  final bool obscureText;
  final Iterable<String>? autofillHints;

  @override
  State<EditFieldSheet> createState() => _EditFieldSheetState();
}

class _EditFieldSheetState extends State<EditFieldSheet> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initialValue);
  bool _edited = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_refresh);
  }

  void _refresh() => setState(() => _edited = true);

  @override
  void dispose() {
    _controller.removeListener(_refresh);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String? error = widget.validator?.call(_controller.text.trim());
    return SheetScaffold(
      title: widget.title,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SheetTextField(
            controller: _controller,
            label: widget.label,
            keyboardType: widget.keyboardType,
            autofocus: true,
            obscureText: widget.obscureText,
            autofillHints: widget.autofillHints,
          ),
          if (_edited && error != null) ...[
            const SizedBox(height: 6),
            Text(error,
                style:
                    const TextStyle(fontSize: 12, color: DesignTokens.danger)),
          ],
          const SizedBox(height: 16),
          SheetActions(
            onCancel: () => Navigator.of(context).pop(),
            onConfirm: () {
              widget.onSave(_controller.text.trim());
              Navigator.of(context).pop();
            },
            confirmLabel: 'Enregistrer',
            confirmEnabled: error == null,
          ),
        ],
      ),
    );
  }
}
