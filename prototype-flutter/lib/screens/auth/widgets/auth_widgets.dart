import 'package:flutter/material.dart';

import '../../../core/design_tokens.dart';
import '../../../state/auth_controller.dart';

/// Gabarit des écrans d'accès : fond dégradé, carte centrée, en-tête et champ
/// d'erreur communs. Le contenu défile pour rester utilisable sur petit écran.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.content,
    this.leading,
    this.footer,
  });

  final String title;
  final String subtitle;
  final List<Widget> content;
  final Widget? leading;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final bool isLight = Theme.of(context).brightness == Brightness.light;

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: isLight
              ? const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFE3F0FD), DesignTokens.surface, Color(0xFFF7FBFF)],
                )
              : const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [DesignTokens.darkPanel, Color(0xFF0B1B2E)],
                ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(DesignTokens.pageGutter),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (leading != null) ...[leading!, const SizedBox(height: 18)],
                    Container(
                      decoration: BoxDecoration(
                        color: isLight ? DesignTokens.card : DesignTokens.darkCard,
                        borderRadius: BorderRadius.circular(DesignTokens.sheetRadius),
                        border: Border.all(color: DesignTokens.cardBorder),
                        boxShadow: DesignTokens.softShadow,
                      ),
                      padding: const EdgeInsets.fromLTRB(22, 24, 22, 22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            title,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 23,
                              fontWeight: FontWeight.w800,
                              color: isLight
                                  ? DesignTokens.ink
                                  : const Color(0xFFEAF2FA),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            subtitle,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 13.5,
                              height: 1.35,
                              color: DesignTokens.inkSecondary,
                            ),
                          ),
                          const SizedBox(height: 20),
                          ...content,
                        ],
                      ),
                    ),
                    if (footer != null) ...[const SizedBox(height: 16), footer!],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Logo de la marque, réutilisé en en-tête des écrans d'accès : emblème
/// mairie (fronton + colonnes) sur une ligne de transport, dessiné en vectoriel.
class AuthLogo extends StatelessWidget {
  const AuthLogo({super.key, this.size = 62});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: DesignTokens.primaryGradient,
        borderRadius: BorderRadius.circular(size * 0.32),
        boxShadow: DesignTokens.softShadow,
      ),
      child: CustomPaint(
        size: Size.square(size),
        painter: const _BrandMarkPainter(accent: DesignTokens.primary),
      ),
    );
  }
}

/// Trace l'emblème CiteConnect dans une boîte de 64 unités, centrée avec
/// marge, en blanc sur le dégradé du conteneur.
class _BrandMarkPainter extends CustomPainter {
  const _BrandMarkPainter({required this.accent});

  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    const double box = 64;
    final double pad = size.shortestSide * 0.17;
    final double scale = (size.shortestSide - pad * 2) / box;
    canvas.translate(pad, pad);
    canvas.scale(scale);

    final Paint fill = Paint()
      ..color = Colors.white
      ..isAntiAlias = true;
    final Paint line = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    // Fronton de la mairie.
    final Path pediment = Path()
      ..moveTo(32, 12)
      ..lineTo(47, 21)
      ..lineTo(17, 21)
      ..close();
    canvas.drawPath(pediment, fill);

    // Colonnes et socle.
    line.strokeWidth = 3.4;
    canvas.drawLine(const Offset(20, 24), const Offset(20, 32), line);
    canvas.drawLine(const Offset(32, 24), const Offset(32, 32), line);
    canvas.drawLine(const Offset(44, 24), const Offset(44, 32), line);
    canvas.drawLine(const Offset(16, 35), const Offset(48, 35), line);

    // Ligne de transport en courbe + arrêt.
    line.strokeWidth = 4.2;
    final Path route = Path()
      ..moveTo(18, 50)
      ..cubicTo(24, 44, 40, 44, 46, 50);
    canvas.drawPath(route, line);
    canvas.drawCircle(const Offset(45, 49), 4.6, fill);
    canvas.drawCircle(
      const Offset(45, 49),
      2,
      Paint()
        ..color = accent
        ..isAntiAlias = true,
    );
  }

  @override
  bool shouldRepaint(covariant _BrandMarkPainter oldDelegate) =>
      oldDelegate.accent != accent;
}

/// Champ de saisie des formulaires d'accès, avec bascule d'affichage du mot
/// de passe et validation à la demande.
class AuthField extends StatefulWidget {
  const AuthField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.icon,
    this.obscure = false,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.validator,
    this.autofill,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final IconData? icon;
  final bool obscure;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final String? Function(String?)? validator;
  final String? autofill;

  @override
  State<AuthField> createState() => _AuthFieldState();
}

class _AuthFieldState extends State<AuthField> {
  bool _hidden = true;
  String? _error;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFormField(
            controller: widget.controller,
            obscureText: widget.obscure && _hidden,
            keyboardType: widget.keyboardType,
            textInputAction: widget.textInputAction,
            autofillHints: widget.autofill == null ? null : [widget.autofill!],
            validator: (v) {
              final String? e = widget.validator?.call(v);
              setState(() => _error = e);
              return e;
            },
            decoration: InputDecoration(
              labelText: widget.label,
              hintText: widget.hint,
              prefixIcon: widget.icon == null
                  ? null
                  : Icon(widget.icon, size: 19, color: DesignTokens.inkMuted),
              suffixIcon: widget.obscure
                  ? IconButton(
                      key: Key('toggle-${widget.label}'),
                      icon: Icon(
                        _hidden ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                        size: 19,
                      ),
                      onPressed: () => setState(() => _hidden = !_hidden),
                    )
                  : null,
              errorText: _error,
              filled: true,
              fillColor: Theme.of(context).brightness == Brightness.light
                  ? DesignTokens.surface
                  : DesignTokens.darkPanel,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(DesignTokens.cardRadius),
                borderSide: BorderSide.none,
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
          ),
        ],
      ),
    );
  }
}

/// Message d'erreur global d'une tentative d'accès.
class AuthError extends StatelessWidget {
  const AuthError({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        key: const Key('auth-error'),
        decoration: BoxDecoration(
          color: DesignTokens.danger.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: DesignTokens.danger.withValues(alpha: 0.35)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            const Icon(Icons.error_outline, size: 18, color: DesignTokens.danger),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(fontSize: 12.5, color: DesignTokens.danger, height: 1.3),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Séparateur « ou continuer avec ».
class AuthDivider extends StatelessWidget {
  const AuthDivider({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          const Expanded(child: Divider(color: DesignTokens.divider)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              label,
              style: const TextStyle(fontSize: 12, color: DesignTokens.inkMuted),
            ),
          ),
          const Expanded(child: Divider(color: DesignTokens.divider)),
        ],
      ),
    );
  }
}

/// Bouton de fournisseur d'identité (Google, Apple) ou e-mail.
class AuthMethodButton extends StatelessWidget {
  const AuthMethodButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.trailing,
    this.enabled = true,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final Widget? trailing;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final bool isLight = Theme.of(context).brightness == Brightness.light;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: OutlinedButton(
        onPressed: enabled ? onTap : null,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(50),
          backgroundColor: isLight ? DesignTokens.card : DesignTokens.darkPanel,
          side: const BorderSide(color: DesignTokens.divider),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DesignTokens.cardRadius),
          ),
          foregroundColor: isLight ? DesignTokens.ink : const Color(0xFFEAF2FA),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 20, color: isLight ? DesignTokens.ink : Colors.white),
              const SizedBox(width: 10),
            ],
            if (trailing != null) ...[
              trailing!,
              const SizedBox(width: 10),
            ],
            Flexible(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600))),
          ],
        ),
      ),
    );
  }
}

/// Marque « G » multicolore, sans asset externe.
class GoogleGlyph extends StatelessWidget {
  const GoogleGlyph({super.key, this.size = 19});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Text(
      'G',
      style: TextStyle(
        fontSize: size,
        fontWeight: FontWeight.w800,
        color: const Color(0xFF4285F4),
        fontFamilyFallback: const ['Roboto', 'Arial'],
      ),
    );
  }
}

/// Bouton principal des formulaires, avec spinner pendant la latence simulée.
class AuthSubmit extends StatelessWidget {
  const AuthSubmit({
    super.key,
    required this.label,
    required this.onPressed,
    this.busy = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: busy ? null : onPressed,
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(50),
        backgroundColor: DesignTokens.primary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DesignTokens.cardRadius),
        ),
      ),
      child: busy
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white),
            )
          : Text(label, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700)),
    );
  }
}

/// Lien d bascule entre connexion et inscription.
class AuthSwitchLink extends StatelessWidget {
  const AuthSwitchLink({super.key, required this.question, required this.action, required this.onTap});

  final String question;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 4,
      runSpacing: 0,
      children: [
        Text(question, style: const TextStyle(fontSize: 13, color: DesignTokens.inkSecondary)),
        TextButton(
          onPressed: onTap,
          style: TextButton.styleFrom(
            foregroundColor: DesignTokens.primary,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            visualDensity: VisualDensity.compact,
          ),
          child: Text(action, style: const TextStyle(fontWeight: FontWeight.w700)),
        ),
      ],
    );
  }
}

/// Pied de page de confidentialité des écrans d'accès.
class AuthLegalNote extends StatelessWidget {
  const AuthLegalNote({super.key});

  @override
  Widget build(BuildContext context) {
    return const Text(
      'Prototype : les comptes restent en mémoire de l’appareil. Aucune donnée réelle n’est envoyée.',
      textAlign: TextAlign.center,
      style: TextStyle(fontSize: 11.5, height: 1.35, color: DesignTokens.inkMuted),
    );
  }
}

/// Libellé du fournisseur, réutilisé par les écrans.
String authMethodLabel(AuthMethod m) => switch (m) {
      AuthMethod.email => 'E-mail',
      AuthMethod.google => 'Google',
      AuthMethod.apple => 'Apple',
    };
