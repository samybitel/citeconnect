import 'package:flutter/material.dart';

import '../../../core/design_tokens.dart';
import '../../../state/auth_controller.dart';
import '../../../state/settings_controller.dart';
import '../../../widgets/confirm_loop.dart';
import '../mon_compte/widgets/edit_field_sheet.dart';
import 'widgets/change_password_sheet.dart';
import 'widgets/settings_widgets.dart';

/// Paramètres > Votre compte : coordonnées, mot de passe, infos personnelles.
class AccountSettingsScreen extends StatelessWidget {
  const AccountSettingsScreen({super.key});

  Future<void> _sheet(BuildContext context, Widget sheet) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(DesignTokens.sheetRadius)),
      ),
      builder: (_) => sheet,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = SettingsScope.of(context);
    final AuthController auth = AuthScope.of(context);
    final String email = auth.user?.email ?? '';
    final String username = auth.user?.username ?? '';

    return SettingsPage(
      title: 'Votre compte',
      children: [
        SettingsGroup(
          title: 'Coordonnées',
          children: [
            SettingsTile(
              icon: Icons.alternate_email,
              title: 'Adresse e-mail',
              subtitle: email,
              onTap: () => _sheet(
                context,
                EditFieldSheet(
                  title: 'Modifier : Adresse e-mail',
                  label: 'Adresse e-mail',
                  initialValue: email,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  validator: auth.validateEmailChange,
                  onSave: (v) {
                    if (auth.updateEmail(v)) {
                      showConfirmLoop(context,
                          message: 'Adresse e-mail mise à jour.');
                    }
                  },
                ),
              ),
            ),
            SettingsTile(
              icon: Icons.person_outline,
              title: 'Nom d’utilisateur',
              subtitle: username.isEmpty ? 'Non défini' : username,
              onTap: () => _sheet(
                context,
                EditFieldSheet(
                  title: 'Modifier : Nom d’utilisateur',
                  label: 'Nom d’utilisateur',
                  initialValue: username,
                  validator: auth.validateUsernameChange,
                  onSave: (v) {
                    if (auth.updateUsername(v)) {
                      showConfirmLoop(context,
                          message: 'Nom d’utilisateur mis à jour.');
                    }
                  },
                ),
              ),
            ),
            SettingsTile(
              icon: Icons.phone_outlined,
              title: 'Numéro de téléphone',
              subtitle: c.contactPhone,
              onTap: () => _sheet(
                context,
                EditFieldSheet(
                  title: 'Modifier : Téléphone',
                  label: 'Numéro de téléphone',
                  initialValue: c.contactPhone,
                  keyboardType: TextInputType.phone,
                  onSave: (v) {
                    c.setContactPhone(v);
                    showConfirmLoop(context,
                        message: 'Numéro de téléphone mis à jour.');
                  },
                ),
              ),
            ),
          ],
        ),
        SettingsGroup(
          title: 'Sécurité du compte',
          children: [
            SettingsTile(
              icon: Icons.key_outlined,
              title: 'Mot de passe',
              subtitle: 'Modifier votre mot de passe',
              onTap: () => _sheet(
                context,
                ChangePasswordSheet(
                  onDone: () => showConfirmLoop(context,
                      message: 'Mot de passe mis à jour.'),
                ),
              ),
            ),
            SettingsTile(
              icon: Icons.person_outline,
              title: 'Informations personnelles',
              subtitle: 'Nom, prénom, âge, adresse, photo',
              onTap: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ],
    );
  }
}
