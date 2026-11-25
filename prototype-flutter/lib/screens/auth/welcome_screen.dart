import 'package:flutter/material.dart';

import '../../core/design_tokens.dart';
import '../../state/auth_controller.dart';
import 'login_screen.dart';
import 'signup_screen.dart';
import 'widgets/auth_widgets.dart';

/// Première page du site : présentation du service et choix du mode d'entrée.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final bool isLight = Theme.of(context).brightness == Brightness.light;
    final AuthController auth = AuthScope.of(context);

    return AuthScaffold(
      title: 'Bienvenue sur CiteConnect',
      subtitle: 'Vos titres de transport, vos démarches et votre identité '
          'numérique au même endroit.',
      leading: Column(
        children: [
          const AuthLogo(),
          const SizedBox(height: 12),
          Text(
            'CiteConnect',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
              color: isLight ? DesignTokens.ink : const Color(0xFFEAF2FA),
            ),
          ),
        ],
      ),
      content: [
        const _BenefitRow(
          icon: Icons.directions_bus_outlined,
          title: 'Transport en direct',
          detail: 'Départs, titres dématérialisés et trajets enregistrés.',
        ),
        const _BenefitRow(
          icon: Icons.account_balance_outlined,
          title: 'Démarches publiques',
          detail: 'Suivez vos dossiers et vos rendez-vous en une ligne.',
        ),
        const _BenefitRow(
          icon: Icons.verified_user_outlined,
          title: 'Identité vérifiée',
          detail: 'CNI et passeport conservés localement, partage maîtrisé.',
        ),
        const SizedBox(height: 18),
        AuthSubmit(
          label: 'Créer un compte',
          onPressed: () => _open(context, const SignupScreen()),
        ),
        const SizedBox(height: 10),
        AuthMethodButton(
          label: 'Se connecter',
          icon: Icons.login_rounded,
          onTap: () => _open(context, const LoginScreen()),
        ),
        const AuthDivider(label: 'ou'),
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
      ],
      footer: const Column(
        children: [
          AuthLegalNote(),
          SizedBox(height: 8),
          Text(
            'En continuant, vous acceptez les conditions d’utilisation.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11.5, color: DesignTokens.inkMuted),
          ),
        ],
      ),
    );
  }
}

class _BenefitRow extends StatelessWidget {
  const _BenefitRow({required this.icon, required this.title, required this.detail});

  final IconData icon;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final bool isLight = Theme.of(context).brightness == Brightness.light;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isLight ? DesignTokens.primarySoft : DesignTokens.darkPanel,
              borderRadius: BorderRadius.circular(DesignTokens.iconTileRadius),
            ),
            child: Icon(icon, size: 20, color: DesignTokens.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  detail,
                  style: const TextStyle(
                    fontSize: 12.5,
                    height: 1.3,
                    color: DesignTokens.inkSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
