import 'package:flutter/material.dart';

import '../../core/design_tokens.dart';
import '../../state/auth_controller.dart';
import '../../widgets/confirm_loop.dart';
import '../../widgets/sheet_scaffold.dart';
import 'signup_screen.dart';
import 'widgets/auth_widgets.dart';

/// Connexion : e-mail + mot de passe, ou reprise via Google / Apple.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    await AuthScope.of(context)
        .signIn(email: _email.text, password: _password.text);
  }

  Future<void> _withMethod(AuthMethod method) =>
      AuthScope.of(context).signInWith(method);

  void _useDemo() {
    _email.text = AuthController.demoEmail;
    _password.text = AuthScope.of(context).demoPassword;
    _form.currentState?.validate();
  }

  void _openSignup() {
    Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
      builder: (_) => const SignupScreen(),
    ));
  }

  void _forgotPassword() {
    final TextEditingController mail = TextEditingController(text: _email.text);
    final AuthController auth = AuthScope.of(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(DesignTokens.sheetRadius)),
      ),
      builder: (sheetContext) => SheetScaffold(
        title: 'Mot de passe oublié',
        subtitle: 'Nous envoyons un lien de réinitialisation à votre adresse.',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AuthField(
              controller: mail,
              label: 'Adresse e-mail',
              icon: Icons.alternate_email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              validator: AuthController.validateEmail,
            ),
            const SizedBox(height: 6),
            SheetActions(
              onCancel: () => Navigator.of(sheetContext).pop(),
              confirmLabel: 'Envoyer',
              onConfirm: () async {
                final String value = mail.text;
                Navigator.of(sheetContext).pop();
                await auth.requestReset(value);
                if (!mounted) return;
                showConfirmLoop(
                  context,
                  message:
                      'Si un compte existe, un lien a été préparé pour ${value.trim()}.',
                );
              },
            ),
          ],
        ),
      ),
    ).whenComplete(mail.dispose);
  }

  @override
  Widget build(BuildContext context) {
    final AuthController auth = AuthScope.of(context);

    return ListenableBuilder(
      listenable: auth,
      builder: (context, _) => AuthScaffold(
        title: 'Connexion',
        subtitle: 'Retrouvez vos titres, vos démarches et votre profil.',
        leading: const Column(
          children: [AuthLogo(size: 52), SizedBox(height: 10)],
        ),
        content: [
          if (auth.error != null) AuthError(message: auth.error!),
          Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AuthField(
                  controller: _email,
                  label: 'Adresse e-mail',
                  hint: AuthController.demoEmail,
                  icon: Icons.alternate_email,
                  keyboardType: TextInputType.emailAddress,
                  autofill: AutofillHints.email,
                  validator: AuthController.validateEmail,
                ),
                AuthField(
                  controller: _password,
                  label: 'Mot de passe',
                  hint: '••••••••',
                  icon: Icons.lock_outline,
                  obscure: true,
                  textInputAction: TextInputAction.done,
                  autofill: AutofillHints.password,
                  validator: AuthController.validatePassword,
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: auth.isBusy ? null : _forgotPassword,
                    style: TextButton.styleFrom(
                      foregroundColor: DesignTokens.primary,
                      padding: EdgeInsets.zero,
                    ),
                    child: const Text('Mot de passe oublié ?',
                        style: TextStyle(fontSize: 12.5)),
                  ),
                ),
                const SizedBox(height: 6),
                AuthSubmit(
                  label: 'Se connecter',
                  busy: auth.isBusy,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
          const AuthDivider(label: 'ou continuer avec'),
          AuthMethodButton(
            label: 'Continuer avec Google',
            trailing: const GoogleGlyph(),
            enabled: !auth.isBusy,
            onTap: () => _withMethod(AuthMethod.google),
          ),
          AuthMethodButton(
            label: 'Continuer avec Apple',
            icon: Icons.apple,
            enabled: !auth.isBusy,
            onTap: () => _withMethod(AuthMethod.apple),
          ),
          const SizedBox(height: 4),
          AuthSwitchLink(
            question: 'Pas encore de compte ?',
            action: 'Inscrivez-vous',
            onTap: _openSignup,
          ),
        ],
        footer: Column(
          children: [
            if (auth.hasDemoAccount) ...[
              _DemoHint(onUse: _useDemo),
              const SizedBox(height: 10),
            ],
            const AuthLegalNote(),
          ],
        ),
      ),
    );
  }
}

/// Remplit le compte local de démonstration sans afficher son mot de passe.
class _DemoHint extends StatelessWidget {
  const _DemoHint({required this.onUse});

  final VoidCallback onUse;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: DesignTokens.primarySoft,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        key: const Key('use-demo-account'),
        onTap: onUse,
        borderRadius: BorderRadius.circular(14),
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Icon(Icons.info_outline,
                  size: 17, color: DesignTokens.primaryDeep),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Utiliser le compte de démonstration',
                  style: TextStyle(
                      fontSize: 12,
                      color: DesignTokens.primaryDeep,
                      height: 1.3),
                ),
              ),
              Icon(Icons.arrow_forward_rounded,
                  size: 16, color: DesignTokens.primaryDeep),
            ],
          ),
        ),
      ),
    );
  }
}
