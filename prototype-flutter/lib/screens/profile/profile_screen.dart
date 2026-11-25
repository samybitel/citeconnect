import 'package:flutter/material.dart';

import '../../core/design_tokens.dart';
import '../../models/citizen_profile.dart';
import '../../state/social_controller.dart';
import '../../widgets/cite_avatar.dart';
import 'widgets/profile_sections.dart';
import 'widgets/profile_sheets.dart';

/// Page « profil public » : première page de l'onglet Mon Compte.
/// Tout le contenu (bio, emploi, compteurs, expériences, activités, intérêts,
/// à la une) est fourni et éditable par l'utilisateur via le [SocialController]
/// et démarre vide. Le bouton « Informations sur la personne » (haut droite)
/// ouvre le Mon Compte privé.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.profile,
    required this.social,
    required this.onOpenInfo,
  });

  final CitizenProfile profile;
  final SocialController social;
  final VoidCallback onOpenInfo;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    widget.social.recordView();
  }

  String get _handle {
    final h = widget.social.handle.trim();
    if (h.isNotEmpty) return h;
    final p = widget.profile;
    final name = [p.firstName, p.lastName]
        .where((part) => part.trim().isNotEmpty)
        .join('.');
    return name.toLowerCase().replaceAll(RegExp(r'\s+'), '');
  }

  void _editProfile() => showProfileSheet(context, widget.social);

  @override
  Widget build(BuildContext context) {
    final bool isLight = Theme.of(context).brightness == Brightness.light;

    return ListenableBuilder(
      listenable: widget.social,
      builder: (context, _) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
            child: Row(
              children: [
                CiteAvatar(
                    initials: widget.profile.initials,
                    photoAsset: widget.profile.photoAsset,
                    size: 32),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _handle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color:
                          isLight ? DesignTokens.ink : const Color(0xFFEAF2FA),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Material(
                  color: isLight
                      ? DesignTokens.primarySoft
                      : DesignTokens.darkPanel,
                  borderRadius: BorderRadius.circular(DesignTokens.pillRadius),
                  child: InkWell(
                    key: const Key('open-person-info'),
                    onTap: widget.onOpenInfo,
                    borderRadius:
                        BorderRadius.circular(DesignTokens.pillRadius),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.badge_outlined,
                              size: 16, color: DesignTokens.primary),
                          const SizedBox(width: 6),
                          Text(
                            'Informations sur la personne',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: isLight
                                  ? DesignTokens.primaryDeep
                                  : DesignTokens.accentLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                DesignTokens.pageGutter,
                4,
                DesignTokens.pageGutter,
                DesignTokens.gapSection,
              ),
              children: [
                ProfileHeader(
                  profile: widget.profile,
                  social: widget.social,
                  onEditProfile: _editProfile,
                ),
                const SizedBox(height: DesignTokens.gapSection),
                HighlightsRow(social: widget.social),
                const SizedBox(height: DesignTokens.gapSection),
                StatsCard(social: widget.social),
                const SizedBox(height: DesignTokens.gapSection),
                SuggestionsRow(social: widget.social),
                const SizedBox(height: DesignTokens.gapSection),
                ExperienceList(social: widget.social),
                const SizedBox(height: DesignTokens.gapSection),
                ActivityFeed(social: widget.social),
                const SizedBox(height: DesignTokens.gapSection),
                InterestsChips(social: widget.social),
                const SizedBox(height: DesignTokens.gapSection),
                AboutCard(
                  profile: widget.profile,
                  social: widget.social,
                  onEdit: _editProfile,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
