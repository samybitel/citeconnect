import 'package:flutter/material.dart';

import '../../core/design_tokens.dart';
import '../../state/auth_controller.dart';
import 'login_screen.dart';
import 'widgets/auth_widgets.dart';

/// Création de compte : identité de base, mot de passe confirmé, consentement,
/// ou reprise via Google / Apple.
class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirm = TextEditingController();
  bool _accepted = false;
  bool _termsMissing = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final bool valid = _form.currentState?.validate() ?? false;
    if (!valid) return;
    if (!_accepted) {
      setState(() => _termsMissing = true);
      return;
    }
    await AuthScope.of(context)
        .signUp(name: _name.text, email: _email.text, password: _password.text);
  }

  void _openLogin() {
    Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
      builder: (_) => const LoginScreen(),
    ));
  }

  int get _score {
    final String p = _password.text;
    int s = 0;
    if (p.length >= 6) s++;
    if (p.length >= 10) s++;
    if (RegExp(r'[A-Z]').hasMatch(p) && RegExp(r'[a-z]').hasMatch(p)) s++;
    if (RegExp(r'[0-9]').hasMatch(p)) s++;
    return s.clamp(0, 4);
  }

  @override
  Widget build(BuildContext context) {
    final AuthController auth = AuthScope.of(context);

    return ListenableBuilder(
      listenable: auth,
      builder: (context, _) => AuthScaffold(
        title: 'Créer un compte',
        subtitle: 'Deux minutes suffisent pour retrouver vos démarches '
            'et vos titres sur tous vos appareils.',
        leading: const Column(
          children: [AuthLogo(size: 52), SizedBox(height: 10)],
        ),
        content: [
          if (auth.error != null)
            AuthError(message: auth.error!)
          else if (_termsMissing)
            const AuthError(message: 'Acceptez les conditions pour continuer.'),
          Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AuthField(
                  controller: _name,
                  label: 'Nom complet',
                  hint: 'Léo Martin',
                  icon: Icons.person_outline,
                  autofill: AutofillHints.name,
                  validator: AuthController.validateName,
                ),
                AuthField(
                  controller: _email,
                  label: 'Adresse e-mail',
                  hint: 'vous@exemple.fr',
                  icon: Icons.alternate_email,
                  keyboardType: TextInputType.emailAddress,
                  autofill: AutofillHints.email,
                  validator: AuthController.validateEmail,
                ),
                AuthField(
                  controller: _password,
                  label: 'Mot de passe',
                  icon: Icons.lock_outline,
                  obscure: true,
                  textInputAction: TextInputAction.done,
                  autofill: AutofillHints.newPassword,
                  validator: AuthController.validateNewPassword,
                ),
                _StrengthBar(score: _score),
                AuthField(
                  controller: _confirm,
                  label: 'Confirmer le mot de passe',
                  icon: Icons.lock_reset_outlined,
                  obscure: true,
                  textInputAction: TextInputAction.done,
                  validator: (v) => v == _password.text
                      ? null
                      : 'Les mots de passe diffèrent.',
                ),
                _TermsCheckbox(
                  value: _accepted,
                  onChanged: (v) => setState(() {
                    _accepted = v ?? false;
                    if (_accepted) _termsMissing = false;
                  }),
                ),
                const SizedBox(height: 10),
                AuthSubmit(
                  label: 'Créer mon compte',
                  busy: auth.isBusy,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
          const AuthDivider(label: 'ou s’inscrire avec'),
          AuthMethodButton(
            label: 'Continuer avec Google',
            trailing: const GoogleGlyph(),
            enabled: !auth.isBusy,
            onTap: () => auth.signInWith(AuthMethod.google),
          ),
          AuthMethodButton(
            label: 'Continuer avec Apple',
            icon: Icons.apple,
            enabled: !auth.isBusy,
            onTap: () => auth.signInWith(AuthMethod.apple),
          ),
          const SizedBox(height: 4),
          AuthSwitchLink(
            question: 'Déjà inscrit ?',
            action: 'Connectez-vous',
            onTap: _openLogin,
          ),
        ],
        footer: const AuthLegalNote(),
      ),
    );
  }
}

/// Indicateur de robustesse du mot de passe, sans dépendance externe.
class _StrengthBar extends StatelessWidget {
  const _StrengthBar({required this.score});

  final int score;

  static const List<Color> _colors = [
    DesignTokens.danger,
    DesignTokens.warning,
    DesignTokens.info,
    DesignTokens.success,
  ];

  static const List<String> _labels = ['Faible', 'Moyen', 'Bon', 'Excellent'];

  @override
  Widget build(BuildContext context) {
    final int index = (score - 1).clamp(0, 3);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          for (int i = 0; i < 4; i++)
            Expanded(
              child: Container(
                height: 4,
                margin: EdgeInsets.only(right: i == 3 ? 0 : 4),
                decoration: BoxDecoration(
                  color: i < score ? _colors[index] : DesignTokens.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          const SizedBox(width: 8),
          SizedBox(
            width: 66,
            child: Text(
              score == 0 ? '—' : _labels[index],
              style: const TextStyle(
                  fontSize: 11.5, color: DesignTokens.inkSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

/// Case à cocher des conditions d'utilisation.
class _TermsCheckbox extends StatelessWidget {
  const _TermsCheckbox({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool?> onChanged;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      key: const Key('accept-terms'),
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.only(top: 2),
        child: Row(
          children: [
            Checkbox(
                value: value,
                onChanged: onChanged,
                visualDensity: VisualDensity.compact),
            const SizedBox(width: 4),
            const Expanded(
              child: Text(
                'J’accepte les conditions d’utilisation et la politique de confidentialité.',
                style: TextStyle(
                    fontSize: 12.5,
                    height: 1.3,
                    color: DesignTokens.inkSecondary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
