import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core/cite_connect_theme.dart';
import 'screens/auth/auth_gate.dart';
import 'state/auth_controller.dart';
import 'state/settings_controller.dart';

void main() => runApp(const CiteConnectApp());

/// Point d'entrée : l'accès (bienvenue / connexion / inscription) puis le
/// shell racine. [SettingsController] pilote thème et taille du texte,
/// [AuthController] la session ; [startSignedIn] ouvre l'app directement
/// pour les parcours déjà authentifiés (tests) et [demoPassword] fournit le
/// mot de passe de démonstration sans le faire figurer dans le code.
class CiteConnectApp extends StatefulWidget {
  const CiteConnectApp({super.key, this.startSignedIn = false, this.demoPassword});

  final bool startSignedIn;
  final String? demoPassword;

  @override
  State<CiteConnectApp> createState() => _CiteConnectAppState();
}

class _CiteConnectAppState extends State<CiteConnectApp> {
  final SettingsController _settings = SettingsController();
  late final AuthController _auth = AuthController(
    demoPassword: widget.demoPassword,
    session: widget.startSignedIn
        ? const AuthUser(
            name: 'Léo Martin',
            email: AuthController.demoEmail,
            method: AuthMethod.email,
          )
        : null,
  );

  @override
  void dispose() {
    _settings.dispose();
    _auth.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SettingsScope(
      controller: _settings,
      child: AuthScope(
        controller: _auth,
        child: ListenableBuilder(
          listenable: _settings,
          builder: (context, _) => MaterialApp(
            title: 'CiteConnect',
            debugShowCheckedModeBanner: false,
            theme: CiteConnectTheme.light,
            darkTheme: CiteConnectTheme.dark,
            themeMode: _settings.materialThemeMode,
            home: const AuthGate(),
            builder: (context, child) {
              final Brightness brightness = Theme.of(context).brightness;
              return MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: TextScaler.linear(_settings.textScale),
                  disableAnimations: _settings.reduceMotion,
                ),
                child: AnnotatedRegion<SystemUiOverlayStyle>(
                  value: CiteConnectTheme.systemChromeFor(brightness),
                  child: child ?? const SizedBox.shrink(),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}