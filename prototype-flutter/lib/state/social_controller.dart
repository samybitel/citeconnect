import 'package:flutter/widgets.dart';

import '../data/social_directory.dart';
import '../models/social_models.dart';

/// État central du profil public. Tout le contenu personnel démarre à zéro /
/// vide et n'existe que si l'utilisateur le crée. Le suivi, les « j'aime » et
/// les compteurs vivent ici pour persister pendant toute la session, même en
/// quittant puis revenant sur le profil.
class SocialController extends ChangeNotifier {
  SocialController({this.handle = ''});

  String handle = '';
  String jobTitle = '';
  String company = '';
  String sector = '';
  String education = '';
  String bio = '';

  int publications = 0;
  int followers = 0;
  int following = 0;

  final List<Experience> experiences = [];
  final List<Activity> activities = [];
  final List<Interest> interests = [];
  final List<Highlight> highlights = [];

  final Set<String> followedIds = {};
  final Set<String> likedIds = {};

  final List<StatEvent> _events = [];
  int _seq = 0;

  List<Person> get people => SocialDirectory.people;

  String _id(String prefix) => '$prefix${_seq++}';

  /// Compteurs affichés avec séparateur de milliers fin (« 1 248 »).
  static String formatCount(int n) {
    final s = n.toString();
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(' ');
      buf.write(s[i]);
    }
    return buf.toString();
  }

  void updateProfile({
    String? handle,
    String? jobTitle,
    String? company,
    String? sector,
    String? education,
    String? bio,
    int? publications,
    int? followers,
    int? following,
  }) {
    if (handle != null) this.handle = handle;
    if (jobTitle != null) this.jobTitle = jobTitle;
    if (company != null) this.company = company;
    if (sector != null) this.sector = sector;
    if (education != null) this.education = education;
    if (bio != null) this.bio = bio;
    if (publications != null) this.publications = publications;
    if (followers != null) this.followers = followers;
    if (following != null) this.following = following;
    notifyListeners();
  }

  // --- Suivi (persistant) -------------------------------------------------
  bool isFollowing(String id) => followedIds.contains(id);

  void toggleFollow(Person p) {
    if (followedIds.remove(p.id)) {
      following = following > 0 ? following - 1 : 0;
    } else {
      followedIds.add(p.id);
      following++;
      _record(StatKind.impression);
    }
    notifyListeners();
  }

  // --- Expériences --------------------------------------------------------
  void addExperience({
    required String role,
    required String org,
    required String period,
    required String description,
    required List<String> tags,
    required IconData icon,
  }) {
    experiences.insert(
      0,
      Experience(
        id: _id('e'),
        role: role,
        org: org,
        period: period,
        description: description,
        tags: tags,
        icon: icon,
      ),
    );
    _record(StatKind.impression);
    notifyListeners();
  }

  void updateExperience(
    String id, {
    String? role,
    String? org,
    String? period,
    String? description,
    List<String>? tags,
    IconData? icon,
  }) {
    final i = experiences.indexWhere((e) => e.id == id);
    if (i < 0) return;
    experiences[i] = experiences[i].copyWith(
      role: role,
      org: org,
      period: period,
      description: description,
      tags: tags,
      icon: icon,
    );
    notifyListeners();
  }

  void removeExperience(String id) {
    experiences.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  // --- Activités ----------------------------------------------------------
  void addActivity({required ActivityKind kind, required String text}) {
    activities.insert(
      0,
      Activity(id: _id('a'), kind: kind, text: text, createdAt: DateTime.now()),
    );
    if (kind == ActivityKind.post) publications++;
    _record(StatKind.impression);
    notifyListeners();
  }

  void updateActivity(String id, {ActivityKind? kind, String? text}) {
    final i = activities.indexWhere((a) => a.id == id);
    if (i < 0) return;
    activities[i] = activities[i].copyWith(kind: kind, text: text);
    notifyListeners();
  }

  void removeActivity(String id) {
    activities.removeWhere((a) => a.id == id);
    likedIds.remove(id);
    notifyListeners();
  }

  bool isLiked(String id) => likedIds.contains(id);

  int likesOf(Activity a) => a.likes + (isLiked(a.id) ? 1 : 0);

  void toggleLike(String id) {
    if (likedIds.contains(id)) {
      likedIds.remove(id);
    } else {
      likedIds.add(id);
    }
    notifyListeners();
  }

  // --- Centres d'intérêt --------------------------------------------------
  void addInterest({required String label, required IconData icon}) {
    interests.add(Interest(id: _id('i'), label: label, icon: icon));
    notifyListeners();
  }

  void updateInterest(String id, {String? label, IconData? icon}) {
    final i = interests.indexWhere((e) => e.id == id);
    if (i < 0) return;
    interests[i] = interests[i].copyWith(label: label, icon: icon);
    notifyListeners();
  }

  void removeInterest(String id) {
    interests.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  // --- À la une -----------------------------------------------------------
  void addHighlight({
    required String label,
    required IconData icon,
    required List<String> items,
  }) {
    highlights
        .add(Highlight(id: _id('h'), label: label, icon: icon, items: items));
    notifyListeners();
  }

  void updateHighlight(String id,
      {String? label, IconData? icon, List<String>? items}) {
    final i = highlights.indexWhere((e) => e.id == id);
    if (i < 0) return;
    highlights[i] =
        highlights[i].copyWith(label: label, icon: icon, items: items);
    notifyListeners();
  }

  void removeHighlight(String id) {
    highlights.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  // --- Statistiques réelles (démarrent à zéro) ----------------------------
  void recordView() {
    _record(StatKind.view);
    notifyListeners();
  }

  void recordSearch() {
    _record(StatKind.search);
    notifyListeners();
  }

  void _record(StatKind kind) => _events.add(StatEvent(kind, DateTime.now()));

  /// Buckets du graphe sur [days] jours (7 = quotidien, 30 = 6×5 jours).
  List<StatsPoint> stats(int days) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    if (days == 7) {
      return List.generate(7, (i) {
        final start = today.subtract(Duration(days: 6 - i));
        final label = i == 6 ? 'Auj.' : _weekday(start.weekday);
        return _bucket(label, start, start.add(const Duration(days: 1)));
      });
    }
    return List.generate(6, (i) {
      final start = today.subtract(Duration(days: 29 - i * 5));
      return _bucket('${i * 5 + 1}-${i * 5 + 5}', start,
          start.add(const Duration(days: 5)));
    });
  }

  StatsPoint _bucket(String label, DateTime start, DateTime end) {
    var v = 0, s = 0, im = 0;
    for (final e in _events) {
      if (e.at.isBefore(start) || !e.at.isBefore(end)) continue;
      if (e.kind == StatKind.view) {
        v++;
      } else if (e.kind == StatKind.search) {
        s++;
      } else {
        im++;
      }
    }
    return StatsPoint(label, v, s, im);
  }

  String _weekday(int wd) => const ['L', 'M', 'M', 'J', 'V', 'S', 'D'][wd - 1];
}
