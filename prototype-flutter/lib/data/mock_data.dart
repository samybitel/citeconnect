import '../models/citizen_profile.dart';
import '../models/identity_document.dart';

/// Données fictives en mémoire, reprises de la maquette « Mon Compte ».
/// Aucun stockage : recharger l'application remet Léo dans son état initial.
abstract final class MockData {
  /// Photothèque locale proposée par le sélecteur de photo de profil.
  static const List<String> avatarAssets = [
    'assets/avatars/avatar_1.jpg',
    'assets/avatars/avatar_2.jpg',
    'assets/avatars/avatar_3.jpg',
    'assets/avatars/avatar_4.jpg',
    'assets/avatars/avatar_5.jpg',
    'assets/avatars/avatar_6.jpg',
  ];

  static CitizenProfile citizen() => const CitizenProfile(
        firstName: 'Léo',
        lastName: 'Martin',
        age: 31,
        postalAddress: '42 Rue de la Mairie, 75001 Paris',
        photoAsset: 'assets/avatars/avatar_1.jpg',
        documents: [
          IdentityDocument(
            kind: IdentityDocumentKind.nationalIdCard,
            title: "Carte Nationale d'Identité",
            status: IdentityDocumentStatus.verified,
            number: '123456789012',
            expiry: '12/03/2031',
          ),
          IdentityDocument(
            kind: IdentityDocumentKind.passport,
            title: 'Passeport Français',
            status: IdentityDocumentStatus.availableToAdd,
          ),
        ],
      );

  /// Lignes « Informations Personnelles », dans l'ordre du deck.
  /// `key` pilote l'icône et le comportement d'édition côté écran.
  static List<PersonalInfoRow> personalInfo(CitizenProfile profile) => [
        (
          key: 'lastName',
          label: 'Nom de famille',
          value: profile.lastName.toUpperCase()
        ),
        (
          key: 'firstName',
          label: 'Prénom',
          value: profile.firstName.toUpperCase()
        ),
        (key: 'age', label: 'Âge', value: '${profile.age} ans'),
        (
          key: 'address',
          label: 'Adresse Postale',
          value: profile.postalAddress
        ),
      ];
}

/// Ligne « libellé / valeur » des informations personnelles.
typedef PersonalInfoRow = ({String key, String label, String value});
