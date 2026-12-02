import type { ServiceCategory } from '@prisma/client';

export type SeedProcedure = {
  id: string;
  category: ServiceCategory;
  title: string;
  summary: string;
  description: string;
  requiredDocuments: string[];
  steps: string[];
  durationLabel: string;
};

export const SEED_PROCEDURES: SeedProcedure[] = [
  {
    id: 'acte-naissance',
    category: 'ETAT_CIVIL',
    title: 'Acte de naissance',
    summary: 'Demander une copie intégrale ou un extrait d’acte de naissance.',
    description:
      'L’acte de naissance est un document officiel qui atteste de la naissance d’une personne. Il peut être demandé par l’intéressé, ses parents ou ses représentants légaux. La demande se fait en ligne puis le document est retiré au guichet ou envoyé par courrier.',
    requiredDocuments: ['Pièce d’identité en cours de validité', 'Livret de famille (si disponible)'],
    steps: ['Remplir le formulaire de demande', 'Joindre les pièces justificatives', 'Validation par le service état civil', 'Retrait ou envoi du document'],
    durationLabel: '5 à 10 jours ouvrés',
  },
  {
    id: 'acte-mariage',
    category: 'ETAT_CIVIL',
    title: 'Acte de mariage',
    summary: 'Obtenir une copie d’acte de mariage.',
    description:
      'L’acte de mariage atteste de l’union de deux personnes. Il est délivré aux époux, à leurs parents ou représentants légaux. Mention de la date et du lieu de mariage.',
    requiredDocuments: ['Pièce d’identité', 'Date et lieu du mariage'],
    steps: ['Formulaire de demande', 'Vérification des informations', 'Délivrance de l’acte'],
    durationLabel: '5 à 8 jours ouvrés',
  },
  {
    id: 'acte-deces',
    category: 'ETAT_CIVIL',
    title: 'Acte de décès',
    summary: 'Demander une copie d’acte de décès.',
    description:
      'L’acte de décès est délivré à toute personne qui en fait la demande. Il est nécessaire pour de nombreuses démarches administratives et successorales.',
    requiredDocuments: ['Nom et date du décès', 'Pièce d’identité du demandeur'],
    steps: ['Formulaire de demande', 'Recherche dans les registres', 'Délivrance de l’acte'],
    durationLabel: '3 à 7 jours ouvrés',
  },
  {
    id: 'demande-document',
    category: 'ETAT_CIVIL',
    title: 'Demande de document administratif',
    summary: 'Certificat de résidence, attestation, légalisation…',
    description:
      'Regroupe les demandes de documents administratifs divers : certificat de résidence, attestation d’accueil, légalisation de signature et autres démarches d’état civil.',
    requiredDocuments: ['Pièce d’identité', 'Justificatif de domicile de moins de 3 mois'],
    steps: ['Sélection du document', 'Dépôt des justificatifs', 'Instruction', 'Mise à disposition'],
    durationLabel: 'Variable selon le document',
  },
  {
    id: 'permis-construire',
    category: 'URBANISME',
    title: 'Permis de construire',
    summary: 'Déposer une demande de permis de construire.',
    description:
      'Le permis de construire est obligatoire pour les constructions neuves et certains travaux d’ampleur. Le dossier est instruit par le service urbanisme qui vérifie la conformité au plan local d’urbanisme.',
    requiredDocuments: ['Plan de situation', 'Plan de masse', 'Notice descriptive', 'Photographies du terrain'],
    steps: ['Constitution du dossier', 'Dépôt en mairie', 'Instruction (2 à 3 mois)', 'Décision et affichage'],
    durationLabel: '2 à 3 mois',
  },
  {
    id: 'declaration-travaux',
    category: 'URBANISME',
    title: 'Déclaration préalable de travaux',
    summary: 'Déclarer des travaux de faible importance.',
    description:
      'La déclaration préalable concerne les travaux de faible importance : clôture, ravalement, petite extension, changement de destination. L’instruction est plus rapide qu’un permis.',
    requiredDocuments: ['Plan de situation', 'Plan des façades', 'Insertion paysagère'],
    steps: ['Formulaire Cerfa', 'Dépôt du dossier', 'Instruction (1 mois)', 'Décision'],
    durationLabel: '1 mois',
  },
  {
    id: 'logement-social',
    category: 'LOGEMENT',
    title: 'Demande de logement social',
    summary: 'Déposer ou renouveler une demande de logement social.',
    description:
      'La demande de logement social est unique et valable pour l’ensemble des bailleurs de la ville. Elle donne lieu à un numéro unique d’enregistrement et à un suivi personnalisé.',
    requiredDocuments: ['Pièce d’identité', 'Avis d’imposition', 'Justificatifs de revenus', 'Justificatif de domicile'],
    steps: ['Formulaire unique', 'Dépôt des pièces', 'Enregistrement et numéro unique', 'Commission d’attribution'],
    durationLabel: 'Variable selon disponibilité',
  },
  {
    id: 'accompagnement-logement',
    category: 'LOGEMENT',
    title: 'Accompagnement logement',
    summary: 'Aides, dispositifs d’accompagnement et conseils.',
    description:
      'Information et orientation vers les dispositifs d’aide au logement : aides financières, accompagnement des seniors, lutte contre l’habitat indigne et conseil en rénovation.',
    requiredDocuments: ['Pièce d’identité', 'Justificatif de domicile'],
    steps: ['Prise de rendez-vous', 'Diagnostic de la situation', 'Orientation vers le dispositif adapté'],
    durationLabel: 'Sur rendez-vous',
  },
  {
    id: 'inscription-scolaire',
    category: 'SCOLAIRE',
    title: 'Inscription scolaire',
    summary: 'Inscrire un enfant dans une école de la ville.',
    description:
      'L’inscription scolaire concerne les écoles maternelles et élémentaires publiques. Elle se fait auprès du service affaires scolaires qui affecte l’enfant dans un établissement selon le secteur.',
    requiredDocuments: ['Livret de famille', 'Justificatif de domicile', 'Carnet de vaccination', 'Certificat de radiation (si changement d’école)'],
    steps: ['Formulaire d’inscription', 'Vérification du secteur', 'Affectation', 'Admission à l’école'],
    durationLabel: 'Avant la rentrée',
  },
  {
    id: 'inscription-cantine',
    category: 'SCOLAIRE',
    title: 'Inscription à la cantine',
    summary: 'Inscrire un enfant à la restauration scolaire.',
    description:
      'La restauration scolaire propose des repas équilibrés. L’inscription se fait en ligne et la tarification est calculée selon le quotient familial.',
    requiredDocuments: ['Livret de famille', 'Avis d’imposition', 'Attestation de quotient familial'],
    steps: ['Formulaire d’inscription', 'Calcul du tarif', 'Validation', 'Accès à la cantine'],
    durationLabel: 'Sous 1 semaine',
  },
  {
    id: 'periscolaire',
    category: 'SCOLAIRE',
    title: 'Services périscolaires',
    summary: 'Garderie, étude surveillée, activités du mercredi.',
    description:
      'Les services périscolaires accueillent les enfants avant et après la classe, le mercredi et pendant les vacances. Inscription et réservation depuis l’espace affaires scolaires.',
    requiredDocuments: ['Livret de famille', 'Fiche sanitaire', 'Justificatif de domicile'],
    steps: ['Choix des activités', 'Inscription', 'Réservation des créneaux', 'Confirmation'],
    durationLabel: 'Sous 1 semaine',
  },
];
