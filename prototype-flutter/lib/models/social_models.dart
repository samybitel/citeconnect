import 'package:flutter/material.dart';

// Modèles du profil public. Tout le contenu « personnel » (bio, emploi,
// expériences, activités, intérêts, à la une) est créé par l'utilisateur et
// démarre vide ; seule la liste des autres comptes est fournie comme annuaire.

/// Un autre compte de la plateforme : searchable / suivable.
class Person {
  const Person({
    required this.id,
    required this.name,
    required this.handle,
    required this.job,
    required this.avatarAsset,
    required this.mutual,
  });

  final String id;
  final String name;
  final String handle;
  final String job;
  final String avatarAsset;
  final int mutual;
}

class Experience {
  const Experience({
    required this.id,
    required this.role,
    required this.org,
    required this.period,
    required this.description,
    required this.tags,
    required this.icon,
  });

  final String id;
  final String role;
  final String org;
  final String period;
  final String description;
  final List<String> tags;
  final IconData icon;

  Experience copyWith({
    String? role,
    String? org,
    String? period,
    String? description,
    List<String>? tags,
    IconData? icon,
  }) =>
      Experience(
        id: id,
        role: role ?? this.role,
        org: org ?? this.org,
        period: period ?? this.period,
        description: description ?? this.description,
        tags: tags ?? this.tags,
        icon: icon ?? this.icon,
      );
}

enum ActivityKind { post, comment, reaction }

class Activity {
  const Activity({
    required this.id,
    required this.kind,
    required this.text,
    required this.createdAt,
    this.likes = 0,
  });

  final String id;
  final ActivityKind kind;
  final String text;
  final DateTime createdAt;
  final int likes;

  Activity copyWith({ActivityKind? kind, String? text, int? likes}) => Activity(
        id: id,
        kind: kind ?? this.kind,
        text: text ?? this.text,
        createdAt: createdAt,
        likes: likes ?? this.likes,
      );
}

class Interest {
  const Interest({required this.id, required this.label, required this.icon});

  final String id;
  final String label;
  final IconData icon;

  Interest copyWith({String? label, IconData? icon}) =>
      Interest(id: id, label: label ?? this.label, icon: icon ?? this.icon);
}

class Highlight {
  const Highlight({
    required this.id,
    required this.label,
    required this.icon,
    required this.items,
  });

  final String id;
  final String label;
  final IconData icon;
  final List<String> items;

  Highlight copyWith({String? label, IconData? icon, List<String>? items}) =>
      Highlight(
        id: id,
        label: label ?? this.label,
        icon: icon ?? this.icon,
        items: items ?? this.items,
      );
}

/// Un bucket du graphe de statistiques (vues / recherches / impressions).
class StatsPoint {
  const StatsPoint(this.label, this.views, this.searches, this.impressions);

  final String label;
  final int views;
  final int searches;
  final int impressions;
}

enum StatKind { view, search, impression }

/// Un événement réel horodaté, agrégé par le graphe de statistiques.
class StatEvent {
  const StatEvent(this.kind, this.at);

  final StatKind kind;
  final DateTime at;
}