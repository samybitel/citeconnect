import 'package:flutter/material.dart';

import '../../core/design_tokens.dart';
import '../../data/mock_data.dart';
import '../../models/citizen_profile.dart';
import '../../models/identity_document.dart';
import '../../state/auth_controller.dart';
import '../../widgets/cite_top_bar.dart';
import '../../widgets/confirm_loop.dart';
import '../../widgets/info_tile.dart';
import '../../widgets/section_heading.dart';
import '../settings/settings_screen.dart';
import 'widgets/document_sheet.dart';
import 'widgets/edit_field_sheet.dart';
import 'widgets/edit_profile_sheet.dart';
import 'widgets/identity_document_card.dart';
import 'widgets/photo_sheet.dart';
import 'widgets/profile_summary.dart';

/// Écran « Mon Compte » (informations privées) : atteint depuis la page profil
/// via « Informations sur la personne ». Entièrement éditable ; l'état du
/// profil vit dans le shell racine pour rester synchronisé avec le profil public.
class MonCompteScreen extends StatefulWidget {
  const MonCompteScreen({
    super.key,
    required this.profile,
    required this.onProfileChanged,
    required this.username,
    required this.onUsernameChanged,
    this.onBack,
  });

  final CitizenProfile profile;
  final ValueChanged<CitizenProfile> onProfileChanged;
  final String username;
  final ValueChanged<String> onUsernameChanged;
  final VoidCallback? onBack;

  @override
  State<MonCompteScreen> createState() => _MonCompteScreenState();
}

class _MonCompteScreenState extends State<MonCompteScreen> {
  static const Map<String, IconData> _infoIcons = {
    'lastName': Icons.badge_outlined,
    'firstName': Icons.person_outline,
    'age': Icons.cake_outlined,
    'address': Icons.home_outlined,
    'username': Icons.alternate_email,
    'email': Icons.mail_outline,
  };

  void _notify(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _showSheet(Widget sheet) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).cardColor,
      barrierColor: DesignTokens.ink.withValues(alpha: 0.35),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(DesignTokens.sheetRadius)),
      ),
      builder: (_) => sheet,
    );
  }

  void _openSettings() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
    );
  }

  void _editProfile() {
    _showSheet(
      EditProfileSheet(
        firstName: widget.profile.firstName,
        lastName: widget.profile.lastName,
        age: widget.profile.age,
        onSave: (first, last, age) {
          widget.onProfileChanged(
            widget.profile.copyWith(firstName: first, lastName: last, age: age),
          );
          showConfirmLoop(context, message: 'Profil mis à jour.');
        },
      ),
    );
  }

  Future<void> _editPhoto() async {
    await _showSheet(
      PhotoSheet(
        current: widget.profile.photoAsset,
        initials: widget.profile.initials,
        options: MockData.avatarAssets,
        onPick: (asset) {
          widget.onProfileChanged(widget.profile.copyWith(photoAsset: asset));
        },
      ),
    );
    if (!mounted) return;
    showConfirmLoop(context, message: 'Photo de profil mise à jour.');
  }

  void _editField(PersonalInfoRow row) {
    if (row.key == 'email') {
      final AuthController auth = AuthScope.of(context);
      _showSheet(
        EditFieldSheet(
          title: 'Modifier : Adresse e-mail',
          label: 'Adresse e-mail',
          initialValue: auth.user?.email ?? '',
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          validator: auth.validateEmailChange,
          onSave: (value) {
            if (auth.updateEmail(value)) {
              showConfirmLoop(context, message: 'Adresse e-mail mise à jour.');
            }
          },
        ),
      );
      return;
    }
    if (row.key == 'username') {
      final AuthController auth = AuthScope.of(context);
      _showSheet(
        EditFieldSheet(
          title: 'Modifier : Nom d’utilisateur',
          label: 'Nom d’utilisateur',
          initialValue: widget.username,
          validator: auth.validateUsernameChange,
          onSave: (value) {
            widget.onUsernameChanged(value);
            showConfirmLoop(context, message: 'Nom d’utilisateur mis à jour.');
          },
        ),
      );
      return;
    }

    final String initial = switch (row.key) {
      'lastName' => widget.profile.lastName,
      'firstName' => widget.profile.firstName,
      'age' => '${widget.profile.age}',
      _ => widget.profile.postalAddress,
    };

    _showSheet(
      EditFieldSheet(
        title: 'Modifier : ${row.label}',
        label: row.label,
        initialValue: initial,
        keyboardType: row.key == 'age' ? TextInputType.number : null,
        onSave: (value) {
          widget.onProfileChanged(switch (row.key) {
            'lastName' => widget.profile.copyWith(lastName: value),
            'firstName' => widget.profile.copyWith(firstName: value),
            'age' => widget.profile
                .copyWith(age: int.tryParse(value) ?? widget.profile.age),
            _ => widget.profile.copyWith(postalAddress: value),
          });
          showConfirmLoop(context, message: '${row.label} mis à jour.');
        },
      ),
    );
  }

  void _openDocument(IdentityDocument document) {
    _showSheet(
      DocumentSheet(
        profile: widget.profile,
        document: document,
        onSave: (number, expiry) {
          widget.onProfileChanged(
            widget.profile.copyWith(
              documents: [
                for (final doc in widget.profile.documents)
                  doc.kind == document.kind
                      ? doc.copyWith(
                          status: IdentityDocumentStatus.verified,
                          number: number,
                          expiry: expiry,
                        )
                      : doc,
              ],
            ),
          );
          showConfirmLoop(context, message: '${document.title} enregistrée.');
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AuthController auth = AuthScope.of(context);
    final infoRows = <PersonalInfoRow>[
      ...MockData.personalInfo(widget.profile),
      (
        key: 'username',
        label: 'Nom d’utilisateur',
        value: widget.username.isEmpty ? 'Non défini' : widget.username,
      ),
      (
        key: 'email',
        label: 'Adresse e-mail',
        value: auth.user?.email ?? 'Non définie',
      ),
    ];

    return Column(
      children: [
        CiteTopBar(
          initials: widget.profile.initials,
          photoAsset: widget.profile.photoAsset,
          onSearch: () => _notify('La recherche arrive dans la version 2.'),
          onSettings: _openSettings,
        ),
        Expanded(
          child: ListView(
            padding:
                const EdgeInsets.symmetric(horizontal: DesignTokens.pageGutter),
            children: [
              if (widget.onBack != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: widget.onBack,
                      icon: const Icon(Icons.arrow_back, size: 18),
                      label: const Text('Retour au profil'),
                      style: TextButton.styleFrom(
                          foregroundColor: DesignTokens.inkSecondary),
                    ),
                  ),
                ),
              const Padding(
                padding: EdgeInsets.only(bottom: 18),
                child: Text(
                  'Mon Compte',
                  style: TextStyle(
                    fontSize: DesignTokens.screenTitle,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                    color: DesignTokens.ink,
                  ),
                ),
              ),
              ProfileSummary(
                profile: widget.profile,
                onEdit: _editProfile,
                onEditPhoto: _editPhoto,
              ),
              const SectionHeading('Informations Personnelles'),
              for (final row in infoRows) ...[
                InfoTile(
                  icon: _infoIcons[row.key] ?? Icons.person_outline,
                  label: row.label,
                  value: row.value,
                  onTap: () => _editField(row),
                ),
                const SizedBox(height: DesignTokens.gapTile),
              ],
              const SectionHeading("Documents d'Identité Officiels"),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (index, document)
                      in widget.profile.documents.indexed) ...[
                    Expanded(
                      child: IdentityDocumentCard(
                        document: document,
                        onOpen: () => _openDocument(document),
                      ),
                    ),
                    if (index < widget.profile.documents.length - 1)
                      const SizedBox(width: DesignTokens.gapTile),
                  ],
                ],
              ),
              const SectionHeading('Préférences'),
              _SettingsCard(onTap: _openSettings),
              const SizedBox(height: DesignTokens.gapSection),
            ],
          ),
        ),
      ],
    );
  }
}

/// Carte d'accès à l'espace Paramètres, douce et engageante.
class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool isLight = Theme.of(context).brightness == Brightness.light;

    return Container(
      decoration: BoxDecoration(
        gradient: DesignTokens.headerGradient,
        borderRadius: BorderRadius.circular(DesignTokens.cardRadius),
        border: Border.all(color: DesignTokens.sky),
        boxShadow: isLight ? DesignTokens.softShadow : null,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(DesignTokens.cardRadius),
        child: InkWell(
          key: const Key('settings-card'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(DesignTokens.cardRadius),
          child: Padding(
            padding: const EdgeInsets.all(DesignTokens.cardPadding),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    gradient: DesignTokens.primaryGradient,
                    borderRadius:
                        BorderRadius.circular(DesignTokens.iconTileRadius),
                  ),
                  child: const Icon(Icons.settings_outlined,
                      size: 20, color: Colors.white),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Paramètres',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: DesignTokens.ink,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Confidentialité, notifications, apparence…',
                        style: TextStyle(
                          fontSize: 12,
                          color: DesignTokens.inkSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: DesignTokens.primary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
