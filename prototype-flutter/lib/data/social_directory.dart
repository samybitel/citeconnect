import 'package:flutter/material.dart';

import '../models/social_models.dart';

/// Annuaire des autres comptes (searchable / suivable) et palettes d'icônes
/// proposées lors de la création de contenu. Le contenu du profil, lui, est
/// entièrement fourni par l'utilisateur et démarre vide.
abstract final class SocialDirectory {
  static const List<Person> people = [
    Person(
      id: 'p1',
      name: 'Awa Diallo',
      handle: 'awa.diallo',
      job: 'Ingénieure réseaux — RATP',
      avatarAsset: 'assets/avatars/avatar_2.jpg',
      mutual: 12,
    ),
    Person(
      id: 'p2',
      name: 'Marc Lefèvre',
      handle: 'marc.lefevre',
      job: 'Conducteur de bus — ligne 42',
      avatarAsset: 'assets/avatars/avatar_3.jpg',
      mutual: 8,
    ),
    Person(
      id: 'p3',
      name: 'Sophie Nguyen',
      handle: 'sophie.nguyen',
      job: 'Urbaniste — Ville de Paris',
      avatarAsset: 'assets/avatars/avatar_4.jpg',
      mutual: 21,
    ),
    Person(
      id: 'p4',
      name: 'Karim Benali',
      handle: 'karim.benali',
      job: 'Resp. accessibilité — CiteConnect',
      avatarAsset: 'assets/avatars/avatar_5.jpg',
      mutual: 5,
    ),
    Person(
      id: 'p5',
      name: 'Emma Rossi',
      handle: 'emma.rossi',
      job: 'Data analyst mobilité',
      avatarAsset: 'assets/avatars/avatar_6.jpg',
      mutual: 17,
    ),
    Person(
      id: 'p6',
      name: 'Hugo Martin',
      handle: 'hugo.martin',
      job: 'Agent d’escale — gare de Lyon',
      avatarAsset: 'assets/avatars/avatar_2.jpg',
      mutual: 3,
    ),
  ];

  static const List<IconData> experienceIcons = [
    Icons.directions_transit,
    Icons.subway_outlined,
    Icons.directions_bus_outlined,
    Icons.tram_outlined,
    Icons.volunteer_activism_outlined,
    Icons.work_outline,
    Icons.school_outlined,
    Icons.build_outlined,
  ];

  static const List<IconData> interestIcons = [
    Icons.pedal_bike_outlined,
    Icons.tram_outlined,
    Icons.accessible_outlined,
    Icons.location_city_outlined,
    Icons.map_outlined,
    Icons.account_balance_outlined,
    Icons.photo_camera_outlined,
    Icons.flight_takeoff_outlined,
    Icons.music_note_outlined,
    Icons.sports_soccer_outlined,
  ];

  static const List<IconData> highlightIcons = [
    Icons.directions_bus_outlined,
    Icons.how_to_vote_outlined,
    Icons.flight_takeoff_outlined,
    Icons.insights_outlined,
    Icons.favorite_border,
    Icons.star_border,
  ];
}