import 'identity_document.dart';

/// Citoyen connecté, tel qu'affiché à l'écran « Mon Compte ».
class CitizenProfile {
  const CitizenProfile({
    required this.firstName,
    required this.lastName,
    required this.age,
    required this.postalAddress,
    required this.documents,
    this.photoAsset,
    this.sex = 'M',
    this.birthDate = '14/05/1995',
    this.birthPlace = 'Paris (75)',
    this.height = '1,78 m',
  });

  final String firstName;
  final String lastName;
  final int age;
  final String postalAddress;
  final List<IdentityDocument> documents;

  /// Chemin d'asset de la photo de profil ; `null` = pastille à initiales.
  final String? photoAsset;

  /// Mentions d'état civil portées par la carte d'identité complète.
  final String sex;
  final String birthDate;
  final String birthPlace;
  final String height;

  /// « Léo, 31 ans » : l'accroche sous l'avatar.
  String get headline => '$firstName, $age ans';

  /// Initiale utilisée par les avatars (aucune photo réseau dans la démo).
  String get initials => firstName.isEmpty ? '?' : firstName[0].toUpperCase();

  /// Sentinelle : permet à [copyWith] de remettre `photoAsset` à `null`.
  static const Object _unset = Object();

  CitizenProfile copyWith({
    String? firstName,
    String? lastName,
    int? age,
    String? postalAddress,
    List<IdentityDocument>? documents,
    Object? photoAsset = _unset,
    String? sex,
    String? birthDate,
    String? birthPlace,
    String? height,
  }) =>
      CitizenProfile(
        firstName: firstName ?? this.firstName,
        lastName: lastName ?? this.lastName,
        age: age ?? this.age,
        postalAddress: postalAddress ?? this.postalAddress,
        documents: documents ?? this.documents,
        photoAsset: identical(photoAsset, _unset)
            ? this.photoAsset
            : photoAsset as String?,
        sex: sex ?? this.sex,
        birthDate: birthDate ?? this.birthDate,
        birthPlace: birthPlace ?? this.birthPlace,
        height: height ?? this.height,
      );
}
