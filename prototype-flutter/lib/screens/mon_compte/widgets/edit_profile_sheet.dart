import 'package:flutter/material.dart';

import '../../../widgets/sheet_scaffold.dart';

/// Édition groupée de l'identité affichée sous l'avatar : prénom, nom, âge.
class EditProfileSheet extends StatefulWidget {
  const EditProfileSheet({
    super.key,
    required this.firstName,
    required this.lastName,
    required this.age,
    required this.onSave,
  });

  final String firstName;
  final String lastName;
  final int age;
  final void Function(String firstName, String lastName, int age) onSave;

  @override
  State<EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<EditProfileSheet> {
  late final TextEditingController _first =
      TextEditingController(text: widget.firstName);
  late final TextEditingController _last =
      TextEditingController(text: widget.lastName);
  late final TextEditingController _age =
      TextEditingController(text: '${widget.age}');

  @override
  void initState() {
    super.initState();
    _first.addListener(_refresh);
    _last.addListener(_refresh);
    _age.addListener(_refresh);
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    _first.removeListener(_refresh);
    _last.removeListener(_refresh);
    _age.removeListener(_refresh);
    _first.dispose();
    _last.dispose();
    _age.dispose();
    super.dispose();
  }

  int? get _parsedAge => int.tryParse(_age.text.trim());

  bool get _isValid =>
      _first.text.trim().isNotEmpty &&
      _last.text.trim().isNotEmpty &&
      (_parsedAge ?? 0) > 0;

  @override
  Widget build(BuildContext context) {
    return SheetScaffold(
      title: 'Modifier le profil',
      subtitle: 'Ces informations apparaissent en haut de votre compte.',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SheetTextField(controller: _first, label: 'Prénom', autofocus: true),
          const SizedBox(height: 12),
          SheetTextField(controller: _last, label: 'Nom de famille'),
          const SizedBox(height: 12),
          SheetTextField(
            controller: _age,
            label: 'Âge',
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 16),
          SheetActions(
            onCancel: () => Navigator.of(context).pop(),
            onConfirm: () {
              widget.onSave(_first.text.trim(), _last.text.trim(), _parsedAge!);
              Navigator.of(context).pop();
            },
            confirmLabel: 'Enregistrer',
            confirmEnabled: _isValid,
          ),
        ],
      ),
    );
  }
}
