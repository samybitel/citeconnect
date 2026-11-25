import 'package:flutter/material.dart';

import '../../state/auth_controller.dart';
import '../../widgets/confirm_loop.dart';
import '../root_shell.dart';
import 'welcome_screen.dart';

/// Porte d'entrée de l'app : l'onboarding tant qu'aucune session n'existe,
/// l'application complète une fois connecté.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool? _lastSignedIn;
  bool _firstBuild = true;

  @override
  Widget build(BuildContext context) {
    final AuthController auth = AuthScope.of(context);
    final bool signedIn = auth.isSignedIn;

    if (_firstBuild) {
      _firstBuild = false;
      _lastSignedIn = signedIn;
    } else if (signedIn != _lastSignedIn) {
      final String name = auth.user?.firstName ?? '';
      _lastSignedIn = signedIn;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        // Les écrans empilés (accès ou app) n'ont plus de sens : on revient
        // à la racine, qui affiche désormais la bonne page.
        Navigator.of(context, rootNavigator: true).popUntil((route) => route.isFirst);
        if (signedIn) showConfirmLoop(context, message: 'Bienvenue, $name');
      });
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 320),
      switchInCurve: Curves.easeOutCubic,
      child: signedIn
          ? const RootShell(key: ValueKey('app'))
          : const WelcomeScreen(key: ValueKey('auth')),
    );
  }
}
