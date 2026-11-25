import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../models/citizen_profile.dart';
import '../state/auth_controller.dart';
import '../state/social_controller.dart';
import '../widgets/cite_tab_bar.dart';
import 'mon_compte/mon_compte_screen.dart';
import 'profile/profile_screen.dart';
import 'services/services_home_screen.dart';
import 'transport/transport_home_screen.dart';

/// Coquille racine : porte l'état du citoyen et la barre d'onglets.
/// L'onglet Mon Compte ouvre d'abord le profil public ; « Informations sur la
/// personne » (haut droite du profil) révèle le Mon Compte privé.
class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  late CitizenProfile _profile;
  late final SocialController _social;
  CiteTab _tab = CiteTab.transport;
  bool _showAccountInfo = false;
  bool _identityInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final AuthUser? user = AuthScope.of(context).user;
    if (_identityInitialized) {
      _social.handle = user?.username ?? '';
      return;
    }
    _profile = MockData.citizen().copyWith(
      firstName: user?.firstName ?? 'Léo',
      lastName: user?.lastName ?? 'Martin',
    );
    _social = SocialController(handle: user?.username ?? '');
    _identityInitialized = true;
  }

  @override
  void dispose() {
    _social.dispose();
    super.dispose();
  }

  void _updateProfile(CitizenProfile profile) {
    setState(() => _profile = profile);
    AuthScope.of(context)
        .updateName('${profile.firstName} ${profile.lastName}'.trim());
  }

  void _updateUsername(String username) {
    final AuthController auth = AuthScope.of(context);
    if (!auth.updateUsername(username)) return;
    _social.updateProfile(handle: AuthController.normalizeUsername(username));
  }

  void _select(CiteTab tab) {
    setState(() {
      _tab = tab;
      // Revenir sur Mon Compte repart toujours du profil public.
      if (tab == CiteTab.monCompte) _showAccountInfo = false;
    });
  }

  Widget _body() {
    switch (_tab) {
      case CiteTab.transport:
        return TransportHomeScreen(firstName: _profile.firstName);
      case CiteTab.servicePublic:
        return const ServicesHomeScreen();
      case CiteTab.monCompte:
        return _showAccountInfo
            ? MonCompteScreen(
                profile: _profile,
                username: _social.handle,
                onProfileChanged: _updateProfile,
                onUsernameChanged: _updateUsername,
                onBack: () => setState(() => _showAccountInfo = false),
              )
            : ProfileScreen(
                profile: _profile,
                social: _social,
                onOpenInfo: () => setState(() => _showAccountInfo = true),
              );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 240),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.02),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                ),
                child: KeyedSubtree(
                  key: ValueKey('${_tab.name}-$_showAccountInfo'),
                  child: _body(),
                ),
              ),
            ),
            CiteTabBar(active: _tab, onSelect: _select),
          ],
        ),
      ),
    );
  }
}
