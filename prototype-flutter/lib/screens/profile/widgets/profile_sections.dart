import 'package:flutter/material.dart';

import '../../../core/design_tokens.dart';
import '../../../models/citizen_profile.dart';
import '../../../models/social_models.dart';
import '../../../state/social_controller.dart';
import '../../../widgets/cite_avatar.dart';
import '../../../widgets/confirm_loop.dart';
import 'profile_sheets.dart';

// Sections du profil public. Tout le contenu provient du [SocialController]
// (créé par l'utilisateur, démarré vide) ; chaque section propose création,
// édition et suppression, et un état vide explicite quand rien n'existe.

/// En-tête « façon Instagram » : bandeau, avatar cerclé, compteurs tapables,
/// bio et actions. Le contenu professionnel est éditable via le sheet profil.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    super.key,
    required this.profile,
    required this.social,
    required this.onEditProfile,
  });

  final CitizenProfile profile;
  final SocialController social;
  final VoidCallback onEditProfile;

  @override
  Widget build(BuildContext context) {
    final orgLine = [social.company, social.sector].where((e) => e.isNotEmpty).join(' · ');
    final hasJob = social.jobTitle.isNotEmpty;
    final hasBio = social.bio.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Container(
              height: 96,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(DesignTokens.cardRadius),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF3E97F0), Color(0xFF7FB8F2), Color(0xFFD9EAFB)],
                ),
              ),
            ),
            Positioned(
              bottom: -40,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [DesignTokens.primary, DesignTokens.accentLight],
                  ),
                ),
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: DesignTokens.card,
                  ),
                  child: CiteAvatar(
                    initials: profile.initials,
                    photoAsset: profile.photoAsset,
                    size: 84,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 50),
        Text(
          '${profile.firstName} ${profile.lastName}',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: DesignTokens.ink,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          hasJob ? social.jobTitle : 'Ajoutez votre emploi',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            fontStyle: hasJob ? FontStyle.normal : FontStyle.italic,
            color: hasJob ? DesignTokens.primary : DesignTokens.inkMuted,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          orgLine.isEmpty ? 'Organisation · secteur à compléter' : orgLine,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            fontStyle: orgLine.isEmpty ? FontStyle.italic : FontStyle.normal,
            color: orgLine.isEmpty ? DesignTokens.inkMuted : DesignTokens.inkSecondary,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _StatColumn(
                value: SocialController.formatCount(social.publications),
                label: 'Publications',
                onTap: onEditProfile,
              ),
            ),
            Expanded(
              child: _StatColumn(
                value: SocialController.formatCount(social.followers),
                label: 'Abonnés',
                onTap: onEditProfile,
              ),
            ),
            Expanded(
              child: _StatColumn(
                value: SocialController.formatCount(social.following),
                label: 'Abonnements',
                onTap: onEditProfile,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        const Center(
          child: Text(
            'Touchez un compteur pour le modifier',
            style: TextStyle(fontSize: 10, color: DesignTokens.inkMuted),
          ),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            hasBio ? social.bio : 'Ajoutez une bio pour vous présenter.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              height: 1.45,
              fontStyle: hasBio ? FontStyle.normal : FontStyle.italic,
              color: hasBio ? DesignTokens.inkSecondary : DesignTokens.inkMuted,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: FilledButton(
                onPressed: onEditProfile,
                style: FilledButton.styleFrom(backgroundColor: DesignTokens.primary),
                child: const Text('Modifier le profil'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => showConfirmLoop(context, message: 'Lien du profil copié.'),
                icon: const Icon(Icons.share_outlined, size: 18),
                label: const Text('Partager'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: DesignTokens.primary,
                  side: const BorderSide(color: DesignTokens.sky),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StatColumn extends StatelessWidget {
  const _StatColumn({required this.value, required this.label, required this.onTap});

  final String value;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(DesignTokens.iconTileRadius),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: DesignTokens.ink,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(fontSize: 12, color: DesignTokens.inkSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bulles « à la une » créées par l'utilisateur + bulle d'ajout.
class HighlightsRow extends StatelessWidget {
  const HighlightsRow({super.key, required this.social});

  final SocialController social;

  @override
  Widget build(BuildContext context) {
    final items = social.highlights;
    return SizedBox(
      height: 96,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length + 1,
        separatorBuilder: (_, __) => const SizedBox(width: 16),
        itemBuilder: (context, i) {
          if (i == items.length) {
            return GestureDetector(
              onTap: () => showHighlightSheet(context, social),
              child: SizedBox(
                width: 72,
                child: Column(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: DesignTokens.surface,
                        border: Border.all(color: DesignTokens.sky, width: 1.5),
                      ),
                      child: const Icon(Icons.add, size: 24, color: DesignTokens.primary),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Ajouter',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11, color: DesignTokens.inkSecondary),
                    ),
                  ],
                ),
              ),
            );
          }
          final h = items[i];
          return GestureDetector(
            onTap: () => showHighlightDetail(context, social, h),
            child: SizedBox(
              width: 72,
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [DesignTokens.primary, DesignTokens.accentLight],
                      ),
                    ),
                    child: Container(
                      width: 58,
                      height: 58,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: DesignTokens.primarySoft,
                      ),
                      child: Icon(h.icon, size: 24, color: DesignTokens.primary),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    h.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11, color: DesignTokens.inkSecondary),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Statistiques réelles (vues / recherches / impressions), démarrées à zéro.
class StatsCard extends StatefulWidget {
  const StatsCard({super.key, required this.social});

  final SocialController social;

  @override
  State<StatsCard> createState() => _StatsCardState();
}

class _StatsCardState extends State<StatsCard> {
  bool _month = false;

  @override
  Widget build(BuildContext context) {
    final data = widget.social.stats(_month ? 30 : 7);
    int sum(int Function(StatsPoint) f) => data.fold(0, (a, p) => a + f(p));
    final total = sum((p) => p.views) + sum((p) => p.searches) + sum((p) => p.impressions);

    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Statistiques du profil',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: DesignTokens.ink),
                ),
              ),
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: false, label: Text('7 j')),
                  ButtonSegment(value: true, label: Text('30 j')),
                ],
                selected: {_month},
                onSelectionChanged: (s) => setState(() => _month = s.first),
                style: SegmentedButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  textStyle: const TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: _Metric(label: 'Vues du profil', value: sum((p) => p.views), color: DesignTokens.primary)),
              Expanded(child: _Metric(label: 'Recherches', value: sum((p) => p.searches), color: DesignTokens.success)),
              Expanded(child: _Metric(label: 'Impressions', value: sum((p) => p.impressions), color: DesignTokens.warning)),
            ],
          ),
          const SizedBox(height: 16),
          if (total == 0)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 18),
              child: Text(
                'Aucune donnée pour l’instant.\nVos vues, recherches et impressions apparaîtront ici.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, height: 1.5, color: DesignTokens.inkMuted),
              ),
            )
          else
            SizedBox(
              height: 130,
              child: CustomPaint(painter: _BarsPainter(data)),
            ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value, required this.color});

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$value',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: color),
        ),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 11, color: DesignTokens.inkSecondary)),
      ],
    );
  }
}

class _BarsPainter extends CustomPainter {
  _BarsPainter(this.data);

  final List<StatsPoint> data;

  @override
  void paint(Canvas canvas, Size size) {
    const labelH = 18.0;
    final chartH = size.height - labelH;
    final maxV = data.map((p) => p.views).reduce((a, b) => a > b ? a : b);
    final denom = maxV == 0 ? 1 : maxV;
    final slot = size.width / data.length;
    final barW = slot * 0.5;

    for (var i = 0; i < data.length; i++) {
      final p = data[i];
      final h = (p.views / denom) * (chartH - 12);
      final x = slot * i + (slot - barW) / 2;
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x, 0, barW, chartH), const Radius.circular(6)),
        Paint()..color = DesignTokens.primarySoft,
      );
      if (h > 0) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x, chartH - h, barW, h),
            const Radius.circular(6),
          ),
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [DesignTokens.primary, DesignTokens.accentLight],
            ).createShader(Rect.fromLTWH(x, chartH - h, barW, h)),
        );
      }
      final tp = TextPainter(
        text: TextSpan(
          text: p.label,
          style: const TextStyle(fontSize: 10, color: DesignTokens.inkMuted),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(x + (barW - tp.width) / 2, chartH + 4));
    }
  }

  @override
  bool shouldRepaint(covariant _BarsPainter oldDelegate) => oldDelegate.data != data;
}

/// Recherche de comptes + suggestions, avec suivi persistant.
class SuggestionsRow extends StatefulWidget {
  const SuggestionsRow({super.key, required this.social});

  final SocialController social;

  @override
  State<SuggestionsRow> createState() => _SuggestionsRowState();
}

class _SuggestionsRowState extends State<SuggestionsRow> {
  final TextEditingController _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  List<Person> get _results {
    final q = _query.text.trim().toLowerCase();
    if (q.isEmpty) return widget.social.people;
    return widget.social.people
        .where((p) =>
            p.name.toLowerCase().contains(q) ||
            p.handle.toLowerCase().contains(q) ||
            p.job.toLowerCase().contains(q))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final q = _query.text.trim();
    final results = _results;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionTitle(q.isEmpty ? 'Suggestions pour vous' : 'Résultats pour « $q »'),
        TextField(
          controller: _query,
          onChanged: (v) {
            setState(() {});
            if (v.trim().isNotEmpty) widget.social.recordSearch();
          },
          decoration: InputDecoration(
            hintText: 'Rechercher un compte (nom, @, métier)…',
            prefixIcon: const Icon(Icons.search, size: 20),
            filled: true,
            fillColor: DesignTokens.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(DesignTokens.cardRadius),
              borderSide: const BorderSide(color: DesignTokens.divider),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(DesignTokens.cardRadius),
              borderSide: const BorderSide(color: DesignTokens.divider),
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (results.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text(
              'Aucun compte ne correspond à votre recherche.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: DesignTokens.inkMuted),
            ),
          )
        else
          SizedBox(
            height: 220,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: results.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, i) {
                final p = results[i];
                final following = widget.social.isFollowing(p.id);
                return Container(
                  width: 150,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: DesignTokens.card,
                    borderRadius: BorderRadius.circular(DesignTokens.cardRadius),
                    border: Border.all(color: DesignTokens.cardBorder),
                    boxShadow: DesignTokens.softShadow,
                  ),
                  child: Column(
                    children: [
                      CiteAvatar(initials: p.name[0], photoAsset: p.avatarAsset, size: 56),
                      const SizedBox(height: 8),
                      Text(
                        p.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: DesignTokens.ink),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '@${p.handle}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 10, color: DesignTokens.primary),
                      ),
                      const SizedBox(height: 2),
                      Expanded(
                        child: Text(
                          p.job,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 11, color: DesignTokens.inkSecondary),
                        ),
                      ),
                      Text(
                        '${p.mutual} relations en commun',
                        style: const TextStyle(fontSize: 10, color: DesignTokens.inkMuted),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: following
                            ? OutlinedButton(
                                onPressed: () => widget.social.toggleFollow(p),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: DesignTokens.inkSecondary,
                                  side: const BorderSide(color: DesignTokens.divider),
                                  visualDensity: VisualDensity.compact,
                                ),
                                child: const Text('Suivi ✓', style: TextStyle(fontSize: 12)),
                              )
                            : FilledButton(
                                onPressed: () {
                                  widget.social.toggleFollow(p);
                                  showConfirmLoop(context, message: 'Vous suivez ${p.name}.');
                                },
                                style: FilledButton.styleFrom(
                                  backgroundColor: DesignTokens.primary,
                                  visualDensity: VisualDensity.compact,
                                ),
                                child: const Text('Suivre', style: TextStyle(fontSize: 12)),
                              ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

/// Expériences fournies par l'utilisateur : ajout / édition / suppression.
class ExperienceList extends StatelessWidget {
  const ExperienceList({super.key, required this.social});

  final SocialController social;

  @override
  Widget build(BuildContext context) {
    final items = social.experiences;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeader(
          'Expérience',
          onAdd: () => showExperienceSheet(context, social),
        ),
        if (items.isEmpty)
          _EmptyState(
            message: 'Aucune expérience pour le moment.',
            actionLabel: 'Ajouter une expérience',
            onAction: () => showExperienceSheet(context, social),
          )
        else
          for (final (i, e) in items.indexed) ...[
            GestureDetector(
              onTap: () => showExperienceSheet(context, social, existing: e),
              child: _Card(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        gradient: DesignTokens.primaryGradient,
                        borderRadius: BorderRadius.circular(DesignTokens.iconTileRadius),
                      ),
                      child: Icon(e.icon, size: 20, color: Colors.white),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  e.role,
                                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: DesignTokens.ink),
                                ),
                              ),
                              const Icon(Icons.edit_outlined, size: 15, color: DesignTokens.inkMuted),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            [e.org, e.period].where((s) => s.isNotEmpty).join(' · '),
                            style: const TextStyle(fontSize: 12, color: DesignTokens.inkSecondary),
                          ),
                          if (e.description.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              e.description,
                              style: const TextStyle(fontSize: 12, height: 1.45, color: DesignTokens.inkSecondary),
                            ),
                          ],
                          if (e.tags.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                for (final t in e.tags)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: DesignTokens.primarySoft,
                                      borderRadius: BorderRadius.circular(DesignTokens.pillRadius),
                                    ),
                                    child: Text(
                                      t,
                                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: DesignTokens.primary),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (i < items.length - 1) const SizedBox(height: 12),
          ],
      ],
    );
  }
}

/// Fil d'activité fourni par l'utilisateur, avec « j'aime » persistants.
class ActivityFeed extends StatelessWidget {
  const ActivityFeed({super.key, required this.social});

  final SocialController social;

  IconData _icon(ActivityKind k) => switch (k) {
        ActivityKind.post => Icons.article_outlined,
        ActivityKind.comment => Icons.mode_comment_outlined,
        ActivityKind.reaction => Icons.favorite_border,
      };

  @override
  Widget build(BuildContext context) {
    final items = social.activities;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeader(
          'Activité',
          onAdd: () => showActivitySheet(context, social),
          addLabel: 'Publier',
        ),
        if (items.isEmpty)
          _EmptyState(
            message: 'Aucune activité. Publiez votre première actualité.',
            actionLabel: 'Publier une activité',
            onAction: () => showActivitySheet(context, social),
          )
        else
          _Card(
            child: Column(
              children: [
                for (final (i, a) in items.indexed) ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(_icon(a.kind), size: 18, color: DesignTokens.primary),
                      const SizedBox(width: 10),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => showActivitySheet(context, social, existing: a),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                a.text,
                                style: const TextStyle(fontSize: 13, height: 1.4, color: DesignTokens.ink),
                              ),
                              const SizedBox(height: 2),
                              Text(_timeAgo(a.createdAt), style: const TextStyle(fontSize: 11, color: DesignTokens.inkMuted)),
                            ],
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => social.toggleLike(a.id),
                        child: Row(
                          children: [
                            Icon(
                              social.isLiked(a.id) ? Icons.favorite : Icons.favorite_border,
                              size: 16,
                              color: social.isLiked(a.id) ? DesignTokens.danger : DesignTokens.inkMuted,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${social.likesOf(a)}',
                              style: const TextStyle(fontSize: 12, color: DesignTokens.inkSecondary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (i < items.length - 1)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 10),
                      child: Divider(height: 1, color: DesignTokens.divider),
                    ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

/// Centres d'intérêt fournis par l'utilisateur : ajout / édition / suppression.
class InterestsChips extends StatelessWidget {
  const InterestsChips({super.key, required this.social});

  final SocialController social;

  @override
  Widget build(BuildContext context) {
    final items = social.interests;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeader(
          'Centres d’intérêt',
          onAdd: () => showInterestSheet(context, social),
        ),
        if (items.isEmpty)
          _EmptyState(
            message: 'Aucun centre d’intérêt. Ajoutez ce qui vous passionne.',
            actionLabel: 'Ajouter un centre d’intérêt',
            onAction: () => showInterestSheet(context, social),
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final t in items)
                GestureDetector(
                  onTap: () => showInterestSheet(context, social, existing: t),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: DesignTokens.primarySoft,
                      borderRadius: BorderRadius.circular(DesignTokens.pillRadius),
                      border: Border.all(color: DesignTokens.sky),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(t.icon, size: 15, color: DesignTokens.primary),
                        const SizedBox(width: 6),
                        Text(
                          t.label,
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: DesignTokens.primaryDeep),
                        ),
                      ],
                    ),
                  ),
                ),
              GestureDetector(
                onTap: () => showInterestSheet(context, social),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: DesignTokens.surface,
                    borderRadius: BorderRadius.circular(DesignTokens.pillRadius),
                    border: Border.all(color: DesignTokens.divider),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.add, size: 15, color: DesignTokens.primary),
                      SizedBox(width: 6),
                      Text('Ajouter', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: DesignTokens.inkSecondary)),
                    ],
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}

/// Résumé professionnel éditable (le détail privé vit dans « Mon Compte »).
class AboutCard extends StatelessWidget {
  const AboutCard({super.key, required this.profile, required this.social, required this.onEdit});

  final CitizenProfile profile;
  final SocialController social;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeader('Infos', onAdd: onEdit, addLabel: 'Modifier', addIcon: Icons.edit_outlined),
        GestureDetector(
          onTap: onEdit,
          child: _Card(
            child: Column(
              children: [
                _AboutRow(icon: Icons.work_outline, label: 'Emploi', value: social.jobTitle),
                _AboutRow(icon: Icons.apartment_outlined, label: 'Organisation', value: social.company),
                _AboutRow(icon: Icons.category_outlined, label: 'Secteur', value: social.sector),
                _AboutRow(icon: Icons.school_outlined, label: 'Formation', value: social.education),
                _AboutRow(icon: Icons.home_outlined, label: 'Localisation', value: profile.postalAddress),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _AboutRow extends StatelessWidget {
  const _AboutRow({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final empty = value.isEmpty;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: DesignTokens.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 11, color: DesignTokens.inkMuted)),
                const SizedBox(height: 1),
                Text(
                  empty ? 'Non renseigné' : value,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    fontStyle: empty ? FontStyle.italic : FontStyle.normal,
                    color: empty ? DesignTokens.inkMuted : DesignTokens.ink,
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

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: DesignTokens.sectionHeading,
          fontWeight: FontWeight.w700,
          color: DesignTokens.ink,
        ),
      ),
    );
  }
}

/// Titre de section + action d'ajout / d'édition toujours visible.
class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.text, {required this.onAdd, this.addLabel = 'Ajouter', this.addIcon = Icons.add});

  final String text;
  final VoidCallback onAdd;
  final String addLabel;
  final IconData addIcon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: DesignTokens.sectionHeading,
                fontWeight: FontWeight.w700,
                color: DesignTokens.ink,
              ),
            ),
          ),
          TextButton.icon(
            onPressed: onAdd,
            icon: Icon(addIcon, size: 16),
            label: Text(addLabel, style: const TextStyle(fontSize: 12)),
            style: TextButton.styleFrom(
              foregroundColor: DesignTokens.primary,
              visualDensity: VisualDensity.compact,
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.message, required this.actionLabel, required this.onAction});

  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: Column(
        children: [
          const Icon(Icons.inbox_outlined, size: 28, color: DesignTokens.inkMuted),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: DesignTokens.inkSecondary),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: onAction,
            icon: const Icon(Icons.add, size: 16),
            label: Text(actionLabel, style: const TextStyle(fontSize: 12)),
            style: OutlinedButton.styleFrom(
              foregroundColor: DesignTokens.primary,
              side: const BorderSide(color: DesignTokens.sky),
            ),
          ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bool isLight = Theme.of(context).brightness == Brightness.light;
    return Container(
      padding: const EdgeInsets.all(DesignTokens.cardPadding),
      decoration: BoxDecoration(
        color: isLight ? DesignTokens.card : DesignTokens.darkCard,
        borderRadius: BorderRadius.circular(DesignTokens.cardRadius),
        border: Border.all(color: isLight ? DesignTokens.cardBorder : DesignTokens.darkPanel),
        boxShadow: isLight ? DesignTokens.softShadow : null,
      ),
      child: child,
    );
  }
}

String _timeAgo(DateTime at) {
  final d = DateTime.now().difference(at);
  if (d.inMinutes < 1) return 'à l’instant';
  if (d.inMinutes < 60) return 'il y a ${d.inMinutes} min';
  if (d.inHours < 24) return 'il y a ${d.inHours} h';
  if (d.inDays < 7) return 'il y a ${d.inDays} j';
  return '${at.day.toString().padLeft(2, '0')}/${at.month.toString().padLeft(2, '0')}';
}