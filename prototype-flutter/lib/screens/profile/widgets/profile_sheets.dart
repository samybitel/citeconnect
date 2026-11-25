import 'package:flutter/material.dart';

import '../../../core/design_tokens.dart';
import '../../../data/social_directory.dart';
import '../../../models/social_models.dart';
import '../../../state/auth_controller.dart';
import '../../../state/social_controller.dart';
import '../../../widgets/confirm_loop.dart';
import '../../../widgets/sheet_scaffold.dart';

// Sheets de création / édition / suppression du contenu du profil public.
// Chaque formulaire repart des valeurs existantes (ou de vide) et renvoie
// vers le [SocialController] ; une boucle « OK » confirme chaque mutation.

void _openSheet(BuildContext context, Widget form) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Theme.of(context).cardColor,
    shape: const RoundedRectangleBorder(
      borderRadius:
          BorderRadius.vertical(top: Radius.circular(DesignTokens.sheetRadius)),
    ),
    builder: (_) => form,
  );
}

void showProfileSheet(BuildContext context, SocialController social) {
  _openSheet(context, _ProfileForm(caller: context, social: social));
}

void showExperienceSheet(BuildContext context, SocialController social,
    {Experience? existing}) {
  _openSheet(context,
      _ExperienceForm(caller: context, social: social, existing: existing));
}

void showActivitySheet(BuildContext context, SocialController social,
    {Activity? existing}) {
  _openSheet(context,
      _ActivityForm(caller: context, social: social, existing: existing));
}

void showInterestSheet(BuildContext context, SocialController social,
    {Interest? existing}) {
  _openSheet(context,
      _InterestForm(caller: context, social: social, existing: existing));
}

void showHighlightSheet(BuildContext context, SocialController social,
    {Highlight? existing}) {
  _openSheet(context,
      _HighlightForm(caller: context, social: social, existing: existing));
}

void showHighlightDetail(
    BuildContext context, SocialController social, Highlight h) {
  _openSheet(
    context,
    SheetScaffold(
      title: h.label,
      subtitle: 'À la une sur votre profil.',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final item in h.items) ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: DesignTokens.surface,
                borderRadius:
                    BorderRadius.circular(DesignTokens.iconTileRadius),
              ),
              child: Row(
                children: [
                  Icon(h.icon, size: 18, color: DesignTokens.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(item,
                        style: const TextStyle(
                            fontSize: 13, color: DesignTokens.ink)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    showHighlightSheet(context, social, existing: h);
                  },
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  label: const Text('Modifier'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: DesignTokens.primary,
                    side: const BorderSide(color: DesignTokens.sky),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextButton.icon(
                  onPressed: () {
                    social.removeHighlight(h.id);
                    Navigator.of(context).pop();
                    showConfirmLoop(context,
                        message: '« ${h.label} » retiré de la une.');
                  },
                  icon: const Icon(Icons.delete_outline, size: 16),
                  label: const Text('Supprimer'),
                  style: TextButton.styleFrom(
                      foregroundColor: DesignTokens.danger),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

/// Sélecteur d'icône partagé par les formulaires de contenu.
class _IconPicker extends StatelessWidget {
  const _IconPicker(
      {required this.options, required this.selected, required this.onChanged});

  final List<IconData> options;
  final IconData selected;
  final ValueChanged<IconData> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final ic in options)
          GestureDetector(
            onTap: () => onChanged(ic),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: ic == selected
                    ? DesignTokens.primary
                    : DesignTokens.surface,
                borderRadius:
                    BorderRadius.circular(DesignTokens.iconTileRadius),
                border: Border.all(
                  color: ic == selected
                      ? DesignTokens.primary
                      : DesignTokens.divider,
                ),
              ),
              child: Icon(ic,
                  size: 19,
                  color: ic == selected ? Colors.white : DesignTokens.primary),
            ),
          ),
      ],
    );
  }
}

class _DeleteButton extends StatelessWidget {
  const _DeleteButton({required this.onDelete});

  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: TextButton.icon(
        onPressed: onDelete,
        icon: const Icon(Icons.delete_outline, size: 16),
        label: const Text('Supprimer'),
        style: TextButton.styleFrom(foregroundColor: DesignTokens.danger),
      ),
    );
  }
}

int _parseCount(String s) {
  final n = int.tryParse(s.trim());
  return n == null || n < 0 ? 0 : n;
}

// --- Profil (bio, emploi, compteurs) --------------------------------------
class _ProfileForm extends StatefulWidget {
  const _ProfileForm({required this.caller, required this.social});

  final BuildContext caller;
  final SocialController social;

  @override
  State<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<_ProfileForm> {
  late final TextEditingController _handle =
      TextEditingController(text: widget.social.handle);
  late final TextEditingController _job =
      TextEditingController(text: widget.social.jobTitle);
  late final TextEditingController _company =
      TextEditingController(text: widget.social.company);
  late final TextEditingController _sector =
      TextEditingController(text: widget.social.sector);
  late final TextEditingController _education =
      TextEditingController(text: widget.social.education);
  late final TextEditingController _bio =
      TextEditingController(text: widget.social.bio);
  late final TextEditingController _pub =
      TextEditingController(text: '${widget.social.publications}');
  late final TextEditingController _fol =
      TextEditingController(text: '${widget.social.followers}');
  late final TextEditingController _folg =
      TextEditingController(text: '${widget.social.following}');

  @override
  void initState() {
    super.initState();
    _handle.addListener(_refresh);
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    _handle.removeListener(_refresh);
    for (final c in [
      _handle,
      _job,
      _company,
      _sector,
      _education,
      _bio,
      _pub,
      _fol,
      _folg
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    final String handle = AuthController.normalizeUsername(_handle.text);
    final AuthController auth = AuthScope.of(context);
    if (!auth.updateUsername(handle)) return;
    widget.social.updateProfile(
      handle: handle,
      jobTitle: _job.text.trim(),
      company: _company.text.trim(),
      sector: _sector.text.trim(),
      education: _education.text.trim(),
      bio: _bio.text.trim(),
      publications: _parseCount(_pub.text),
      followers: _parseCount(_fol.text),
      following: _parseCount(_folg.text),
    );
    Navigator.of(context).pop();
    showConfirmLoop(widget.caller, message: 'Profil mis à jour.');
  }

  @override
  Widget build(BuildContext context) {
    final String? handleError =
        AuthScope.of(context).validateUsernameChange(_handle.text);
    return SheetScaffold(
      title: 'Modifier le profil',
      subtitle: 'Tout est modifiable ; laissez vide pour effacer.',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SheetTextField(controller: _handle, label: 'Nom d’utilisateur (@)'),
          if (handleError != null) ...[
            const SizedBox(height: 6),
            Text(handleError,
                style:
                    const TextStyle(fontSize: 12, color: DesignTokens.danger)),
          ],
          const SizedBox(height: 12),
          SheetTextField(controller: _job, label: 'Emploi / titre'),
          const SizedBox(height: 12),
          SheetTextField(controller: _company, label: 'Organisation'),
          const SizedBox(height: 12),
          SheetTextField(controller: _sector, label: 'Secteur'),
          const SizedBox(height: 12),
          SheetTextField(controller: _education, label: 'Formation'),
          const SizedBox(height: 12),
          SheetTextField(controller: _bio, label: 'Bio'),
          const SizedBox(height: 16),
          const Text('Compteurs',
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: DesignTokens.ink)),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                  child: SheetTextField(
                      controller: _pub,
                      label: 'Publications',
                      keyboardType: TextInputType.number)),
              const SizedBox(width: 8),
              Expanded(
                  child: SheetTextField(
                      controller: _fol,
                      label: 'Abonnés',
                      keyboardType: TextInputType.number)),
              const SizedBox(width: 8),
              Expanded(
                  child: SheetTextField(
                      controller: _folg,
                      label: 'Abonnements',
                      keyboardType: TextInputType.number)),
            ],
          ),
          const SizedBox(height: 16),
          SheetActions(
            onCancel: () => Navigator.of(context).pop(),
            onConfirm: _save,
            confirmLabel: 'Enregistrer',
            confirmEnabled: handleError == null,
          ),
        ],
      ),
    );
  }
}

// --- Expérience -----------------------------------------------------------
class _ExperienceForm extends StatefulWidget {
  const _ExperienceForm(
      {required this.caller, required this.social, this.existing});

  final BuildContext caller;
  final SocialController social;
  final Experience? existing;

  @override
  State<_ExperienceForm> createState() => _ExperienceFormState();
}

class _ExperienceFormState extends State<_ExperienceForm> {
  late final TextEditingController _role =
      TextEditingController(text: widget.existing?.role ?? '');
  late final TextEditingController _org =
      TextEditingController(text: widget.existing?.org ?? '');
  late final TextEditingController _period =
      TextEditingController(text: widget.existing?.period ?? '');
  late final TextEditingController _desc =
      TextEditingController(text: widget.existing?.description ?? '');
  late final TextEditingController _tags =
      TextEditingController(text: widget.existing?.tags.join(', ') ?? '');
  late IconData _icon =
      widget.existing?.icon ?? SocialDirectory.experienceIcons.first;

  @override
  void initState() {
    super.initState();
    _role.addListener(_refresh);
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    _role.removeListener(_refresh);
    for (final c in [_role, _org, _period, _desc, _tags]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    final role = _role.text.trim();
    if (role.isEmpty) return;
    final tags = _tags.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    final existing = widget.existing;
    if (existing == null) {
      widget.social.addExperience(
        role: role,
        org: _org.text.trim(),
        period: _period.text.trim(),
        description: _desc.text.trim(),
        tags: tags,
        icon: _icon,
      );
    } else {
      widget.social.updateExperience(
        existing.id,
        role: role,
        org: _org.text.trim(),
        period: _period.text.trim(),
        description: _desc.text.trim(),
        tags: tags,
        icon: _icon,
      );
    }
    Navigator.of(context).pop();
    showConfirmLoop(widget.caller,
        message:
            existing == null ? 'Expérience ajoutée.' : 'Expérience modifiée.');
  }

  @override
  Widget build(BuildContext context) {
    final existing = widget.existing;
    return SheetScaffold(
      title:
          existing == null ? 'Ajouter une expérience' : 'Modifier l’expérience',
      subtitle: 'Décrivez votre parcours (transport, mobilité, autre…).',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SheetTextField(
              controller: _role, label: 'Poste / rôle', autofocus: true),
          const SizedBox(height: 12),
          SheetTextField(controller: _org, label: 'Organisation'),
          const SizedBox(height: 12),
          SheetTextField(
              controller: _period, label: 'Période (ex. 2022 — aujourd’hui)'),
          const SizedBox(height: 12),
          SheetTextField(controller: _desc, label: 'Description'),
          const SizedBox(height: 12),
          SheetTextField(
              controller: _tags, label: 'Tags (séparés par des virgules)'),
          const SizedBox(height: 16),
          const Text('Icône',
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: DesignTokens.ink)),
          const SizedBox(height: 10),
          _IconPicker(
            options: SocialDirectory.experienceIcons,
            selected: _icon,
            onChanged: (ic) => setState(() => _icon = ic),
          ),
          const SizedBox(height: 16),
          SheetActions(
            onCancel: () => Navigator.of(context).pop(),
            onConfirm: _save,
            confirmLabel: existing == null ? 'Ajouter' : 'Enregistrer',
            confirmEnabled: _role.text.trim().isNotEmpty,
          ),
          if (existing != null)
            _DeleteButton(
              onDelete: () {
                widget.social.removeExperience(existing.id);
                Navigator.of(context).pop();
                showConfirmLoop(widget.caller,
                    message: 'Expérience supprimée.');
              },
            ),
        ],
      ),
    );
  }
}

// --- Activité -------------------------------------------------------------
class _ActivityForm extends StatefulWidget {
  const _ActivityForm(
      {required this.caller, required this.social, this.existing});

  final BuildContext caller;
  final SocialController social;
  final Activity? existing;

  @override
  State<_ActivityForm> createState() => _ActivityFormState();
}

class _ActivityFormState extends State<_ActivityForm> {
  late final TextEditingController _text =
      TextEditingController(text: widget.existing?.text ?? '');
  late ActivityKind _kind = widget.existing?.kind ?? ActivityKind.post;

  @override
  void initState() {
    super.initState();
    _text.addListener(_refresh);
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    _text.removeListener(_refresh);
    _text.dispose();
    super.dispose();
  }

  void _save() {
    final text = _text.text.trim();
    if (text.isEmpty) return;
    final existing = widget.existing;
    if (existing == null) {
      widget.social.addActivity(kind: _kind, text: text);
    } else {
      widget.social.updateActivity(existing.id, kind: _kind, text: text);
    }
    Navigator.of(context).pop();
    showConfirmLoop(widget.caller,
        message: existing == null ? 'Activité publiée.' : 'Activité modifiée.');
  }

  @override
  Widget build(BuildContext context) {
    final existing = widget.existing;
    return SheetScaffold(
      title: existing == null ? 'Publier une activité' : 'Modifier l’activité',
      subtitle: 'Une publication augmente votre compteur de publications.',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final k in ActivityKind.values)
                ChoiceChip(
                  label: Text(switch (k) {
                    ActivityKind.post => 'Publication',
                    ActivityKind.comment => 'Commentaire',
                    ActivityKind.reaction => 'Réaction',
                  }),
                  selected: _kind == k,
                  onSelected: (_) => setState(() => _kind = k),
                  selectedColor: DesignTokens.primary,
                  labelStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color:
                        _kind == k ? Colors.white : DesignTokens.inkSecondary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          SheetTextField(controller: _text, label: 'Contenu', autofocus: true),
          const SizedBox(height: 16),
          SheetActions(
            onCancel: () => Navigator.of(context).pop(),
            onConfirm: _save,
            confirmLabel: existing == null ? 'Publier' : 'Enregistrer',
            confirmEnabled: _text.text.trim().isNotEmpty,
          ),
          if (existing != null)
            _DeleteButton(
              onDelete: () {
                widget.social.removeActivity(existing.id);
                Navigator.of(context).pop();
                showConfirmLoop(widget.caller, message: 'Activité supprimée.');
              },
            ),
        ],
      ),
    );
  }
}

// --- Centre d'intérêt -----------------------------------------------------
class _InterestForm extends StatefulWidget {
  const _InterestForm(
      {required this.caller, required this.social, this.existing});

  final BuildContext caller;
  final SocialController social;
  final Interest? existing;

  @override
  State<_InterestForm> createState() => _InterestFormState();
}

class _InterestFormState extends State<_InterestForm> {
  late final TextEditingController _label =
      TextEditingController(text: widget.existing?.label ?? '');
  late IconData _icon =
      widget.existing?.icon ?? SocialDirectory.interestIcons.first;

  @override
  void initState() {
    super.initState();
    _label.addListener(_refresh);
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    _label.removeListener(_refresh);
    _label.dispose();
    super.dispose();
  }

  void _save() {
    final label = _label.text.trim();
    if (label.isEmpty) return;
    final existing = widget.existing;
    if (existing == null) {
      widget.social.addInterest(label: label, icon: _icon);
    } else {
      widget.social.updateInterest(existing.id, label: label, icon: _icon);
    }
    Navigator.of(context).pop();
    showConfirmLoop(widget.caller,
        message: existing == null
            ? 'Centre d’intérêt ajouté.'
            : 'Centre d’intérêt modifié.');
  }

  @override
  Widget build(BuildContext context) {
    final existing = widget.existing;
    return SheetScaffold(
      title: existing == null
          ? 'Ajouter un centre d’intérêt'
          : 'Modifier le centre d’intérêt',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SheetTextField(
              controller: _label, label: 'Intitulé', autofocus: true),
          const SizedBox(height: 16),
          const Text('Icône',
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: DesignTokens.ink)),
          const SizedBox(height: 10),
          _IconPicker(
            options: SocialDirectory.interestIcons,
            selected: _icon,
            onChanged: (ic) => setState(() => _icon = ic),
          ),
          const SizedBox(height: 16),
          SheetActions(
            onCancel: () => Navigator.of(context).pop(),
            onConfirm: _save,
            confirmLabel: existing == null ? 'Ajouter' : 'Enregistrer',
            confirmEnabled: _label.text.trim().isNotEmpty,
          ),
          if (existing != null)
            _DeleteButton(
              onDelete: () {
                widget.social.removeInterest(existing.id);
                Navigator.of(context).pop();
                showConfirmLoop(widget.caller,
                    message: 'Centre d’intérêt supprimé.');
              },
            ),
        ],
      ),
    );
  }
}

// --- À la une -------------------------------------------------------------
class _HighlightForm extends StatefulWidget {
  const _HighlightForm(
      {required this.caller, required this.social, this.existing});

  final BuildContext caller;
  final SocialController social;
  final Highlight? existing;

  @override
  State<_HighlightForm> createState() => _HighlightFormState();
}

class _HighlightFormState extends State<_HighlightForm> {
  late final TextEditingController _label =
      TextEditingController(text: widget.existing?.label ?? '');
  late final TextEditingController _items =
      TextEditingController(text: widget.existing?.items.join('\n') ?? '');
  late IconData _icon =
      widget.existing?.icon ?? SocialDirectory.highlightIcons.first;

  @override
  void initState() {
    super.initState();
    _label.addListener(_refresh);
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    _label.removeListener(_refresh);
    _label.dispose();
    _items.dispose();
    super.dispose();
  }

  void _save() {
    final label = _label.text.trim();
    if (label.isEmpty) return;
    final items = _items.text
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    final existing = widget.existing;
    if (existing == null) {
      widget.social.addHighlight(label: label, icon: _icon, items: items);
    } else {
      widget.social.updateHighlight(existing.id,
          label: label, icon: _icon, items: items);
    }
    Navigator.of(context).pop();
    showConfirmLoop(widget.caller,
        message: existing == null ? 'Ajouté à la une.' : 'À la une modifiée.');
  }

  @override
  Widget build(BuildContext context) {
    final existing = widget.existing;
    return SheetScaffold(
      title: existing == null ? 'Ajouter à la une' : 'Modifier la une',
      subtitle: 'Une ligne par élément.',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SheetTextField(controller: _label, label: 'Titre', autofocus: true),
          const SizedBox(height: 12),
          SheetTextField(controller: _items, label: 'Éléments (un par ligne)'),
          const SizedBox(height: 16),
          const Text('Icône',
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: DesignTokens.ink)),
          const SizedBox(height: 10),
          _IconPicker(
            options: SocialDirectory.highlightIcons,
            selected: _icon,
            onChanged: (ic) => setState(() => _icon = ic),
          ),
          const SizedBox(height: 16),
          SheetActions(
            onCancel: () => Navigator.of(context).pop(),
            onConfirm: _save,
            confirmLabel: existing == null ? 'Ajouter' : 'Enregistrer',
            confirmEnabled: _label.text.trim().isNotEmpty,
          ),
          if (existing != null)
            _DeleteButton(
              onDelete: () {
                widget.social.removeHighlight(existing.id);
                Navigator.of(context).pop();
                showConfirmLoop(widget.caller, message: 'Retiré de la une.');
              },
            ),
        ],
      ),
    );
  }
}
