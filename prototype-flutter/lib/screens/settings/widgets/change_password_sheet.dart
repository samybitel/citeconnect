import 'package:flutter/material.dart';

import '../../../core/design_tokens.dart';
import '../../../state/auth_controller.dart';
import '../../../widgets/sheet_scaffold.dart';

/// Feuille de changement de mot de passe (démo en mémoire, validation live).
class ChangePasswordSheet extends StatefulWidget {
  const ChangePasswordSheet({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  State<ChangePasswordSheet> createState() => _ChangePasswordSheetState();
}

class _ChangePasswordSheetState extends State<ChangePasswordSheet> {
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _current.addListener(_refresh);
    _next.addListener(_refresh);
    _confirm.addListener(_refresh);
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  bool get _isValid =>
      _current.text.isNotEmpty &&
      AuthController.validateNewPassword(_next.text) == null &&
      _next.text != _current.text &&
      _next.text == _confirm.text;

  Future<void> _save() async {
    final AuthController auth = AuthScope.of(context);
    setState(() {
      _saving = true;
      _error = null;
    });
    final bool saved = await auth.changePassword(
      currentPassword: _current.text,
      newPassword: _next.text,
    );
    if (!mounted) return;
    if (!saved) {
      setState(() {
        _saving = false;
        _error = auth.error;
      });
      return;
    }
    Navigator.of(context).pop();
    widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final bool canChange =
        AuthScope.of(context).user?.method == AuthMethod.email;
    return SheetScaffold(
      title: 'Changer le mot de passe',
      subtitle: canChange
          ? '8 caractères minimum, avec une lettre et un chiffre.'
          : 'Connectez-vous avec votre e-mail pour définir un mot de passe.',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SheetTextField(
            controller: _current,
            label: 'Mot de passe actuel',
            autofocus: true,
            obscureText: true,
            autofillHints: const [AutofillHints.password],
          ),
          const SizedBox(height: 12),
          SheetTextField(
            controller: _next,
            label: 'Nouveau mot de passe',
            obscureText: true,
            autofillHints: const [AutofillHints.newPassword],
          ),
          const SizedBox(height: 12),
          SheetTextField(
            controller: _confirm,
            label: 'Confirmer le mot de passe',
            obscureText: true,
            autofillHints: const [AutofillHints.newPassword],
          ),
          const SizedBox(height: 8),
          if (_next.text.isNotEmpty && _next.text.length < 8)
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text(
                'Le nouveau mot de passe est trop court.',
                style: TextStyle(fontSize: 12, color: DesignTokens.danger),
              ),
            ),
          if (_confirm.text.isNotEmpty && _next.text != _confirm.text)
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text(
                'Les mots de passe ne correspondent pas.',
                style: TextStyle(fontSize: 12, color: DesignTokens.danger),
              ),
            ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(_error!,
                style:
                    const TextStyle(fontSize: 12, color: DesignTokens.danger)),
          ],
          const SizedBox(height: 8),
          SheetActions(
            onCancel: () => Navigator.of(context).pop(),
            onConfirm: _save,
            confirmLabel: 'Mettre à jour',
            confirmEnabled: _isValid && canChange && !_saving,
          ),
        ],
      ),
    );
  }
}
