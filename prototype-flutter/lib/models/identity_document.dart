/// Les deux états possibles d'un document officiel dans la maquette :
/// `Vérifiée ✓` ou `Ajouter +`.
enum IdentityDocumentStatus { verified, availableToAdd }

/// Type de pièce, qui pilote aussi son illustration (aucune image réseau).
enum IdentityDocumentKind { nationalIdCard, passport }

class IdentityDocument {
  const IdentityDocument({
    required this.kind,
    required this.title,
    required this.status,
    this.number = '',
    this.expiry = '',
  });

  final IdentityDocumentKind kind;
  final String title;
  final IdentityDocumentStatus status;
  final String number;
  final String expiry;

  bool get isVerified => status == IdentityDocumentStatus.verified;

  bool get hasDetails => number.isNotEmpty || expiry.isNotEmpty;

  /// Copie avec de nouveaux champs : utilisé à l'édition / ajout d'une pièce.
  IdentityDocument copyWith({
    IdentityDocumentStatus? status,
    String? number,
    String? expiry,
  }) =>
      IdentityDocument(
        kind: kind,
        title: title,
        status: status ?? this.status,
        number: number ?? this.number,
        expiry: expiry ?? this.expiry,
      );
}
